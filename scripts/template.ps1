# Desktop Automation Template
# Usage: Write to /tmp/myscript.ps1 then execute via DC start_process
# IMPORTANT: Change the class name (WT) to something unique per script

param(
    [string]$WindowTitle = '*',
    [string]$ScreenshotName = 'screenshot.png',
    [string]$Action = 'screenshot'  # screenshot | click | sendkeys
)

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
Add-Type @"
using System;
using System.Runtime.InteropServices;
using System.Text;
public class WT {
    [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr hWnd);
    [DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr hWnd, int nCmdShow);
    [DllImport("user32.dll")] public static extern bool EnumWindows(EnumWindowsProc lpEnumFunc, IntPtr lParam);
    [DllImport("user32.dll")] public static extern int GetWindowText(IntPtr hWnd, StringBuilder lpString, int nMaxCount);
    [DllImport("user32.dll")] public static extern bool IsWindowVisible(IntPtr hWnd);
    [DllImport("user32.dll")] public static extern int SendMessage(IntPtr hWnd, uint Msg, IntPtr wParam, IntPtr lParam);
    [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr hWnd, out RECT lpRect);
    public delegate bool EnumWindowsProc(IntPtr hWnd, IntPtr lParam);
    [DllImport("user32.dll")] public static extern void mouse_event(uint dwFlags, int dx, int dy, uint dwData, IntPtr dwExtraInfo);
    public static void Click() {
        mouse_event(0x0002, 0, 0, 0, IntPtr.Zero);
        mouse_event(0x0004, 0, 0, 0, IntPtr.Zero);
    }
    [StructLayout(LayoutKind.Sequential)]
    public struct RECT { public int Left, Top, Right, Bottom; }
}
"@

# --- Find target window ---
$targetHwnd = [IntPtr]::Zero
$terminalHwnds = @()

[WT]::EnumWindows([WT+EnumWindowsProc]{
    param($h,$l)
    $sb = New-Object System.Text.StringBuilder(256)
    [WT]::GetWindowText($h,$sb,256)|Out-Null
    $t = $sb.ToString()
    if ($t -like $WindowTitle) { $script:targetHwnd = $h }
    if ($t -like '*Ubuntu*' -or $t -like '*Terminal*') { $script:terminalHwnds += $h }
    return $true
},[IntPtr]::Zero)|Out-Null

if ($targetHwnd -eq [IntPtr]::Zero) {
    Write-Error "Window '$WindowTitle' not found"
    exit 1
}

# --- Minimize terminals, focus target ---
foreach ($h in $terminalHwnds) { [WT]::ShowWindow($h, 6) }
Start-Sleep -Milliseconds 200
[WT]::ShowWindow($targetHwnd, 3)  # Maximize
Start-Sleep -Milliseconds 300
[WT]::SetForegroundWindow($targetHwnd)
Start-Sleep -Milliseconds 800

# --- Take screenshot ---
$bounds = [System.Windows.Forms.Screen]::PrimaryScreen.Bounds
$bmp = New-Object System.Drawing.Bitmap($bounds.Width, $bounds.Height)
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.CopyFromScreen(0, 0, 0, 0, $bmp.Size)
$bmp.Save("$env:USERPROFILE\$ScreenshotName")
$g.Dispose(); $bmp.Dispose()
Write-Output "Screenshot saved to $ScreenshotName"

# --- Restore terminals ---
foreach ($h in $terminalHwnds) { [WT]::ShowWindow($h, 9) }
