<img width="1000" height="562" alt="download" src="https://github.com/user-attachments/assets/c1d3a744-6694-449a-8348-9522bd51ce3a" />
﻿# WSM Desktop Launcher

Launch Windows Subsystem for macOS (WSM) directly in a hardware-accelerated native GPU window (`REIMS_VGPU_WINDOW=1`) with automatic Windows-to-macOS clipboard sync.

## Features
- **Native GPU Window:** Bypasses single-app capture and VNC compression for smooth 60-120+ FPS desktop and Liquid Glass rendering.
- **Automatic Clipboard Sync:** Syncs text copied on Windows (`Ctrl+C`) straight to macOS (`Cmd+V` / `Edit > Paste`).
- **Clean Menu Rendering:** Stops background `wsmd` capture processes so dropdown menus and popups never duplicate or flicker.

## Setup & Usage
1. Ensure you have an existing, working WSM installation with `wsm-default` provisioned.
2. Shut down any running macOS instance cleanly (`Apple menu > Shut Down...`) and exit WSM.
3. Download `macOS-Desktop.ps1` and `clipboard-sync.ps1` from this repository and place both files inside your root WSM folder (next to `bin/` and `runtime/`).
4. Right-click `macOS-Desktop.ps1` and select **Run with PowerShell** (wait ~35-45 seconds for the native GPU window to load the desktop).
5. Always shut down via **Apple menu > Shut Down...** inside macOS when finished.
