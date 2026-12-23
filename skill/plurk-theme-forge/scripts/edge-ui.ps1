param([long]$Hwnd = 527002, [string]$Shot = '', [switch]$SendF5, [switch]$Restore, [long]$RestoreTo = 0, [int]$WaitMs = 700)
Add-Type @"
using System;
using System.Runtime.InteropServices;
public class UIAct {
  [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr hWnd);
  [DllImport("user32.dll")] public static extern IntPtr GetForegroundWindow();
  [DllImport("user32.dll")] public static extern bool BringWindowToTop(IntPtr hWnd);
  [DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr hWnd, int cmd);
  [DllImport("user32.dll")] public static extern void keybd_event(byte vk, byte scan, uint flags, UIntPtr extra);
  [DllImport("user32.dll")] public static extern uint MapVirtualKey(uint code, uint mapType);
}
"@
Add-Type -AssemblyName System.Windows.Forms,System.Drawing
Add-Type @"
using System.Runtime.InteropServices;
public class Dpi3 { [DllImport("user32.dll")] public static extern bool SetProcessDPIAware(); }
"@
[Dpi3]::SetProcessDPIAware() | Out-Null

$prev = [UIAct]::GetForegroundWindow()
$h = [IntPtr]$Hwnd
[UIAct]::BringWindowToTop($h) | Out-Null
[UIAct]::SetForegroundWindow($h) | Out-Null
Start-Sleep -Milliseconds 600
$now = [UIAct]::GetForegroundWindow()
Write-Output "prev=$prev target=$h now=$now activated=$($now -eq $h)"
if ($SendF5) {
  # F5 key down/up using keyboard event
  [UIAct]::keybd_event(0x74, [byte][UIAct]::MapVirtualKey(0x74, 0), 0, [UIntPtr]::Zero)
  Start-Sleep -Milliseconds 80
  [UIAct]::keybd_event(0x74, [byte][UIAct]::MapVirtualKey(0x74, 0), 2, [UIntPtr]::Zero)
  Start-Sleep -Milliseconds 2500
}
if ($Shot) {
  $b = [System.Windows.Forms.Screen]::PrimaryScreen.Bounds
  $bmp = New-Object System.Drawing.Bitmap $b.Width, $b.Height
  $g = [System.Drawing.Graphics]::FromImage($bmp)
  $g.CopyFromScreen($b.Location, [System.Drawing.Point]::Empty, $b.Size)
  $bmp.Save($Shot, [System.Drawing.Imaging.ImageFormat]::Png)
  $g.Dispose(); $bmp.Dispose()
}
if ($Restore) {
  $to = if ($RestoreTo -ne 0) { [IntPtr]$RestoreTo } else { $prev }
  [UIAct]::BringWindowToTop($to) | Out-Null
  [UIAct]::SetForegroundWindow($to) | Out-Null
  Start-Sleep -Milliseconds 400
  Write-Output "restored=$([UIAct]::GetForegroundWindow()) want=$to"
}

