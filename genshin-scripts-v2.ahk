#Requires AutoHotkey v2+

#include permission-privileges.ahk
PrivilegeWhatever()
#include utils-noro.ahk
#include dynamic-config.ahk
#include states-manager.ahk
#WinActivateForce
; 使MouseMove即时完成
SetDefaultMouseSpeed(1)

;============================================
; 国际服、国服、云原神支持
;============================================
GroupAdd("genshin", "ahk_exe YuanShen.exe")
GroupAdd("genshin", "ahk_exe GenshinImpact.exe")
GroupAdd("genshin", "ahk_exe Genshin Impact Cloud Game.exe")

GroupAdd("QQchannel", "QQ频道")

states.assign("TYPING", "MACROING", "ALTMODE", "REPEAT_F", "MAP", "WAITING", "REPEAT_SPACE", "LEGEND")

subjects.assign({
	genshin: "ahk_group genshin",
	simulator: "ahk_class Qt5156QWindowIcon",
	qqchannel: "QQ频道",
})



ConfirmPrimaryButton(restore := false) {

	if (restore)
		RememberMouse()
	; if found := IsPixelColor(0.8074, 0.9370, 0xffcb32, [0.8504, 0.9509])
	if found := IsPixelColor(0.0453, 0.6815, 0xffcb32, [0.9539, 0.9713])
		Click2(found)
	else
		Click2(0.96, 0.93)

	Sleep(50)

	if (restore)
		RestoreMouse()
}

ConfirmPrompt() {
	Click2(0.575, 0.7)
}

IsMapOpened() {
	return not IsMouseAtCenter(, "Window") or are("genshin", "MAP")
}

OpenCoopList(timeout := 10000) {
	return FunctionUntilColor( () => WinActive(subjects.genshin) && SendInput("{blind}{f2}"), 0xD3BC8E, 0.0578, 0.0435, 0, timeout, 20 )
}

IsOnCoopList() {
	return IsPixelColor(0.0578, 0.0435, 0xD3BC8E, 0)
}

SendMessage(texts*) {

	len := texts.Length
	idx := Random(1, len)

	OpenChat()
	PasteMessage(texts[idx])
	Sleep(1)
	SendInput("{enter}")
	Sleep(1)
	SendInput("{Esc}")
	; SendUntilNotColor("{esc}", 0xffcb32, 0.3355, 0.9370, 10, 1000, 20)
}

PasteMessage(text) {
	Sleep(1)
	SendInput("{Ctrl up}")
	clipOld := A_Clipboard
	A_Clipboard := text
	SendInput("^v")
	Sleep(60)
	A_Clipboard := clipOld
}

OpenChat(timeout := 1000) {
	return SendUntilColor("{enter}", 0xFFFFFF, 0.333, 0.94, 20, timeout, 100)
}

CoopListSearch(join := true) {

	; 找到清除按钮则点击
	if (found := IsPixelColor(0.7941, 0.1111, 0xff5c5c, 40)) {

		Click2(0.7941, 0.1111)

		; 发送列表偏移
		RememberMouse()
		MouseMove2(0.5, 0.5)
		loop 3 {
			Click("WD")
			Sleep(5)
		}
		RestoreMouse()

		Click2(0.7941, 0.1111)
	} else
	; 粘贴按钮
		Click2(0.7941, 0.1111)

	; 搜索按钮
	Click2(0.87, 0.1)

	Sleep(90)

	loop 4 {
		; 申请加入

		if join
			Click2(0.87, 0.22)

		Sleep(90)
	}
}

QuitMultiplay(confirm := false) {
	if OpenCoopList() {

		FunctionUntilNotColor(()=>WinActive(subjects.genshin) && Click2(0.865, 0.96), 0xffcb32, 0.0578, 0.0435, 2)

		if (confirm) {
			WaitUntilColor(0xffcb32, 0.5191, 0.7009, 5, 2000)
			ConfirmPrompt()
		}
	}
}

; ===================================
; Genshin Impact - Map
; ===================================
#HotIf WinActive(subjects.genshin) and IsMapOpened() and not states.genshin & states.TYPING
	; stop macroing
	*^WheelUp:: {
		BlockInput("MouseMove")
		if AspectRatio.is("ultrawide")
			Click2(0.0457, 0.4093)
		else
			Click2(0.0230, 0.4104)
	}
	*^WheelDown:: {
		BlockInput("MouseMove")
		if AspectRatio.is("ultrawide")
			Click2(0.0449, 0.5870)
		else
			Click2(0.0242, 0.5875)
	}

	~*Ctrl:: {
		KeyWait("Ctrl")
		BlockInput("MouseMoveOff")
	}

	~$*F:: {
		if not GetKeyState("LButton") {
			RememberMouse()
			ConfirmPrimaryButton()
			RestoreMouse()
			never("genshin", "MAP")
		}
	}

	*RButton:: {

		if (are("genshin", "WAITING")) {
			Click()
			Sleep(100)
			Click2(0.1938, 0.9380)

			loop 5 {
				SendInput("{esc}")
				Sleep(100)
			}

			never("genshin", "WAITING")
			return
		}

		try {
			hwnd := WinGetID("A")
		} catch as e {
			hwnd := 0
		}

		pos := RememberMouse()

		if not hwnd or not IsMouseOver(hwnd) {

			MouseGetPos(&mouseX, &mouseY)
			WinGetClientPos(, , &width, &height)

			if GetKeyState("Ctrl", "P") {
				Click("Right")
			}
			;  else {
			; 	actualX := mouseX >= width ? (width - 1)  : mouseX <= 0 ? 0 : mouseX
			; 	actualY := mouseY >= height ? (height - 1) : mouseY <= 0 ? 0 : mouseY

			; 	if abs(actualX - mouseX) < 100 and abs(actualY - mouseY) < 100 {

			; 		BlockInput("MouseMove")
			; 		Click(actualX, actualY)
			; 		BlockInput("MouseMoveOff")
			; 	} else {
			; 		Click("Right")
			; 	}
			; }
		}

		BlockInput("MouseMove")
		Click()
		BlockInput("MouseMoveOff")
		never("genshin", "MAP")
		

		; teleport
		if WaitUntilColor(0x4a5366, -110, 0.93, , 150, 50, hwnd) {
			BlockInput("MouseMove")
			ConfirmPrimaryButton()
			RestoreMouse(pos)
			BlockInput("MouseMoveOff")
		} else {
			sleep(300)
			; select waypoint
			if IsPixelColor(0.69, 0.69, 0xFFFFFF, 50, , hwnd) {
				BlockInput("MouseMove")
				Click2(0.69, 0.69)
				Sleep(30)
				; teleport
				if WaitUntilColor(0x4a5366, -110, 0.93, , 150, 50, hwnd)
					ConfirmPrimaryButton()
				RestoreMouse(pos)
				BlockInput("MouseMoveOff")
			}
		}
	}
#HotIf

#HotIf WinActive(subjects.genshin) and states.genshin & states.LEGEND and not states.genshin & states.TYPING
	*r:: {
		ControlClick2(31, 58, subjects.simulator)
	}
	*^z:: {
		ControlClick2(64, 133, subjects.simulator)
	}

	+z::z

	*z:: {
		ControlClick2(64, 133, subjects.simulator)
		ControlClick2(8, 299, subjects.simulator)
	}
	~*x:: {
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

	; 计时器累加
	*6:: {

		if not IsMouseAtCenter(, "Window")
			MouseMove2(0.5, 0.5)

		static variables := DynamicConfigSection("variables")
		TrayTip(++variables.counter)

		ControlClick2(31, 58, subjects.simulator)
		; SendMessage("谢主隆恩", "感谢~愿你此行终抵群星", "感激不尽，在下就此别过", "施主有缘再会")
		QuitMultiplay()

		never("genshin", "TYPING", "MAP")

		Sleep(3000)

		if OpenCoopList(15000) {
			
			if (strlen(A_Clipboard) = 9) {
				MouseMove2(0.5, 0.5)
				loop 3 {
					SendInput("{Blind}{wheeldown}")
					Sleep(5)
				}
				CoopListSearch()
				Sleep(5000)
				if states.genshin & states.LEGEND and WinExist(subjects.simulator)
					ControlClick2(361, 275, subjects.simulator)
			}
		}
	}
	; *F1:: {
	; 	if not WinExist(subjects.simulator)
	; 		return

	; 	try {
	; 		hwnd := WinExist("A")
	; 	} catch as e {
	; 		return
	; 	}

	; 	pos := RememberMouse()
	; 	ControlClick2(414, 195, subjects.simulator)
	; 	BlockInput("On")
	; 	WinActivate(subjects.simulator)
	; 	WinWaitActive(subjects.simulator)
	; 	Sleep(200)
	; 	MouseClickDrag(, 310, 388, 310, -388)
	; 	WinActivate(hwnd)
	; 	WinWaitActive(hwnd)
	; 	RestoreMouse(pos)
	; 	BlockInput("Off")

	; 	Sleep(1500)
	; 	; KeyWait("F1")
	; 	ControlClick2(306, 331, subjects.simulator)
	; 	Sleep(200)
	; 	ControlClick2(296, 268, subjects.simulator)
	; }

	; ,:: {
	; 	ControlClick2(953, 336, subjects.simulator)

	; 	Sleep(300)

	; 	loop 70 {
	; 		ControlClick2(514, 585, subjects.simulator, "WD")
	; 		Sleep(100)
	; 	}

	; 	Sleep(500)
	; 	ControlClick2(514, 585, subjects.simulator)
	; 	Sleep(200)
	; 	ControlClick2(504, 486, subjects.simulator)
	; }
#HotIf

; ===================================
; Genshin Impact - Artifact Mode
; ===================================
#HotIf WinActive(subjects.genshin) and states.genshin & states.ALTMODE
	; trash & lock
	~x:: {
		Click2(0.9262, 0.1731, , true)
	}

	~t:: {
		Click2(0.9078, 0.7093, , true)
	}

	~r:: {
		RememberMouse()
		Click2(0.8500, 0.7074)
		Sleep(100)
		Click2(0.6023, 0.3611)
		Sleep(100)
		Click2(0.4973, 0.1481)
		RestoreMouse()
	}

	space:: {
		BlockInput("MouseMove")
		RememberMouse()
		Sleep(20)
		Click2(0.9078, 0.7093)
		Sleep(20)
		Click2(0.9529, 0.9174)
		Sleep(20)
		Click2(0.0770, 0.1389)
		Sleep(20)
		Click2(0.0750, 0.2074)
		Sleep(20)
		RestoreMouse()
		BlockInput("MouseMoveOff")
	}

	^x:: {	
		Click2(0.0711, 0.1444, , true)
		Sleep(40)
		Click2(0.9102, 0.4102, , true)
		SendInput("{Esc}")
	}

	Tab::Esc
	RButton::Esc

	~e::
	~q:: {
		static num := 1
		switch A_ThisHotkey {
			case "~q":
				if --num < 1
					num := 5
			case "~e":
				if ++num > 5
					num := 1
		}
		RememberMouse()
		MoveToGrid(0.0379, 0.0204, 0.2570, 0.0713, 1, 5, num)
		Click()
		RestoreMouse()
	}
#HotIf

; ===================================
; Genshin Impact - Regular (no typing)
; ===================================
#HotIf WinActive(subjects.genshin) and not (states.genshin & states.TYPING)

	;/-------------------------------
	; 状态检测
	~*Enter:: {

		; 多人游戏界面
		if (IsOnCoopList()) {

			; 查找清除按钮
			if (found := IsPixelColor(0.7960, 0.1092, 0xff5c5c, 40)) {

				; 存在信息则搜索
				Click2(0.87, 0.1)

				Sleep(100)
				; 立即加入
				Click2(0.87, 0.22)

				; 回到输入框内
				Click2(calcX(0.79609375) - 100, 0.1092592592592593)

			; 找不到清除按钮就点击粘贴按钮
			} else {
				Click2(0.79609375, 0.1092592592592593)
				Click2(calcX(0.79609375) - 100, 0.1092592592592593)
			}
		} else {
			let("genshin", "TYPING")
			TrayTip("entered TYPING")
		}
	}


	~Tab::
	~*M:: {
		MouseMove2(0.5, 0.5)
		let("genshin", "MAP")
	}
	
	~*S up::	
	~*A up::
	~*D up:: {
		states.genshin &= ~(states.MAP|states.WAITING)
	}
	;\-------------------------------


	; [Alt+T] 切换输入模式
	!t:: {
		TrayTip("entered TYPING")
		let("genshin", "TYPING")
	}

	; [Alt+空格] 切换`空格连发`
	~!Space:: {
		if toggle("genshin", "REPEAT_SPACE")
			TrayTip("Jump Repeating: On")
		else
			TrayTip("Jump Repeating: Off")
	}

	;锁定大写状态 （bug对策）
	~*CapsLock up:: {
		SetCapsLockState("Off")
	}

	; [Ctrl+Esc] 快速退出到主菜单
	^ESC:: {
		SendInput("{esc}")
		Sleep(700)
		Click2(0.045, 0.95)
		Sleep(200)
		Click2(0.52, 0.5)
	}

	; [Alt+F] 切换`快速拾取`
	!F:: {
		if (toggle("genshin", "REPEAT_F"))
			TrayTip("Rapid Picking on")
		else
			TrayTip("no longer in Rapid Picking")
	}

	~LButton & RButton:: {
		SendInput("{ESC}")
		never("genshin", "MAP", "TYPING", "WAITING")
	}

	; [Alt+A] 圣遗物强化模式
	!A:: {

		if (toggle("genshin", "ALTMODE"))
			TrayTip("ALTMODE on")
		else
			TrayTip("no longer in ALTMODE")
	}

	; [Alt+L] 打传奇模式
	!L:: {

		if (toggle("genshin", "LEGEND")) {
			SetTimer(SimulatorDaemon, -1000)
			TrayTip("LEGEND on, starting Simulator Daemon")
		} else {
			SetTimer(SimulatorDaemon, 0)
			TrayTip("no longer in LEGEND, Simulator Daemon stopped")
		}
	}

	; [Ctrl+数字键] 切换角色并开大招（更好的Alt+数字键）
	~^1::
	~^2::
	~^3::
	~^4:: {

		while GetKeyState("1", "P") {
			SendInput("1q")
			Sleep(10)
		}
		while GetKeyState("2", "P") {
			SendInput("2q")
			Sleep(10)
		}
		while GetKeyState("3", "P") {
			SendInput("3q")
			Sleep(10)
		}
		while GetKeyState("4", "P") {
			SendInput("4q")
			Sleep(10)
		}
	}

	; [Back+Q] QM快捷键
	~^Q:: {
		Sleep(50)
		SendInput("m")
		let("genshin", "MAP")
	}

	*^F2:: {
		never("genshin", "TYPING", "MAP")
		if OpenCoopList()
			QuitMultiplay("confirm")
	}

	~F2:: {
		if strlen(A_Clipboard) == 9 and OpenCoopList(2000) {
			loop 3 {
				Click("WD")
				Sleep(5)
			}
		}
	}

	TimerSwitchCharacter() {

		timed := 0
		SetTimer(TimerSwitchCharacter, 0)

		while not IsPixelColor(0.95, 0.045, 0xece5d8, 50) and timed <= 3000 {
			Sleep(50)
			timed += 50
		}

		if (timed > 3000) {
			echo("快速切换超时")
			return
		} else {
			echo("进入快速切换角色")
		}

		Click2(0.7, 0.5)
		Click2(0.57, 0.5)
		Click2(0.43, 0.5)

		let("genshin", "WAITING")
		MouseMove2(0.2, 0.5)
	}

	`::L

	`::
	~L:: {
		if A_ThisHotkey == "~L" and not IsMouseAtCenter(, "Window") {
			Click2(0.1395, 0.0407)
			return
		}
		SendInput("L")
		SetTimer(TimerSwitchCharacter, 0)
		SetTimer(TimerSwitchCharacter, 2350)
		; SetTimer(TimerSwitchCharacter, 500)
	}

	$*F:: {

		if are("genshin", "WAITING") {
			if found := IsPixelColor(0.0453, 0.6815, 0xffcb32, [0.9539, 0.9713])
				Click2(found)
			else
				Click2(0.0582, 0.9417)
		} else if are("genshin", "REPEAT_F") {

			while GetKeyState("F", "P") {
				SendInput("f")
				Click("WD")
				Sleep(50)
			}
		}
	}

	G:: {
		KeyWait("G")

		if states.genshin & states.LEGEND
			return

		static skip := false
		if skip {
			skip := false
			return
		}

		MouseMove2(0.6738, 0.7287)
		while not GetKeyState("G", "P") and not IsMouseAtCenter(, "Window") and WinActive(subjects.genshin){
				SendInput("f")
			; Click2(0.6738, 0.7287)
			KeyWait("G", "T0.05 D")
		}
		if GetKeyState("G", "P")
			skip := true
	}

	; 开始宏运行
	*0:: {

		states.genshin ^= states.MACROING
		static ctrl := false

		ctrl := GetKeyState("Ctrl", "P")

		if (states.genshin & states.MACROING) {

			coordModeMouse := A_CoordModeMouse
			coordModeToolTip:= A_CoordModeToolTip
			CoordMode("Mouse", "Screen")
			CoordMode("ToolTip", "Screen")

			MouseGetPos(&mouseX, &mouseY)

			active := "ahk_id " WinGetId("A")
			title := WinGetTitle(active)
			CoordMode("Mouse", coordModeMouse)
			CoordMode("ToolTip", coordModeToolTip)

			timer() {
				if (!(states.genshin & states.MACROING)) {
					echo(title " clicking stopped", , , active)
					WinActivate(active)
					SetTimer(, 0)
					return
				}
				coordModeMouse := A_CoordModeMouse
				coordModeToolTip:= A_CoordModeToolTip
				CoordMode("Mouse", "Screen")
				CoordMode("ToolTip", "Screen")
				ToolTip("clicking " title, mouseX, mouseY)

				if ctrl and not GetKeyState("LButton", "P") and not GetKeyState("RButton", "P") {

					pos := RememberMouse()
					MouseMove(mouseX, mouseY)
					ControlClick2(mouseX, mouseY, active)
					Sleep(1)
					RestoreMouse(pos)
				} else {
					ControlClick2(mouseX, mouseY, active)
					Sleep(1)
				}

				CoordMode("Mouse", coordModeMouse)
				CoordMode("ToolTip", coordModeToolTip)
			}
			SetTimer(timer, 300)
			if (ctrl)
				SendEvent("!{Tab}")

		}
	}

	; ~e::
	; ~q:: {
	; 	if not IsMapOpened()
	; 		return
	; 	static num := 1
	; 	switch A_ThisHotkey {
	; 		case "~q":
	; 			if --num < 1
	; 				num := 9
	; 		case "~e":
	; 			if ++num > 9
	; 				num := 1
	; 	}
	; 	RememberMouse()
	; 	MoveToGrid(0.3289, 0.0167, 0.6617, 0.0704, 1, 9, num)
	; 	Click()
	; 	RestoreMouse()
	; }

	^B:: {
		BlockInput("MouseMove")
		pos := RememberMouse()
		while GetKeyState("B", "P") {

			ConfirmPrimaryButton()
			Sleep(200)

			if AspectRatio.is("ultrawide")
				Click2(0.5859, 0.5583)
			else
				CLick2(0.6168, 0.5535)

			ConfirmPrimaryButton()
			Sleep(200)
			Click2(0.5, 0.7500)
			Sleep(200)
		}
		RestoreMouse(pos)
		BlockInput("MouseMoveOff")
	}

#HotIf


; ===================================
; Genshin Impact - Typing
; ===================================
#HotIf WinActive(subjects.genshin) and states.genshin & states.TYPING
	~*!t:: {
		TrayTip("no longer TYPING")
		never("genshin", "TYPING")
	}
	~*LButton up:: {

		Sleep(300)

		if (IsMouseAtCenter(, "Window")) {
			TrayTip("no longer TYPING")
			never("genshin", "TYPING")
		}
	}
#HotIf


; ===================================
; Genshin Impact - Global
; ===================================
#HotIf WinActive(subjects.genshin)
	~*Esc:: {
		never("genshin", "MAP", "TYPING", "WAITING")
	}
#HotIf

; ===================================
; Genshin Impact - Macroing
; ===================================

#HotIf states.genshin & states.MACROING
	; stop macroing
	~*0:: {
		states.genshin ^= states.MACROING
	}
#HotIf




~!P:: {
	Suspend
}

UIDLastSent := 0
OnClipboardChange WhenClipChanged

WhenClipChanged(DataType) {
	global UIDLastSent

	if (DataType == 1 and WinActive(subjects.simulator) or WinActive(subjects.genshin)) {

		if (UIDLastSent != A_Clipboard)
			UIDLastSent := A_Clipboard
		else
			return

		if (strlen(A_Clipboard) == 9 and DynamicConfig().automatic.UIDOverride) {

			A_Clipboard := "UID: " A_Clipboard
		}
		; isTextChannel := ImageSearch2("button_textchannel_send.png", -115, -60, -1, -1, subjects.qqchannel)
		QQChannelSendClipboard()
	}
}

QQChannelSendClipboard() {

	; if (channel == "text") {
	; 	loop {
	; 		GroupActivate("QQchannel")
	; 		WinWait(subjects.qqchannel, , 500)
	; 		if (WinActive(subjects.qqchannel))
	; 			break
	; 	}
	; 	ControlClick2(-120, -80, subjects.qqchannel, "Right")
	; 	Sleep(1)
	; 	ControlClick2(-74, -58, subjects.qqchannel)
	; 	Sleep(1)
	; 	WinActivate(subjects.simulator)
	; } else {
	; 	ControlClick2(-180, -47, subjects.qqchannel, "Right")
	; 	ControlClick2(-140, -58, subjects.qqchannel)
	; }

	ControlClick2(-180, -47, subjects.qqchannel, "Right")
	ControlClick2(-140, -58, subjects.qqchannel)

	Sleep(200)

	if (send)
		ControlClick2(-70, -48, subjects.qqchannel)
}


/*TimerReadChannelMessage() {
	static lastRead := ""

	ControlClick2(-273, -91, subjects.qqchannel, "Right")
	ControlClick2(-265, -91, subjects.qqchannel)

	if are("genshin", "LEGEND") and ClipWait(2) and lastRead != A_Clipboard and RegExMatch(A_Clipboard, "^(\S+)\s*(.+)*$", &match){
		command := match[1]
		args := StrSplit(match[2], " ")

		switch command, false {
			case "加":
			A_Clipboard := args[1] + args[2]
			QQChannelSendClipboard()
			case "检查":
			A_Clipboard := "当前UID: " UIDLastSent " ,第" DynamicConfig().variables.counter "车"
			QQChannelSendClipboard()
		}
	}

	lastRead := A_Clipboard

	SetTimer(TimerReadChannelMessage, -2000)
}

SetTimer(TimerReadChannelMessage, -2000)

*/

; #HotIf WinActive(subjects.simulator)
; 	^v::
; 	v:: {
; 		clipOld := A_Clipboard
; 		account := StrSplit(A_Clipboard, A_Tab)

; 		if not account.Length == 2
; 		return

; 		tel := account[1]
; 		pw := account[2]

; 		if A_ThisHotkey = "^v" {
; 			; logout
; 			Click2(542, 384)
; 			Sleep(300)

; 			; confirm
; 			Click2(313, 242)
; 			Sleep(500)
; 		}
; 		; login another
; 		Click2(288, 315)
; 		Sleep(150)

; 		; pw login
; 		Click2(236, 359)
; 		Sleep(150)

; 		; tel
; 		Click2(291, 169)
; 		Sleep(100)
; 		A_Clipboard := tel
; 		SendInput("^v")
; 		ClipWait
; 		Sleep(100)

; 		; pw
; 		Click2(291, 220)
; 		Sleep(100)
; 		A_Clipboard := pw
; 		ClipWait
; 		SendInput("^v")
; 		Sleep(100)

; 		; agreed
; 		Click2(159, 260)
; 		Sleep(100)

; 		; enter
; 		Click2(291, 301)
; 		Sleep(100)
; 		A_Clipboard := clipOld
; 	}

; 	*space:: {
; 		BlockInput("MouseMove")
; 		Click2(414, 195)
; 		Sleep(200)
; 		MouseClickDrag(, 310, 388, 310, -388)
; 		KeyWait("Space")
; 		Click2(306, 331)
; 		Sleep(200)
; 		Click2(296, 268)
; 		BlockInput("MouseMoveOff")
; 		if are("genshin", "LEGEND") and WinExist(subjects.genshin)
; 			WinActivate(subjects.genshin)
; 		Sleep(1000)
;  	}

; #HotIf

SimulatorDaemon() {
	global target_genshin
	TrayTip("Simulator Daemon Running")
	loop {
		if states.genshin & states.LEGEND and WinExist(subjects.simulator) {

			for genshin in WinGetList(subjects.simulator) {

				if ImageSearch2("simulator.accountswitch.570x380.png", 133, 221, 447, 355, genshin) {
					echo("账号切换 - 开始", , , genshin)
					try {
						hwnd := WinExist("A")
					} catch as e {
						hwnd := 0
					}
					; 展开列表
					loop {
						echo("账号切换 - 展开列表", , , genshin)
						ControlClick2(414, 195, genshin)
						Sleep(400)
					} until ImageSearch2("simulator.accountswitch.open.570x380.png", 397, 240, 447, 355, genshin)

					BlockInput("On")
					WinActivate(genshin)
					WinWaitActive(genshin)
					Sleep(50)
					MouseClickDrag(, 310, 388, 310, -388)
					if hwnd {
						WinActivate(hwnd)
						WinWaitActive(hwnd)
					}
					BlockInput("Off")
					; 拖拽列表
					loop {
						echo("账号切换 - 拖拽列表", , , genshin)
						Sleep(200)
					} until ImageSearch2("simulator.accountswitch.end.570x380.png", 221, 353, 374, 396, genshin)
					; 点击最后
					loop {
						echo("账号切换 - 点击最后", , , genshin)
						ControlClick2(306, 331, genshin)
						Sleep(100)
					} until ImageSearch2("simulator.accountswitch.570x380.png", 133, 221, 447, 355, genshin)
					; 确认切换
					ControlClick2(296, 268, genshin)
					; 进门
					loop {
						echo("进门", , , genshin)
						Sleep(100)
					} until ImageSearch2("simulator.accountswitch.gate.570x380.png", 526, 367, 552, 394, genshin)
					ControlClick2(0.5, 0.5, genshin)
				}
			}

			try {
				WinGetId("A")
			} catch as e {
				WinActivate(subjects.genshin)
			}
			;  else if ImageSearch2("simulator.logout.paimon.570x380.png", 179, 283, 210, 306, subjects.simulator, , "*2 ") {
			; 	echo("登出账号 - 菜单", , , subjects.simulator)

			; 	loop {
			; 		echo("登出账号 - 复制/设置", , , subjects.simulator)

			; 		ControlClick2(64, 133, subjects.simulator)
			; 		ControlClick2(8, 299, subjects.simulator)
			; 		Sleep(1000)
			; 	} until ImageSearch2("simulator.logout.settings.570x380.png", 0, 0, 500, 600, subjects.simulator)
			; 	loop {
			; 		echo("登出账号 - 账户", , , subjects.simulator)
			; 		ControlClick2(78, 250, subjects.simulator)
			; 		Sleep(1000)
			; 	} ImageSearch2("simulator.logout.settings.570x380.png", 0, 0, 570, 380, subjects.simulator)
			; } else {
			; 	echo("not found", , , subjects.simulator)
			; }
			Sleep(1000)
		} else 
			Sleep(10000)
	}
}

; SimulatorDaemon() {
; 	TrayTip("Simulator Daemon Running")
; 	loop {
; 		if states.genshin & states.LEGEND and WinExist(subjects.simulator) {
; 			if ImageSearch2("simulator.accountswitch.570x380.png", 133, 221, 447, 355, subjects.simulator) {
; 				echo("start switching", , , subjects.simulator)
; 				try {
; 					hwnd := WinExist("A")
; 				} catch as e {
; 					hwnd := 0
; 				}
; 				; 展开列表
; 				echo("expand list", , , subjects.simulator)
; 				loop {
; 					ControlClick2(414, 195, subjects.simulator)
; 					Sleep(500)
; 				} until ImageSearch2("simulator.accountswitch.open.570x380.png", 397, 240, 447, 355, subjects.simulator)

; 				; 拖动到底部
; 				echo("dragging list", , , subjects.simulator)
; 				loop {
; 					ControlClick2(310, 259, subjects.simulator, "WD")
; 					Sleep(50)
; 				} until ImageSearch2("simulator.accountswitch.end.570x380.png", 221, 353, 374, 396, subjects.simulator)

; 				; 点击最后一个
; 				echo("click last", , , subjects.simulator)
; 				loop {
; 					ControlClick2(306, 331, subjects.simulator)
; 					Sleep(100)
; 				} until ImageSearch2("simulator.accountswitch.570x380.png", 133, 221, 447, 355, subjects.simulator)
; 				; 确认切换
; 				ControlClick2(296, 268, subjects.simulator)
; 				; 进门
; 				loop {
; 					Sleep(100)
; 				} until ImageSearch2("simulator.accountswitch.gate.570x380.png", 526, 367, 552, 394, subjects.simulator)
; 				ControlClick2(0.5, 0.5, subjects.simulator)

; 			}
; 			Sleep(1000)
; 		} else 
; 			Sleep(10000)
; 	}
; }

if states.genshin & states.LEGEND and WinExist(subjects.simulator) {
	SetTimer(SimulatorDaemon, -1000)
}
