param(
    [string]$Titulo = "Armario Inteligente",
    [string]$Salida = "$PWD\captura.png",
    [int]$EsperaMs = 2500
)
# Lanza la app Windows, espera a que cargue, maximiza y captura la ventana.
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

Add-Type @"
using System;
using System.Runtime.InteropServices;
public class Ventana {
    [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h);
    [DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr h, int n);
    [DllImport("user32.dll")] public static extern IntPtr FindWindow(string clase, string titulo);
    [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr h, out RECT r);
    [StructLayout(LayoutKind.Sequential)] public struct RECT { public int Izq, Sup, Der, Inf; }
}
"@

$proceso = Start-Process -FilePath $args[0] -PassThru
Start-Sleep -Milliseconds $EsperaMs

$tituloBuscado = $Titulo
$hwnd = [IntPtr]::Zero
for ($i = 0; $i -lt 20 -and $hwnd -eq [IntPtr]::Zero; $i++) {
    $hwnd = [Ventana]::FindWindow($null, $tituloBuscado)
    if ($hwnd -eq [IntPtr]::Zero) { Start-Sleep -Milliseconds 500 }
}
if ($hwnd -eq [IntPtr]::Zero) {
    Write-Output "no se encontró la ventana '$tituloBuscado'"
    Stop-Process -Id $proceso.Id -Force -ErrorAction SilentlyContinue
    exit 1
}

[Ventana]::ShowWindow($hwnd, 3) | Out-Null   # 3 = maximizada
[Ventana]::SetForegroundWindow($hwnd) | Out-Null
Start-Sleep -Milliseconds 1800

$rect = New-Object Ventana+RECT
[Ventana]::GetWindowRect($hwnd, [ref]$rect) | Out-Null
$ancho = $rect.Der - $rect.Izq
$alto = $rect.Inf - $rect.Sup
if ($ancho -le 0 -or $alto -le 0) {
    Write-Output "ventana sin tamaño válido"
    Stop-Process -Id $proceso.Id -Force -ErrorAction SilentlyContinue
    exit 1
}

$bmp = New-Object System.Drawing.Bitmap($ancho, $alto)
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.CopyFromScreen($rect.Izq, $rect.Sup, 0, 0, $bmp.Size)
$bmp.Save($Salida, [System.Drawing.Imaging.ImageFormat]::Png)
$g.Dispose(); $bmp.Dispose()

Stop-Process -Id $proceso.Id -Force -ErrorAction SilentlyContinue
Write-Output "capturada: $Salida ($ancho x $alto)"
