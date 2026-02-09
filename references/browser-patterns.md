# Browser Automation Patterns

## Finding the Right Chrome Window

Chrome creates many processes. Find the one with the right window title:

```powershell
$gw = [IntPtr]::Zero
[W]::EnumWindows([W+EnumWindowsProc]{
    param($h,$l)
    $sb = New-Object System.Text.StringBuilder(256)
    [W]::GetWindowText($h,$sb,256)|Out-Null
    $t = $sb.ToString()
    # Match by page title (appears in window title)
    if ($t -like '*My App Title*') { $script:gw = $h }
    return $true
},[IntPtr]::Zero)|Out-Null
```

**Gotcha**: If Chrome DevTools MCP is running, there's a separate headless Chrome
instance with title "about:blank - Google Chrome (Ubuntu-24.04)". Don't confuse it
with the user's actual browser.

## Tab Switching

When a Chrome window has multiple tabs:
```powershell
[System.Windows.Forms.SendKeys]::SendWait('^1')    # Switch to tab 1
[System.Windows.Forms.SendKeys]::SendWait('^2')    # Switch to tab 2
[System.Windows.Forms.SendKeys]::SendWait('^{TAB}') # Next tab
```

## Injecting JavaScript via Console

When pixel-clicking is unreliable (DPI scaling), inject JS through the browser console:

```powershell
# 1. Open Console
[System.Windows.Forms.SendKeys]::SendWait('^+j')
Start-Sleep -Milliseconds 2000

# 2. Paste JS via clipboard (avoids SendKeys escaping issues)
[System.Windows.Forms.Clipboard]::SetText("document.getElementById('my-btn').click()")
Start-Sleep -Milliseconds 200
[System.Windows.Forms.SendKeys]::SendWait('^v')
Start-Sleep -Milliseconds 300

# 3. Execute
[System.Windows.Forms.SendKeys]::SendWait('{ENTER}')
Start-Sleep -Milliseconds 2000

# 4. Close Console
[System.Windows.Forms.SendKeys]::SendWait('^+j')
```

**Note**: Chrome may block clipboard paste in the Console on first use. The user
may need to have previously typed "allow pasting" in the Console. If paste fails,
fall back to typing the command character by character with SendKeys (escape
parentheses as `{(}` and `{)}`).

## Refreshing After Code Changes

```powershell
# Soft refresh (uses cache)
[System.Windows.Forms.SendKeys]::SendWait('{F5}')

# Hard refresh (bypasses cache - use after editing JS/CSS)
[System.Windows.Forms.SendKeys]::SendWait('^+r')
```

Always wait 2-4 seconds after refresh for Three.js/WebGL apps to initialize.

## Handling File Dialogs

File input clicks (`<input type="file">`) open native OS file dialogs. These block
the browser window and can't be dismissed by SendKeys to the browser.

**Close file dialog**:
```powershell
# Method 1: Find and send WM_CLOSE
$dialogHwnd = [IntPtr]::Zero
# ... EnumWindows for title -eq 'Open' ...
[W]::SendMessage($dialogHwnd, 0x0010, [IntPtr]::Zero, [IntPtr]::Zero)

# Method 2: Focus dialog and press Escape
[W]::SetForegroundWindow($dialogHwnd)
[System.Windows.Forms.SendKeys]::SendWait('{ESCAPE}')
```

**Prevention**: If a drop zone triggers file dialog on click, add guard in the
click handler: `if (e.target.closest('button')) return;`

## Combined Workflow: Chrome DevTools + Desktop Automation

Best results come from using both tools together:

1. **Chrome DevTools MCP** → Navigate headless browser to `localhost:PORT`
2. **Chrome DevTools** → `take_snapshot` to get DOM structure and UIDs
3. **Chrome DevTools** → `evaluate_script` to test JS logic
4. **Desktop Commander** → Screenshot real browser for visual verification
5. **Desktop Commander** → SendKeys for keyboard shortcuts (1-4, WASD, etc.)
6. **Chrome DevTools** → `list_console_messages` to check for JS errors
7. **Desktop Commander** → Screenshot to verify visual result

This combo gives you DOM inspection + visual verification + JS execution.
