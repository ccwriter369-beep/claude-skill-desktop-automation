---
name: desktop-automation
description: |
  Automate the Windows desktop from WSL2 using Desktop Commander MCP.
  Take screenshots, click buttons, type text, manage windows, and visually
  test web apps in the real browser. Use when: "take a screenshot",
  "click the button", "test it visually", "control the browser",
  "automate the desktop", "interact with the Windows UI", "visual testing",
  "see what's on screen", or when Chrome DevTools MCP lacks WebGL/GPU
  and you need the actual browser.
---

# Desktop Automation via Desktop Commander

Control the Windows desktop from WSL2 using PowerShell scripts executed through Desktop Commander's `start_process` tool.

## When to Use This vs Chrome DevTools MCP

| Scenario | Use This | Use Chrome DevTools |
|----------|----------|-------------------|
| WebGL/3D apps | Yes | No (headless, no GPU) |
| Visual screenshots | Yes (real pixels) | Partial (screenshot tool) |
| Click real UI buttons | Yes | Yes (via UIDs) |
| Read DOM/a11y tree | No | Yes (faster) |
| Network inspection | No | Yes |
| Non-browser apps | Yes | No |

**Best combo**: Use Chrome DevTools for DOM inspection + this skill for visual verification and WebGL apps.

## Core Workflow

```
1. Write PowerShell script to /tmp/*.ps1
2. Execute via DC start_process with powershell.exe
3. Read screenshot from /mnt/c/Users/<user>/*.png
```

**Critical rules:**
- Always write `.ps1` files — inline PowerShell fails because bash eats `$` signs
- Save screenshots to `$env:USERPROFILE\filename.png` (Windows path)
- Read them from `/mnt/c/Users/<username>/filename.png` (WSL path)
- Always minimize terminal windows before screenshots (they overlap)
- Use unique class names per script to avoid C# `Add-Type` conflicts

## Script Template

Every automation script follows this pattern. See `scripts/template.ps1`.

```powershell
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
Add-Type @"
using System; using System.Runtime.InteropServices; using System.Text;
public class W_UNIQUE {  # ← Change class name per script!
    [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr hWnd);
    [DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr hWnd, int nCmdShow);
    [DllImport("user32.dll")] public static extern bool EnumWindows(EnumWindowsProc lpEnumFunc, IntPtr lParam);
    [DllImport("user32.dll")] public static extern int GetWindowText(IntPtr hWnd, StringBuilder lpString, int nMaxCount);
    public delegate bool EnumWindowsProc(IntPtr hWnd, IntPtr lParam);
    [DllImport("user32.dll")] public static extern void mouse_event(uint dwFlags, int dx, int dy, uint dwData, IntPtr dwExtraInfo);
    public static void Click() {
        mouse_event(0x0002, 0, 0, 0, IntPtr.Zero); // LEFTDOWN
        mouse_event(0x0004, 0, 0, 0, IntPtr.Zero); // LEFTUP
    }
    [DllImport("user32.dll")] public static extern int SendMessage(IntPtr hWnd, uint Msg, IntPtr wParam, IntPtr lParam);
}
"@
```

Execute with:
```
mcp__desktop-commander__start_process(
  command: "/mnt/c/Windows/System32/WindowsPowerShell/v1.0/powershell.exe -ExecutionPolicy Bypass -File /tmp/myscript.ps1",
  timeout_ms: 15000
)
```

## Operations Reference

### Find Windows by Title

```powershell
$targetHwnd = [IntPtr]::Zero
[W]::EnumWindows([W+EnumWindowsProc]{
    param($h,$l)
    $sb = New-Object System.Text.StringBuilder(256)
    [W]::GetWindowText($h,$sb,256)|Out-Null
    if ($sb.ToString() -like '*Title Pattern*') { $script:targetHwnd = $h }
    return $true
},[IntPtr]::Zero)|Out-Null
```

### Focus and Maximize Window

```powershell
[W]::ShowWindow($hwnd, 3)   # SW_MAXIMIZE = 3
[W]::SetForegroundWindow($hwnd)
```

ShowWindow flags: `1`=Normal, `2`=Minimized, `3`=Maximized, `6`=Minimize, `9`=Restore

### Minimize Distracting Windows

```powershell
# Minimize all terminal/other windows before screenshot
$terms = @()
# ... collect handles matching '*Ubuntu*' or '*Terminal*'
foreach($h in $terms){ [W]::ShowWindow($h, 6) }
# ... take screenshot ...
# Restore after
foreach($h in $terms){ [W]::ShowWindow($h, 9) }
```

### Take Screenshot

```powershell
$bounds = [System.Windows.Forms.Screen]::PrimaryScreen.Bounds
$bmp = New-Object System.Drawing.Bitmap($bounds.Width, $bounds.Height)
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.CopyFromScreen(0, 0, 0, 0, $bmp.Size)
$bmp.Save("$env:USERPROFILE\screenshot.png")
$g.Dispose(); $bmp.Dispose()
```

Then read from Claude: `Read("/mnt/c/Users/Josh/screenshot.png")`

### Click at Screen Coordinates

```powershell
[System.Windows.Forms.Cursor]::Position = New-Object System.Drawing.Point($x, $y)
Start-Sleep -Milliseconds 100
[W]::Click()
```

### Send Keyboard Input

```powershell
[System.Windows.Forms.SendKeys]::SendWait('2')         # Key '2'
[System.Windows.Forms.SendKeys]::SendWait('{F5}')      # F5 refresh
[System.Windows.Forms.SendKeys]::SendWait('^+j')       # Ctrl+Shift+J
[System.Windows.Forms.SendKeys]::SendWait('{ESCAPE}')  # Escape
[System.Windows.Forms.SendKeys]::SendWait('^v')        # Ctrl+V (paste)
```

See `references/sendkeys-reference.md` for full escape syntax.

### Close System Dialogs (File Open, etc.)

```powershell
# Find dialog by title and send WM_CLOSE
$dialogHwnd = [IntPtr]::Zero
# ... EnumWindows looking for title -eq 'Open' ...
[W]::SendMessage($dialogHwnd, 0x0010, [IntPtr]::Zero, [IntPtr]::Zero)  # WM_CLOSE
```

### Paste via Clipboard (for DevTools Console)

```powershell
[System.Windows.Forms.Clipboard]::SetText("document.getElementById('btn').click()")
[System.Windows.Forms.SendKeys]::SendWait('^v')   # Paste
[System.Windows.Forms.SendKeys]::SendWait('{ENTER}')
```

## Common Pitfalls

| Problem | Solution |
|---------|----------|
| `$` eaten by bash | Write `.ps1` file, don't inline PowerShell |
| Terminal overlaps screenshot | Minimize `*Ubuntu*` windows first |
| `SetForegroundWindow` returns False | Windows restricts focus stealing; minimize other windows instead |
| Click hits wrong element | DPI scaling shifts coordinates; use JS console injection instead |
| C# `Add-Type` class name conflict | Use unique class names (W1, W2, WDemo, etc.) per script |
| File dialog opens unexpectedly | Parent click handler propagation; fix with `e.target.closest('button')` check |
| SendKeys special chars `()` | Escape as `{(}` `{)}` in SendKeys syntax |

## Workflow: Visual Web App Testing

1. **Start web server** (if needed) via Bash tool
2. **Take baseline screenshot** — write + execute screenshot script
3. **Interact** — send keystrokes or click coordinates
4. **Verify** — take follow-up screenshot, compare visually
5. **Fix issues** — edit source code
6. **Hard refresh** — send `Ctrl+Shift+R` to browser
7. **Re-verify** — screenshot again

For DOM-level verification, combine with Chrome DevTools MCP:
- Navigate headless Chrome to same URL
- Use `evaluate_script` to run JS assertions
- Use `take_snapshot` for a11y tree checks
