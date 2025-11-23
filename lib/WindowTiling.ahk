#Requires AutoHotkey v2.0

class WindowTiling {
    static Snap(position) {
        try {
            hwnd := WinGetID("A")
        } catch {
            return
        }

        ; Get the monitor handle where the window is currently located
        hMonitor := DllCall("User32\MonitorFromWindow", "Ptr", hwnd, "UInt", 2, "Ptr") ; 2 = MONITOR_DEFAULTTONEAREST
        
        ; Get Work Area (excludes taskbar)
        NumPut("UInt", 40, MONITORINFO := Buffer(40))
        DllCall("User32\GetMonitorInfo", "Ptr", hMonitor, "Ptr", MONITORINFO)
        
        WALeft   := NumGet(MONITORINFO, 20, "Int")
        WATop    := NumGet(MONITORINFO, 24, "Int")
        WARight  := NumGet(MONITORINFO, 28, "Int")
        WABottom := NumGet(MONITORINFO, 32, "Int")
        
        W := WARight - WALeft
        H := WABottom - WATop
        
        gap := Config.GapSize
        pad := Config.ScreenPadding

        ; Default to full screen (Maximize-ish)
        NewX := WALeft + pad
        NewY := WATop + pad
        NewW := W - (2 * pad)
        NewH := H - (2 * pad)

        if (position == "Left") {
            NewW := (W / 2) - pad - (gap / 2)
        } else if (position == "Right") {
            NewX := WALeft + (W / 2) + (gap / 2)
            NewW := (W / 2) - pad - (gap / 2)
        } else if (position == "Top") {
            NewH := (H / 2) - pad - (gap / 2)
        } else if (position == "Bottom") {
            NewY := WATop + (H / 2) + (gap / 2)
            NewH := (H / 2) - pad - (gap / 2)
        } else if (position == "TopLeft") {
            NewW := (W / 2) - pad - (gap / 2)
            NewH := (H / 2) - pad - (gap / 2)
        } else if (position == "TopRight") {
            NewX := WALeft + (W / 2) + (gap / 2)
            NewW := (W / 2) - pad - (gap / 2)
            NewH := (H / 2) - pad - (gap / 2)
        } else if (position == "BottomLeft") {
            NewY := WATop + (H / 2) + (gap / 2)
            NewW := (W / 2) - pad - (gap / 2)
            NewH := (H / 2) - pad - (gap / 2)
        } else if (position == "BottomRight") {
            NewX := WALeft + (W / 2) + (gap / 2)
            NewY := WATop + (H / 2) + (gap / 2)
            NewW := (W / 2) - pad - (gap / 2)
            NewH := (H / 2) - pad - (gap / 2)
        } else if (position == "Center") {
            NewW := W * 0.7
            NewH := H * 0.7
            NewX := WALeft + (W - NewW) / 2
            NewY := WATop + (H - NewH) / 2
        }

        try {
            WinRestore(hwnd)
            WinMove(NewX, NewY, NewW, NewH, hwnd)
        }
    }

    static Focus(direction) {
        try {
            hwnd := WinGetID("A")
            WinGetPos(&AX, &AY, &AW, &AH, hwnd)
            ACX := AX + (AW / 2)
            ACY := AY + (AH / 2)
        } catch {
            return
        }

        bestHwnd := 0
        minDist := 99999999

        ; Get all windows
        ids := WinGetList()
        for id in ids {
            if (id == hwnd)
                continue
            
            ; Basic visibility checks
            if (!WinExist(id))
                continue
            style := WinGetStyle(id)
            if ((style & 0x10000000) == 0) ; WS_VISIBLE
                continue
            if ((style & 0x20000000) != 0) ; WS_MINIMIZE
                continue
            
            ; Filter out small windows or tooltips (optional heuristic)
            WinGetPos(&WX, &WY, &WW, &WH, id)
            if (WW < 50 || WH < 50)
                continue

            ; Check if it's a real application window (has title)
            if (WinGetTitle(id) == "")
                continue

            WCX := WX + (WW / 2)
            WCY := WY + (WH / 2)

            match := false
            dist := 0

            ; Weighted distance calculation
            ; We penalize the perpendicular axis to prefer windows "straight" in that direction
            if (direction == "Left") {
                if (WCX < ACX) { 
                    match := true
                    dist := (ACX - WCX) + Abs(ACY - WCY) * 3
                }
            } else if (direction == "Right") {
                if (WCX > ACX) {
                    match := true
                    dist := (WCX - ACX) + Abs(ACY - WCY) * 3
                }
            } else if (direction == "Top") {
                if (WCY < ACY) {
                    match := true
                    dist := (ACY - WCY) + Abs(ACX - WCX) * 3
                }
            } else if (direction == "Bottom") {
                if (WCY > ACY) {
                    match := true
                    dist := (WCY - ACY) + Abs(ACX - WCX) * 3
                }
            }

            if (match && dist < minDist) {
                minDist := dist
                bestHwnd := id
            }
        }

        if (bestHwnd) {
            WinActivate(bestHwnd)
        }
    }
}
