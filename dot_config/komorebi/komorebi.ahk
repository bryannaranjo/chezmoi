    #Requires AutoHotkey v2.0
#SingleInstance Force

; Start komorebi only if it's not already running. This makes the script
; safe whether you launch it directly, via YASB (which already starts
; komorebi), or via Windows startup.
if !ProcessExist("komorebi.exe") {
    RunWait("komorebic.exe start", , "Hide")
    Sleep(1000)
}

; Hide the Windows taskbar via `thide start`.
; thide is a CLI tool that executes its subcommand and exits, so no
; ProcessExist guard is needed (the process won't be running afterwards).
Sleep(1500)            ; brief pause so YASB/komorebi can settle first
Run('thide start', , "Hide")

; disable mouse follow at startupa
Run('komorebic mouse-follows-focus disable',, 'Hide')

; =============================================================================
; 1. PATH SETUP
; =============================================================================
; If komorebi is in your PATH, just "komorebic.exe" is fine. 
; If not, replace this with the full path like: "C:\Users\YourName\AppData\Local\bin\komorebic.exe"
global komorebic_path := "komorebic.exe"

; This function ensures every command runs correctly and hidden
K(cmd) {
    try {
        Run(komorebic_path . " " . cmd, , "Hide")
    } catch Error as e {
        MsgBox("Failed to run komorebi command: " . cmd . "`n`nError: " . e.Message)
    }
}
; =============================================================================
; 2. FOCUS & MOVEMENT
; =============================================================================
; Arrow Focus (Alt + Arrows)
!Left::K("focus left")
!Down::K("focus down")
!Up::K("focus up")
!Right::K("focus right")

; Arrow Move (Alt + Shift + Arrows)
!+Left::K("move left")
!+Down::K("move down")
!+Up::K("move up")
!+Right::K("move right")

; Vim Focus (Alt + HJKL)
!h::K("focus left")
!j::K("focus down")
!k::K("focus up")
!l::K("focus right")

; Vim Move (Alt + Shift + HJKL)
!+h::K("move left")
!+j::K("move down")
!+k::K("move up")
!+l::K("move right")

; =============================================================================
; 3. STACKING / TABS
; =============================================================================
; Stack Directional - Arrows (Ctrl + Alt + Arrows)
^!Left::K("stack left")
^!Down::K("stack down")
^!Up::K("stack up")
^!Right::K("stack right")

; Stack Directional - Vim (Ctrl + Alt + HJKL)
^!h::K("stack left")
^!j::K("stack down")
^!k::K("stack up")
^!l::K("stack right")

; Cycle Stacked Windows (Alt + [ and Alt + ])
![::K("cycle-stack previous")
!]::K("cycle-stack next")

; Unstack Current Window (Alt + U)
!u::K("unstack")

; =============================================================================
; 4. Window Management
; =============================================================================
!f::K("toggle-float")
!o::K("toggle-monocle")
!m::K("minimize")
!+m::K("unminimize")
!w::K("toggle-workspace-layer")
!t::K("toggle-transparency")
!p::K("toggle-pause")           ; Alt+P pause/unpause komorebi tiling on focused workspace

; Equalize layout (rebalance window splits)
!e::K("retile")


; =============================================================================
; 5. ULTRAWIDE & WORKSPACES
; =============================================================================
!Enter::K("promote-swap")     ; Promote to Center
;^!Left::K("promote focus")      ; Promote focused window to master without re-aiming
;^!Right::K("cycle-layout next") ; Fast cycle layouts (e.g. Ultrawide Column Split, BSP, Vertical)

; Sizing (Horizontal & Vertical increments)
!=::K("resize-axis horizontal increase")
!-::K("resize-axis horizontal decrease")
!+=::K("resize-axis vertical increase")
!+-::K("resize-axis vertical decrease")

; Workspace Focus (Alt + 1..4)
!1::K("focus-workspace 0")
!2::K("focus-workspace 1")
!3::K("focus-workspace 2")
!4::K("focus-workspace 3")

; Move Window & Follow Focus (Alt + Shift + 1..4)
!+1::K("move-to-workspace 0")
!+2::K("move-to-workspace 1")
!+3::K("move-to-workspace 2")
!+4::K("move-to-workspace 3")

; Send Window Silently (Alt + Ctrl + 1..4)
!^1::K("send-to-workspace 0")
!^2::K("send-to-workspace 1")
!^3::K("send-to-workspace 2")
!^4::K("send-to-workspace 3")

; =============================================================================
; 6. UTILITIES
; =============================================================================
!+r::K("reload-configuration")
!+q::K("close")
!^m::K("toggle-mouse-follows-focus")

; Cycle to the next layout style
!+.:: {
    static toggle := false
    toggle := !toggle
    
    if toggle {
        K("change-layout ultrawide-vertical-stack")
    } else {
        K("change-layout columns")
    }
}

; Ctrl + Alt + T to launch Terminal
^!t:: {
    Run("wt.exe")
}
; Ctrl + Alt + shift + T to launch WezTerm
^!+t:: {
    Run('"C:\Program Files\WezTerm\wezterm-gui.exe"')
}

; Ctrl+Alt+X: full teardown — stop komorebi, thide, yasb, then exit this AHK script.
^!x:: {
    try RunWait('komorebic.exe stop', , 'Hide')
    try RunWait('thide stop', , 'Hide')
    try RunWait('yasbc.exe stop', , 'Hide')
    ExitApp()
}