# SendKeys Reference

`[System.Windows.Forms.SendKeys]::SendWait(keys)` sends keystrokes to the active window.

## Special Characters

These must be escaped with braces:

| Char | SendKeys | Example |
|------|----------|---------|
| `+` | `{+}` | Plus sign |
| `^` | `{^}` | Caret |
| `%` | `{%}` | Percent (also Alt modifier) |
| `~` | `{~}` | Tilde (also Enter) |
| `(` | `{(}` | Open paren |
| `)` | `{)}` | Close paren |
| `{` | `{{}` | Open brace |
| `}` | `{}}` | Close brace |
| `[` | `{[}` | Open bracket |
| `]` | `{]}` | Close bracket |

## Modifier Keys

| Modifier | Symbol | Example |
|----------|--------|---------|
| Shift | `+` | `+a` = Shift+A |
| Ctrl | `^` | `^c` = Ctrl+C |
| Alt | `%` | `%{F4}` = Alt+F4 |
| Combos | chain | `^+j` = Ctrl+Shift+J |

## Named Keys

```
{ENTER}  {TAB}  {ESCAPE} or {ESC}
{BACKSPACE} or {BS}  {DELETE} or {DEL}
{UP} {DOWN} {LEFT} {RIGHT}
{HOME} {END} {PGUP} {PGDN}
{F1} through {F24}
{INSERT}  {CAPSLOCK}  {NUMLOCK}  {SCROLLLOCK}
{PRTSC}  {BREAK}
```

## Repeat Keys

`{KEY count}` — e.g., `{TAB 3}` sends Tab three times.

## Common Patterns

```powershell
# Refresh browser
[System.Windows.Forms.SendKeys]::SendWait('{F5}')

# Hard refresh (bypass cache)
[System.Windows.Forms.SendKeys]::SendWait('^+r')

# Open DevTools Console
[System.Windows.Forms.SendKeys]::SendWait('^+j')

# Select all + copy
[System.Windows.Forms.SendKeys]::SendWait('^a')
[System.Windows.Forms.SendKeys]::SendWait('^c')

# Type text (letters/numbers are literal)
[System.Windows.Forms.SendKeys]::SendWait('hello world')

# Focus address bar
[System.Windows.Forms.SendKeys]::SendWait('^l')

# Switch tabs
[System.Windows.Forms.SendKeys]::SendWait('^{TAB}')   # Next tab
[System.Windows.Forms.SendKeys]::SendWait('^+{TAB}')  # Previous tab
[System.Windows.Forms.SendKeys]::SendWait('^1')        # First tab

# Close tab / window
[System.Windows.Forms.SendKeys]::SendWait('^w')        # Close tab
[System.Windows.Forms.SendKeys]::SendWait('%{F4}')     # Close window

# Minimize all (Show Desktop)
# Use Shell.Application COM object instead:
# $shell = New-Object -ComObject Shell.Application
# $shell.MinimizeAll()
```

## Notes

- `SendWait` blocks until target processes the keystroke. Use `Send` for fire-and-forget.
- If typing into an input field, click it first to ensure focus.
- Doesn't work with elevated (admin) windows from a non-elevated process.
- For passwords or sensitive input, consider direct clipboard approach instead.
