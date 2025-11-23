#Requires AutoHotkey v2.0

class MouseCtrl {
    static Move(x, y) {
        speed := Config.MouseSpeed
        if (GetKeyState("Shift", "P")) ; Fast mode
            speed := Config.MouseSpeedFast
        if (GetKeyState("Control", "P")) ; Slow mode
            speed := Config.MouseSpeedSlow
            
        MouseMove(x * speed, y * speed, 0, "R")
    }

    static LeftClick() {
        Click "Left"
    }

    static RightClick() {
        Click "Right"
    }
    
    static MiddleClick() {
        Click "Middle"
    }

    static Scroll(dist) {
        ; dist > 0 for up, < 0 for down
        if (dist > 0)
            Click "WheelUp"
        else
            Click "WheelDown"
    }
}
