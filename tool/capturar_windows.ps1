Add-Type -AssemblyName System.Drawing
Add-Type @"
using System;
using System.Runtime.InteropServices;
public class W {
  [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h);
  [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr h, out RECT r);
  [DllImport("user32.dll")] public static extern bool MoveWindow(IntPtr h, int x, int y, int w, int ht, bool repaint);
  [DllImport("user32.dll")] public static extern bool SetCursorPos(int x, int y);
  [DllImport("user32.dll")] public static extern void mouse_event(int f, int dx, int dy, int d, int e);
  public struct RECT { public int Left, Top, Right, Bottom; }
}
"@

$raiz = Split-Path $PSScriptRoot -Parent
$exe = Join-Path $raiz "build\windows\x64\runner\Release\tevisto.exe"
$p = Start-Process -FilePath $exe -WorkingDirectory (Split-Path $exe) -PassThru
Start-Sleep -Seconds 8
$p.Refresh()
$h = $p.MainWindowHandle
Write-Output "PID=$($p.Id) HWND=$h Title=$($p.MainWindowTitle)"
if ($h -eq 0) { exit 1 }
[W]::SetForegroundWindow($h) | Out-Null
[W]::MoveWindow($h, 40, 40, 430, 900, $true) | Out-Null
Start-Sleep -Milliseconds 1500
$r = New-Object W+RECT
[W]::GetWindowRect($h, [ref]$r) | Out-Null
$w = $r.Right - $r.Left
$ht = $r.Bottom - $r.Top
Write-Output "RECT $($r.Left),$($r.Top) ${w}x${ht}"

$dir = Join-Path $raiz "dist\capturas"
New-Item -ItemType Directory -Force -Path $dir | Out-Null

function Capture($name) {
  $bmp = New-Object System.Drawing.Bitmap($w, $ht)
  $g = [System.Drawing.Graphics]::FromImage($bmp)
  $g.CopyFromScreen($r.Left, $r.Top, 0, 0, $bmp.Size)
  $bmp.Save((Join-Path $dir $name), [System.Drawing.Imaging.ImageFormat]::Png)
  $g.Dispose()
  $bmp.Dispose()
  Write-Output "guardado $name"
}

function ClickTab($i) {
  # Barra inferior: cinco destinos equidistantes.
  $x = $r.Left + [int]($w * (($i + 0.5) / 5))
  $y = $r.Bottom - 34
  [W]::SetCursorPos($x, $y) | Out-Null
  Start-Sleep -Milliseconds 200
  [W]::mouse_event(0x0002, 0, 0, 0, 0)
  [W]::mouse_event(0x0004, 0, 0, 0, 0)
  Start-Sleep -Milliseconds 1200
}

Capture "actual_1_inicio.png"
ClickTab 1
Capture "actual_2_armario.png"
ClickTab 2
Capture "actual_3_conjuntos.png"
ClickTab 3
Capture "actual_4_calendario.png"
ClickTab 4
Capture "actual_5_perfil.png"

Stop-Process -Id $p.Id -Force
