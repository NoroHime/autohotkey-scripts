#Requires AutoHotkey v2+

#include permission-privileges.ahk
#include utils-noro.ahk
#include states-manager.ahk

; 使MouseMove即时完成
SetDefaultMouseSpeed(1)

;============================================
; 国际服、国服、云原神支持
;============================================
GroupAdd("genshin", "ahk_exe YuanShen.exe")
GroupAdd("genshin", "ahk_exe GenshinImpact.exe")
GroupAdd("genshin", "ahk_exe Genshin Impact Cloud Game.exe")

GroupAdd("QQchannel", "QQ频道")

subjects.assign({
	genshin: "ahk_group genshin",
	simulator: "ahk_class Qt5156QWindowIcon",
})

#HotIf WinActive(subjects.genshin)
	~*M::
	*g:: {
		ControlClick2(31, 58, subjects.simulator)
		MouseMove2(0.5, 0.5)
	}
	*^z:: {
		ControlClick2(64, 133, subjects.simulator)
	}
	*z:: {
		ControlClick2(64, 133, subjects.simulator)
		ControlClick2(24, 299, subjects.simulator)
	}
	*x:: {
		ControlClick2(24, 299, subjects.simulator)
	}
	*c:: {
		ControlClick2(78, 250, subjects.simulator)
	}
	*v:: {
		ControlClick2(503, 113, subjects.simulator)
	}
	*b:: {
		ControlClick2(513, 103, subjects.simulator)
	}
	*^v::  
	*^n:: {
		ControlClick2(361, 275, subjects.simulator)
	}
	*^e:: {
		ControlClick2(539, 382, subjects.simulator)
		Sleep(1000)
		ControlClick2(366, 251, subjects.simulator)

	}
#HotIf

#HotIf WinActive(subjects.simulator)
	^v::
	v:: {
		clipOld := A_Clipboard
		account := StrSplit(A_Clipboard, A_Tab)

		if not account.Length == 2
		return

		tel := account[1]
		pw := account[2]

		if A_ThisHotkey = "^v" {
			; logout
			Click2(542, 384)
			Sleep(300)

			; confirm
			Click2(313, 242)
			Sleep(500)
		}
		; login another
		Click2(288, 315)
		Sleep(150)

		; pw login
		Click2(236, 359)
		Sleep(150)

		; tel
		Click2(291, 169)
		Sleep(100)
		A_Clipboard := tel
		SendInput("^v")
		ClipWait
		Sleep(100)

		; pw
		Click2(291, 220)
		Sleep(100)
		A_Clipboard := pw
		ClipWait
		SendInput("^v")
		Sleep(100)

		; agreed
		Click2(159, 260)
		Sleep(100)

		; enter
		Click2(291, 301)
		Sleep(100)
		A_Clipboard := clipOld
	}

	*space:: {
		BlockInput("MouseMove")
		Click2(414, 195)
		Sleep(200)
		MouseClickDrag(, 310, 388, 310, -388)
		KeyWait("Space")
		Click2(306, 331)
		Sleep(200)
		Click2(296, 268)
		BlockInput("MouseMoveOff")
		if are("genshin", "LEGEND") and WinExist(subjects.genshin)
			WinActivate(subjects.genshin)
		Sleep(1000)
 	}

#HotIf


SetTimer(SimulatorDaemon, -1000)

; SimulatorDaemon() {
; 	TrayTip("Simulator Daemon Running")
; 	loop {
; 		if WinExist(subjects.simulator) {
; 			if ImageSearch2("simulator.accountswitch.570x380.png", 133, 221, 447, 355, subjects.simulator) {
; 				echo("start switching", , , subjects.simulator)
; 				try {
; 					hwnd := WinExist("A")
; 				} catch as e {
; 					hwnd := 0
; 				}
; 				; 展开列表
; 				loop {
; 					echo("展开列表", , , subjects.simulator)
; 					ControlClick2(414, 195, subjects.simulator)
; 					Sleep(800)
; 				} until ImageSearch2("simulator.accountswitch.open.570x380.png", 397, 240, 447, 355, subjects.simulator)

; 				BlockInput("On")
; 				WinActivate(subjects.simulator)
; 				WinWaitActive(subjects.simulator)
; 				Sleep(100)
; 				pos := RememberMouse()
; 				MouseClickDrag(, 310, 388, 310, -388)
; 				RestoreMouse(pos)
; 				if hwnd {
; 					WinActivate(hwnd)
; 					WinWaitActive(hwnd)
; 				}
; 				BlockInput("Off")
; 				; 拖拽列表
; 				loop {
; 					echo("拖拽列表", , , subjects.simulator)
; 					Sleep(200)
; 				} until ImageSearch2("simulator.accountswitch.end.570x380.png", 221, 353, 374, 396, subjects.simulator)
; 				; 点击最后
; 				loop {
; 					echo("点击最后", , , subjects.simulator)
; 					ControlClick2(306, 331, subjects.simulator)
; 					Sleep(100)
; 				} until ImageSearch2("simulator.accountswitch.570x380.png", 133, 221, 447, 355, subjects.simulator)
; 				; 确认切换
; 				ControlClick2(296, 268, subjects.simulator)
; 				; 进门
; 				loop {
; 					echo("进门", , , subjects.simulator)
; 					Sleep(100)
; 				} until ImageSearch2("simulator.accountswitch.gate.570x380.png", 526, 367, 552, 394, subjects.simulator)
; 				ControlClick2(0.5, 0.5, subjects.simulator)

; 			}
; 			Sleep(1000)
; 		} else 
; 			Sleep(10000)
; 	}
; }

SimulatorDaemon() {
	TrayTip("Simulator Daemon Running")
	loop {
		if WinExist(subjects.simulator) {
			if ImageSearch2("simulator.accountswitch.570x380.png", 133, 221, 447, 355, subjects.simulator) {
				echo("start switching", , , subjects.simulator)
				try {
					hwnd := WinExist("A")
				} catch as e {
					hwnd := 0
				}
				; 展开列表
				echo("expand list", , , subjects.simulator)
				loop {
					ControlClick2(414, 195, subjects.simulator)
					Sleep(500)
				} until ImageSearch2("simulator.accountswitch.open.570x380.png", 397, 240, 447, 355, subjects.simulator)

				; 拖动到底部
				echo("dragging list", , , subjects.simulator)
				loop {
					ControlClick2(310, 259, subjects.simulator, "WD")
					Sleep(50)
				} until ImageSearch2("simulator.accountswitch.end.570x380.png", 221, 353, 374, 396, subjects.simulator)

				; 点击最后一个
				echo("click last", , , subjects.simulator)
				loop {
					ControlClick2(306, 331, subjects.simulator)
					Sleep(100)
				} until ImageSearch2("simulator.accountswitch.570x380.png", 133, 221, 447, 355, subjects.simulator)
				; 确认切换
				ControlClick2(296, 268, subjects.simulator)
				; 进门
				loop {
					Sleep(100)
				} until ImageSearch2("simulator.accountswitch.gate.570x380.png", 526, 367, 552, 394, subjects.simulator)
				ControlClick2(0.5, 0.5, subjects.simulator)

			}
			Sleep(1000)
		} else 
			Sleep(10000)
	}
}
