Add-Type -AssemblyName System.Drawing
Add-Type @"
using System;
using System.Runtime.InteropServices;
public class W3 {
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
Start-Sleep -Seconds 9
$p.Refresh()
$h = $p.MainWindowHandle
if ($h -eq 0) { Write-Output "sin ventana"; exit 1 }
[W3]::SetForegroundWindow($h) | Out-Null
[W3]::MoveWindow($h, 40, 40, 430, 900, $true) | Out-Null
Start-Sleep -Milliseconds 1800

$r = New-Object W3+RECT
[W3]::GetWindowRect($h, [ref]$r) | Out-Null
$w = $r.Right - $r.Left
$ht = $r.Bottom - $r.Top
$dir = Join-Path $raiz "dist\capturas"
New-Item -ItemType Directory -Force -Path $dir | Out-Null

function Capture($name) {
  $bmp = New-Object System.Drawing.Bitmap($w, $ht)
  $g = [System.Drawing.Graphics]::FromImage($bmp)
  $g.CopyFromScreen($r.Left, $r.Top, 0, 0, $bmp.Size)
  $bmp.Save((Join-Path $dir $name), [System.Drawing.Imaging.ImageFormat]::Png)
  $g.Dispose(); $bmp.Dispose()
  Write-Output "guardado $name"
}
function ClickAt($x, $y) {
  [W3]::SetCursorPos($r.Left + $x, $r.Top + $y) | Out-Null
  Start-Sleep -Milliseconds 250
  [W3]::mouse_event(0x0002, 0, 0, 0, 0)
  [W3]::mouse_event(0x0004, 0, 0, 0, 0)
  Start-Sleep -Milliseconds 1400
}
function Wheel($delta, $veces) {
  [W3]::SetCursorPos($r.Left + [int]($w/2), $r.Top + 400) | Out-Null
  for ($i = 0; $i -lt $veces; $i++) {
    [W3]::mouse_event(0x0800, 0, 0, $delta, 0)
    Start-Sleep -Milliseconds 250
  }
  Start-Sleep -Milliseconds 700
}
function Atras() { ClickAt 28 58 }

$navY = $ht - 34
Capture "despues_1_inicio.png"

ClickAt ([int]($w * 0.3)) $navY
Capture "despues_2_armario.png"
# Botón «Añadir prenda» dentro de la tarjeta de estado vacío.
ClickAt 215 615
Capture "despues_3_formulario.png"
Atras

ClickAt ([int]($w * 0.5)) $navY
Capture "despues_4_conjuntos.png"

ClickAt ([int]($w * 0.7)) $navY
Capture "despues_5_calendario.png"

ClickAt ([int]($w * 0.9)) $navY
Capture "despues_6_perfil.png"

# «Mi avatar» dentro del perfil.
ClickAt ([int]($w / 2)) 249
Capture "despues_7_avatar.png"
Atras

# Identificación en el dispositivo y datos de compilación.
Wheel -120 5
Capture "despues_8_motor.png"
Wheel -120 7
Capture "despues_9_ajustes_final.png"

Stop-Process -Id $p.Id -Force
