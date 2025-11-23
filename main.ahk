#Requires AutoHotkey v2.0
#SingleInstance Force
#Include lib\Config.ahk
#Include lib\MouseControl.ahk
#Include lib\WindowTiling.ahk

; ==============================================================================
; Initialization
; ==============================================================================
TraySetIcon "shell32.dll", 42 ; Set a custom icon
A_MaxHotkeysPerInterval := 200

; ==============================================================================
; Mouse Control Layer (CapsLock)
; ==============================================================================
; This disables the default CapsLock toggle behavior.
; To toggle CapsLock, use Shift + CapsLock (default behavior usually works if not suppressed)
; or we can add a specific bind.
SetCapsLockState "AlwaysOff"

; Toggle CapsLock with Alt + CapsLock if needed
!CapsLock::SetCapsLockState !GetKeyState("CapsLock", "T")

#HotIf GetKeyState("CapsLock", "P")

; --- Movement (IJKL and WASD) ---
i::MouseCtrl.Move(0, -1)
k::MouseCtrl.Move(0, 1)
j::MouseCtrl.Move(-1, 0)
l::MouseCtrl.Move(1, 0)

w::MouseCtrl.Move(0, -1)
s::MouseCtrl.Move(0, 1)
a::MouseCtrl.Move(-1, 0)
d::MouseCtrl.Move(1, 0)

; --- Clicks ---
u::MouseCtrl.LeftClick()
o::MouseCtrl.RightClick()
p::MouseCtrl.MiddleClick()
Space::MouseCtrl.LeftClick() ; Space as left click is ergonomic

; --- Scroll ---
y::MouseCtrl.Scroll(1)  ; Up
h::MouseCtrl.Scroll(-1) ; Down

#HotIf

; ==============================================================================
; Window Tiling (Win + Alt + Keys)
; ==============================================================================

; --- Focus Window (Win + Arrow or Alt + Shift + HJKL) ---
; Overrides default Windows Snap (Win+Arrow) for better tiling workflow
#Left::WindowTiling.Focus("Left")
#Right::WindowTiling.Focus("Right")
#Up::WindowTiling.Focus("Top")
#Down::WindowTiling.Focus("Bottom")

; Vim-style Focus (Alt + Shift + HJKL) - Win+L is reserved by system
!+h::WindowTiling.Focus("Left")
!+l::WindowTiling.Focus("Right")
!+k::WindowTiling.Focus("Top")
!+j::WindowTiling.Focus("Bottom")

; --- Move Window (Win + Alt + Keys) ---
; --- Halves ---
#!h::WindowTiling.Snap("Left")
#!l::WindowTiling.Snap("Right")
#!k::WindowTiling.Snap("Top")
#!j::WindowTiling.Snap("Bottom")

#!Left::WindowTiling.Snap("Left")
#!Right::WindowTiling.Snap("Right")
#!Up::WindowTiling.Snap("Top")
#!Down::WindowTiling.Snap("Bottom")

; --- Quarters ---
#!u::WindowTiling.Snap("TopLeft")
#!i::WindowTiling.Snap("TopRight")
#!n::WindowTiling.Snap("BottomLeft")
#!m::WindowTiling.Snap("BottomRight")

; --- Other ---
#!Enter::WindowTiling.Snap("Maximize") ; Full screen with gaps
#!c::WindowTiling.Snap("Center")
#!BackSpace::WinClose("A") ; Close active window

; ==============================================================================
; System
; ==============================================================================
^!r::Reload ; Ctrl + Alt + R to reload script
