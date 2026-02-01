#Requires AutoHotkey v2+

#include permission-privileges.ahk
PrivilegeWhatever()
#include utils-noro.ahk
#include states-manager.ahk

states.assign("TYPING", "ALTMODE")
subjects.assign("hsr", "ahk_exe StarRail.exe")


; ===================================
; HonKai: Star Rail - Regular (no typing)
; ===================================
#HotIf WinActive(subjects.hsr) and not states.hsr & states.TYPING
	!A:: {
		toggle("hsr", "ALTMODE")

		if (states.hsr & states.ALTMODE)
			echo("ALTMODE on")
		else
			echo("no longer in ALTMODE")
	}

	*!t:: {
		echo("entered TYPING now")
		let("hsr", "TYPING")
	}

	~LButton & RButton::Esc
	; RButton::Esc
	
	~$*F:: {
		if not IsMouseAtCenter() or GetKeyState("Ctrl", "P") {
			BlockInput("On")
			RememberMouse()
			Click2(-110, 0.89)
			RestoreMouse()
			BlockInput("Off")
		} else {
			while (GetKeyState("F", "P")) {
			
				SendInput("{blind}f")
				Sleep(10)
			}
		}
	}

	G:: {
		if not IsMouseAtCenter() {
			Click2(0.4058, 0.8722)
			Sleep(3000)
		}
		for action in [
			"500 key e",
			"500 click 0.5709 0.7590",
			"500 click 0.4189 0.7597",
			"500 key 1",
			"1000 key e",
			"500 key 2",
			"1000 key e",
			"600 key f",
			"600 key f",
			"600 key f",
			"600 key f",
			"1000 click 0.8305 0.9097",
			"1000 click 0.7901 0.6840",
			"1000 click 0.9078 0.9201",
			"1000 click 0.9078 0.9201",
		] {
			if not WinActive(subjects.hsr) {

				if msgbox("重试：等待激活窗口`n取消：终止命令", "命令序列挂起...", "RetryCancel Icon!") == "Retry"
					WinWaitActive(subjects.hsr)
				else
					return
			}
			ExecuteCommand(action)

		}
	}

	F12::#PrintScreen
#HotIf

; ===================================
; HonKai: Star Rail - Typing Mode
; ===================================
#HotIf WinActive(subjects.hsr) and states.hsr & states.TYPING
	*!t:: {
		echo("no longer TYPING")
		never("hsr", "TYPING")
	}
#HotIf

; ===================================
; HonKai: Star Rail - Relic Mode
; ===================================
#HotIf WinActive(subjects.hsr) and states.hsr & states.ALTMODE
	; lock
	~z:: {
		RememberMouse()
		Click2(0.9788, 0.1840)
		RestoreMouse()
	}
	; trash
	~x:: {
		RememberMouse()
		Click2(0.977906976744186, 0.2368055555555556)
		RestoreMouse()
	}

	; quick place
	~t:: {
		RememberMouse()
		Click2(0.9459, 0.6160)
		RestoreMouse()
	}

	; phase place
	~r:: {
		RememberMouse()
		Sleep(100)

		Click2(0.8721, 0.6125)
		Sleep(100)

		Click2(0.3198, 0.5340)
		Sleep(100)

		Click2(0.5855, 0.7021)
		Sleep(100)

		RestoreMouse()
	}

	; quick leveling
	space:: {
		RememberMouse()
		Click2(0.9459, 0.6160)
		Sleep(20)
		Click2(0.9529, 0.9174)
		RestoreMouse()
	}

	; discard and back
	^x:: {
		RememberMouse()

		if AspectRatio.is("ultrawide") 
			Click2(0.1750, 0.4431)
		else
			Click2(0.1523, 0.4472)

		RestoreMouse()
		Sleep(100)
		SendInput("{Esc}")
		Sleep(400)
		SendInput("{Esc}")
	}

	; lock and back
	^z:: {
		RememberMouse()

		if AspectRatio.is("ultrawide") 
			Click2(0.1750, 0.3854)
		else
			Click2(0.1496, 0.3854)

		RestoreMouse()
		Sleep(100)
		SendInput("{Esc}")
		Sleep(400)
		SendInput("{Esc}")
	}

#HotIf
