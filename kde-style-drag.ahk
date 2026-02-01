#Requires AutoHotkey v2+
; Easy Window Dragging -- KDE style (based on the v1 script by Jonny) 
; https://www.autohotkey.com
; This script makes it much easier to move or resize a window: 1) Hold down
; the ALT key and LEFT-click anywhere inside a window to drag it to a new
; location; 2) Hold down ALT and RIGHT-click-drag anywhere inside a window
; to easily resize it; 3) Press ALT twice, but before releasing it the second
; time, left-click to minimize the window under the mouse cursor, right-click
; to maximize it, or middle-click to close it.

; The Double-Alt modifier is activated by pressing
; Alt twice, much like a double-click. Hold the second
; press down until you click.
;
; The shortcuts:
;  Alt + Left Button  : Drag to move a window.
;  Alt + Right Button : Drag to resize a window.
;  (deleted)Double-Alt + Left Button   : Minimize a window.
;  (deleted)Double-Alt + Right Button  : Maximize/Restore a window.
;  (deleted)Double-Alt + Middle Button : Close a window.
;
; You can optionally release Alt after the first
; click rather than holding it down the whole time.

; This is the setting that runs smoothest on my
; system. Depending on your video card and cpu
; power, you may want to raise or lower this value.
SetWinDelay 1.1

DRAG_TYPE := {
	OPACITY:	(1 << 0),
	RESIZE:		(1 << 1),
	MOVE:		(1 << 2),
	CLOSE:		(1 << 3),
	MAXIMIZE:	(1 << 4),
	MINIMIZE:	(1 << 5),
	ATTRIBUE:	(1 << 6),
	LOOP:		(1 << 7),
}

DRAG_BLOCKLIST := [
	; #param1		title be block
	; [#param2]		but excluded this
	; [#param3]		detail block type, default -1
	["ahk_exe explorer.exe", "ahk_class CabinetWClass"],
	["ahk_class Windows.UI.Core.CoreWindow"],
	["ahk_group genshin", , DRAG_TYPE.RESIZE|DRAG_TYPE.CLOSE],
	["ahk_exe StarRail.exe", , DRAG_TYPE.RESIZE|DRAG_TYPE.CLOSE],
	["ahk_exe helldivers2.exe", , DRAG_TYPE.RESIZE|DRAG_TYPE.CLOSE|DRAG_TYPE.MOVE],
	["ahk_class Qt5156QWindowIcon", , DRAG_TYPE.RESIZE|DRAG_TYPE.CLOSE],
]

CanAccessTitle(dragtype, hwnd := WinExist("A")) {

	if not IsNumber(hwnd) and not (hwnd := WinExist(hwnd))
		return

	for entry in DRAG_BLOCKLIST {

		block := entry[1]
		excluded := entry.has(2) ? entry[2] : ""
		; block all if ignore
		blocktype := entry.has(3) ? entry[3] : -1

		match := WinExist(block " ahk_id " hwnd)

		exception := excluded ? WinExist(excluded " ahk_id " hwnd) : false

		if match and not exception
			return dragtype & ~blocktype
	}
	return dragtype
}

#include utils-noro.ahk

; =====================================
; [Win+LButton Drag] move window
; ======================================
#LButton:: {

	; 记忆坐标系并更改
	coordModeOld := A_CoordModeMouse
	CoordMode("Mouse", "Screen")

	; 获得鼠标位置并获得光标指向的窗口
	MouseGetPos(&mouseX, &mouseY, &hwnd)

	; 如果处于最大化或最小化，屏蔽
	; 过滤窗口黑名单
	if not CanAccessTitle(DRAG_TYPE.MOVE, hwnd) {
		CoordMode("Mouse", coordModeOld)
		return
	}

	; 获得窗口初始位置.
	WinGetPos &winX, &winY,,, hwnd


	; 设置光标为`随意移动`
	SetSystemCursor(CURSOR_SIZEALL)

	if WinGetMinMax(hwnd) == WIN_MAXIMIZED {
		WinRestore(hwnd)
		sleep(200)
		WinGetPos &winX, &winY,,, hwnd
	}

	Loop {
		; 持续获取光标位置，直到松开
		if not GetKeyState("LButton", "P") {
			; 还原光标样式
			RestoreSystemCursor()
			break
		}
		; 获取鼠标新位置
		MouseGetPos(&mouseXNew, &mouseYNew)

		; 计算新位置相对距离
		mouseXNew -= mouseX
		mouseYNew -= mouseY

		; 将鼠标相对值应用到窗口坐标

		WinMove((winX + mouseXNew), (winY + mouseYNew),,, hwnd)
	}
	; 恢复坐标系
	CoordMode("Mouse", coordModeOld)

}

; =====================================
; [Win+Ctrl+WhellUp] increase transparency
; =====================================
^#WheelUp:: {
	; 获得鼠标位置并获得光标指向的窗口
	MouseGetPos(&mouseX, &mouseY, &hwnd)

	; 过滤窗口黑名单
	if not CanAccessTitle(DRAG_TYPE.OPACITY, hwnd)
		return

	opacity := WinGetTransparent(hwnd) || 255
	opacity += 16
	WinSetTransparent(opacity > 255 ? 255 : opacity, hwnd)
}

; =====================================
; [Win+Ctrl+WhellDown] decrease transparency
; =====================================
^#WheelDown:: {
	; 获得鼠标位置并获得光标指向的窗口
	MouseGetPos(&mouseX, &mouseY, &hwnd)

	; 过滤窗口黑名单
	if not CanAccessTitle(DRAG_TYPE.OPACITY, hwnd)
		return

	opacity := WinGetTransparent(hwnd) || 255
	opacity -= 8
	WinSetTransparent(opacity < 32 ? 32 : opacity, hwnd)
}

; =====================================
; [Win+MButton] toggle always on top
; =====================================
#MButton:: {
	; 获得鼠标位置并获得光标指向的窗口
	hwnd := WinGetID("A")

	; 过滤窗口黑名单
	if not CanAccessTitle(DRAG_TYPE.ATTRIBUE, hwnd)
		return

	choose := msgbox("否：点击穿透`n是：窗口置顶", WinGetTitle(hwnd), "YesNoCancel Icon?")
	switch choose, false {
		case "No":
			TrayTip(WinGetTitle(hwnd), "Click-Through toggled")
			; click-through only works when translucent
			; 0x20 = WS_EX_CLICKTHROUGH
			WinSetTransparent(WinGetTransparent(hwnd) || 255, hwnd)
			WinSetExStyle("^0x20", hwnd)
			return
		case "Yes":
			TrayTip(WinGetTitle(hwnd), "AlwaysOnTop toggled")
			WinSetAlwaysOnTop(-1, hwnd)
			return
	}
}

; =====================================
; [Win+WheelDown/up] loop window(s)
; you might install (this)[https://github.com/midrare/hyperenable]
; to prevent hyper key(office key) those trigger by ahk
; =====================================
#WheelDown:: {
	; 过滤窗口黑名单
	if not CanAccessTitle(DRAG_TYPE.LOOP)
		return

	Send("{blind}!{Esc}")
}
#WheelUp::{
	; 过滤窗口黑名单
	if not CanAccessTitle(DRAG_TYPE.LOOP)
		return

	Send("!+{Esc}")
}

; =====================================
; [Win+RButton Drag] resize
; =====================================
#RButton:: {
	coordModeOld := A_CoordModeMouse

	CoordMode("Mouse", "Screen")
/*	global g_DoubleAlt
	if g_DoubleAlt
	{
		MouseGetPos ,, &hwnd
		; Toggle between maximized and restored state.
		if WinGetMinMax(hwnd)
			WinRestore hwnd
		Else
			WinMaximize hwnd
		g_DoubleAlt := false
		return
	}
*/

	; Get the initial mouse position and window id, and
	; abort if the window is maximized.
	; 获得鼠标位置并获得光标指向的窗口
	MouseGetPos &KDE_X1, &KDE_Y1, &hwnd

	; 如果处于最大化或最小化，屏蔽
	; 过滤窗口黑名单
	if not CanAccessTitle(DRAG_TYPE.RESIZE, hwnd) or WinGetMinMax(hwnd){
		CoordMode("Mouse", coordModeOld)
		return
	}

	; Get the initial window position and size.
	WinGetPos &KDE_WinX1, &KDE_WinY1, &KDE_WinW, &KDE_WinH, hwnd

	; Define the window region the mouse is currently in.
	; The four regions are Up and Left, Up and Right, Down and Left, Down and Right.
	if (KDE_X1 < KDE_WinX1 + KDE_WinW / 2)
		KDE_WinLeft := 1
	else
		KDE_WinLeft := -1

	if (KDE_Y1 < KDE_WinY1 + KDE_WinH / 2)
		KDE_WinUp := 1
	else
		KDE_WinUp := -1

	if (KDE_WinLeft == 1 && KDE_WinUp == 1 || KDE_WinLeft == -1 && KDE_WinUp == -1) {
		SetSystemCursor(CURSOR_SIZENWSE)
	} else {
		SetSystemCursor(CURSOR_SIZENESW)
	}
	Loop
	{
		if !GetKeyState("RButton", "P") { ; Break if button has been released.
			RestoreSystemCursor()
			break
		}
		MouseGetPos &KDE_X2, &KDE_Y2 ; Get the current mouse position.
		; Get the current window position and size.
		WinGetPos &KDE_WinX1, &KDE_WinY1, &KDE_WinW, &KDE_WinH, hwnd
		KDE_X2 -= KDE_X1 ; Obtain an offset from the initial mouse position.
		KDE_Y2 -= KDE_Y1
		; Then, act according to the defined region.
		WinMove KDE_WinX1 + (KDE_WinLeft+1)/2*KDE_X2  ; X of resized window
			  , KDE_WinY1 +   (KDE_WinUp+1)/2*KDE_Y2  ; Y of resized window
			  , KDE_WinW  -     KDE_WinLeft  *KDE_X2  ; W of resized window
			  , KDE_WinH  -       KDE_WinUp  *KDE_Y2  ; H of resized window
			  , hwnd
		KDE_X1 := (KDE_X2 + KDE_X1) ; Reset the initial position for the next iteration.
		KDE_Y1 := (KDE_Y2 + KDE_Y1)
	}
	CoordMode("Mouse", coordModeOld)
}


/*; "Alt + MButton" may be simpler, but I like an extra measure of security for
; an operation like this.
#MButton::
{
	global g_DoubleAlt
	if g_DoubleAlt
	{
		MouseGetPos ,, &hwnd
		if (MsgBox("关闭窗口", ,"YesNo") == "Yes")
			WinClose hwnd
		g_DoubleAlt := false
		return
	}
}
*/
/*
; This detects "double-clicks" of the alt key.
~Alt::
{
	global g_DoubleAlt := (A_PriorHotkey = "~Alt" and A_TimeSincePriorHotkey < 400)
	Sleep 0
	KeyWait "Alt"  ; This prevents the keyboard's auto-repeat feature from interfering.
}
*/

; =====================================
; [Win+Ctrl+Click] minimize
; =====================================
#^LButton:: {
	MouseGetPos ,, &hwnd

	; 过滤窗口黑名单
	if not CanAccessTitle(DRAG_TYPE.MINIMIZE, hwnd)
		return

	WinMinimize("ahk_id " hwnd)
}

; =====================================
; [Win+Ctrl+MButton] toggle maximize
; =====================================
#^MButton:: {

	MouseGetPos ,, &hwnd

	; 过滤窗口黑名单
	if not CanAccessTitle(DRAG_TYPE.MAXIMIZE, hwnd)
		return

	winSizeStatus := WinGetMinMax("ahk_id " hwnd)

	if (winSizeStatus == WIN_MAXIMIZED)
		WinRestore("ahk_id " hwnd)
	else if (winSizeStatus == WIN_NORMAL)
		WinMaximize("ahk_id " hwnd)

}

; =====================================
; [Win+Ctrl+RButton] close
; =====================================
#^RButton:: {
	MouseGetPos ,, &hwnd

	; 过滤窗口黑名单
	if not CanAccessTitle(DRAG_TYPE.CLOSE, hwnd)
		return

	WinClose("ahk_id " hwnd)
}

