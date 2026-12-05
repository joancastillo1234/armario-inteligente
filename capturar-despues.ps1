param([string]$Exe = "$PWD\build\windows\x64\runner\Release\tevisto.exe", [string]$Salida = "$PWD\build\capturas\despues_inicio.png")
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
Add-Type @"
using System; using System.Runtime.InteropServices;
public class V5 {
  [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h);
  [DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr h, int n);
  [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr h, out RECT r);
  [StructLayout(LayoutKind.Sequential)] public struct RECT { public int Izq, Sup, Der, Inf; }
}
"@

Start-Process -FilePath $Exe
$h = [IntPtr]::Zero
for ($i = 0; $i -lt 40; $i++) {
    Start-Sleep -Milliseconds 500
    $p = Get-Process tevisto -ErrorAction SilentlyContinue | Where-Object { $_.MainWindowHandle -ne 0 } | Select-Object -First 1
    if ($p) { $h = $p.MainWindowHandle; break }
}
if ($h -eq [IntPtr]::Zero) { Write-Output "sin ventana"; exit 1 }

Start-Sleep -Milliseconds 2500
[V5]::ShowWindow($h, 3) | Out-Null
[V5]::SetForegroundWindow($h) | Out-Null
Start-Sleep -Milliseconds 2000
$r = New-Object V5+RECT
[V5]::GetWindowRect($h, [ref]$r) | Out-Null
$ancho = $r.Der - $r.Izq
$alto = $r.Inf - $r.Sup
if ($ancho -le 0 -or $alto -le 0) { Write-Output "tamaño inválido"; exit 1 }
$bmp = New-Object System.Drawing.Bitmap($ancho, $alto)
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.CopyFromScreen($r.Izq, $r.Sup, 0, 0, $bmp.Size)
New-Item -ItemType Directory -Force (Split-Path $Salida) | Out-Null
$bmp.Save($Salida, [System.Drawing.Imaging.ImageFormat]::Png)
$g.Dispose(); $bmp.Dispose()
Stop-Process -Name tevisto -Force -ErrorAction SilentlyContinue
Write-Output "capturada: $Salida ($ancho x $alto)"
