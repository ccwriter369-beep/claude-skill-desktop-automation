# desktop-automation

A Claude Code skill for automating the Windows desktop from WSL2 using Desktop Commander MCP — take screenshots, click buttons, type text, manage windows, and visually test web apps in the real browser.

![Claude Code skill](https://img.shields.io/badge/Claude_Code-skill-blue)

## What it does

Controls the Windows desktop by writing PowerShell scripts and executing them through Desktop Commander's `start_process` tool. Captures real screenshots, moves the mouse, sends keystrokes, and manages window focus.

**Critical use case:** Visual testing of WebGL/3D apps (Three.js, Pixi.js, Canvas) that can't render in headless Chrome.

## Install

```bash
npx skills add desktop-automation
```

Or clone manually:

```bash
git clone https://github.com/ccwriter369-beep/claude-skill-desktop-automation \
  ~/.claude/skills/desktop-automation
```

**Prerequisite:** [Desktop Commander MCP](https://github.com/wonderwhy-er/DesktopCommanderMCP) must be installed and configured.

## Usage

```
take a screenshot
click the button
test it visually
control the browser
see what's on screen
automate the desktop
```

## When to use this vs Chrome DevTools MCP

| Scenario | Desktop Automation | Chrome DevTools |
|----------|-------------------|-----------------|
| WebGL / 3D apps | ✅ Yes | ❌ No GPU in headless |
| Real pixel screenshots | ✅ Yes | Partial |
| Click real UI buttons | ✅ Yes | ✅ Yes (via UIDs) |
| Read DOM / a11y tree | ❌ No | ✅ Yes (faster) |
| Network inspection | ❌ No | ✅ Yes |
| Non-browser apps | ✅ Yes | ❌ No |

**Best combo:** Chrome DevTools for DOM inspection + this skill for visual verification and WebGL apps.

## Core workflow

```
1. Write PowerShell script to /tmp/*.ps1
2. Execute via Desktop Commander start_process
3. Read screenshot from /mnt/c/Users/<user>/*.png
```

## Key rules

- Always write `.ps1` files — inline PowerShell fails (bash eats `$` signs)
- Save screenshots to `$env:USERPROFILE\filename.png` (Windows path)
- Read them from `/mnt/c/Users/<username>/filename.png` (WSL path)
- Minimize terminal windows before screenshots — they overlap
- Use unique C# class names per script to avoid `Add-Type` conflicts

## License

MIT
