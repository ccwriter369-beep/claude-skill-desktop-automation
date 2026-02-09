# Win32 Window API Reference (PowerShell via C# Add-Type)

## ShowWindow Flags

```
SW_HIDE            = 0   # Hide window
SW_NORMAL          = 1   # Activate and display (original size/position)
SW_SHOWMINIMIZED   = 2   # Activate and minimize
SW_MAXIMIZE        = 3   # Activate and maximize
SW_SHOWNOACTIVATE  = 4   # Show without activating
SW_SHOW            = 5   # Activate and show at current size/position
SW_MINIMIZE        = 6   # Minimize (does NOT activate next window)
SW_SHOWMINNOACTIVE = 7   # Minimize without activating
SW_SHOWNA          = 8   # Show without activating (current size/position)
SW_RESTORE         = 9   # Activate and restore from minimized/maximized
SW_SHOWDEFAULT     = 10  # Show based on STARTUPINFO defaults
SW_FORCEMINIMIZE   = 11  # Minimize even if thread is hung
```

## Common Messages (SendMessage)

```
WM_CLOSE           = 0x0010   # Close window
WM_DESTROY         = 0x0002   # Destroy window
WM_KEYDOWN         = 0x0100   # Key press
WM_KEYUP           = 0x0101   # Key release
WM_CHAR            = 0x0102   # Character input
WM_SETTEXT         = 0x000C   # Set window text
WM_GETTEXT         = 0x000D   # Get window text
```

## Full API Declarations Template

```csharp
public class WinAPI {
    // Window management
    [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr hWnd);
    [DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr hWnd, int nCmdShow);
    [DllImport("user32.dll")] public static extern IntPtr GetForegroundWindow();
    [DllImport("user32.dll")] public static extern bool IsWindowVisible(IntPtr hWnd);

    // Window enumeration
    [DllImport("user32.dll")] public static extern bool EnumWindows(EnumWindowsProc lpEnumFunc, IntPtr lParam);
    [DllImport("user32.dll")] public static extern int GetWindowText(IntPtr hWnd, StringBuilder lpString, int nMaxCount);
    [DllImport("user32.dll")] public static extern uint GetWindowThreadProcessId(IntPtr hWnd, out uint lpdwProcessId);
    public delegate bool EnumWindowsProc(IntPtr hWnd, IntPtr lParam);

    // Window geometry
    [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr hWnd, out RECT lpRect);
    [DllImport("user32.dll")] public static extern bool MoveWindow(IntPtr hWnd, int X, int Y, int nWidth, int nHeight, bool bRepaint);
    [StructLayout(LayoutKind.Sequential)]
    public struct RECT { public int Left, Top, Right, Bottom; }

    // Mouse
    [DllImport("user32.dll")] public static extern void mouse_event(uint dwFlags, int dx, int dy, uint dwData, IntPtr dwExtraInfo);
    // MOUSEEVENTF_LEFTDOWN = 0x0002, LEFTUP = 0x0004
    // MOUSEEVENTF_RIGHTDOWN = 0x0008, RIGHTUP = 0x0010
    // MOUSEEVENTF_MIDDLEDOWN = 0x0020, MIDDLEUP = 0x0040
    // MOUSEEVENTF_WHEEL = 0x0800 (dwData = distance, 120 = one notch)

    // Messaging
    [DllImport("user32.dll")] public static extern int SendMessage(IntPtr hWnd, uint Msg, IntPtr wParam, IntPtr lParam);
    [DllImport("user32.dll")] public static extern bool PostMessage(IntPtr hWnd, uint Msg, IntPtr wParam, IntPtr lParam);
}
```

## DPI Scaling Awareness

Windows DPI scaling can cause coordinate mismatches. At 150% scaling, a 1920x1080
display renders at 1280x720 CSS pixels but Screen.PrimaryScreen.Bounds reports physical
pixels (1920x1080).

**Workaround**: When pixel-clicking is unreliable, use JavaScript injection via browser
DevTools console instead of mouse coordinates.

## Pattern: Scroll Wheel

```powershell
# Scroll down (positive = down, 120 = one notch)
[WinAPI]::mouse_event(0x0800, 0, 0, [uint32](-120), [IntPtr]::Zero)

# Scroll up
[WinAPI]::mouse_event(0x0800, 0, 0, [uint32](120), [IntPtr]::Zero)
```

## Pattern: Right Click

```powershell
[WinAPI]::mouse_event(0x0008, 0, 0, 0, [IntPtr]::Zero)  # RIGHTDOWN
[WinAPI]::mouse_event(0x0010, 0, 0, 0, [IntPtr]::Zero)  # RIGHTUP
```
