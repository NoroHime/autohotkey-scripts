#Requires AutoHotkey v2+
ProcessSetPriority "AboveNormal"
#MaxThreadsPerHotkey 2
#MaxThreads 255
A_MaxHotkeysPerInterval := 2000
#MaxThreadsBuffer true
#SingleInstance force
; KeyHistory 0
Thread "Interrupt", 0  ; 使所有线程始终处于可中断状态.
InstallKeybdHook(true, true)
#include kde-style-drag.ahk
#include hsr-scripts.ahk
#include genshin-scripts-v2.ahk
; #include keypad-mappings.ahk
#include commands-manager.ahk
#include activation-watcher.ahk
#include zzz-scripts.ahk
#include permission-privileges.ahk
PrivilegeWhatever()


#c:: {
	if (result := ExecuteCommand())
		msgbox(result, "来自命令的结果")
}

ReportSubjectStates() {
	try {
		hwnd := WinGetID("A")
	} catch as e {
		hwnd := 0
	}
	text := "" WinGetTitle(hwnd) "状态"

	for subject, desc in subjects.OwnProps()
		if not desc is Func and WinActive(desc " ahk_id " hwnd)
			whichSubject := subject

	for name_state in StatesArrayByBin(states.%whichSubject%) {
		text .= "`n· " name_state
	}

	if not states.%whichSubject%
		text .= "`n<无>"
	echo(text)
}

SetTitleMatchMode "RegEx"
#HotIf WinExist("ahk_exe BOX—API\d+\.sp\.exe")
	End::{
	}

	^End::End

#HotIf


WinWatchActivation(subjects.genshin, ReportSubjectStates, ToolTip)
WinWatchActivation(subjects.hsr, ReportSubjectStates, ToolTip)

GroupAdd("F1HelpWebTrigger", "ahk_class CabinetWClass")
GroupAdd("F1HelpWebTrigger", "ahk_class Notepad")
GroupAdd("F1HelpWebTrigger", "ahk_exe msedge.exe")

#HotIf WinActive("ahk_group F1HelpWebTrigger")
	$F1:: {
		ToolTip("F1 key catched")
		SetTimer(ToolTip, 1000)
	}
#HotIf


subjects.assign("snowbreak", "尘白禁区 ahk_class UnrealWindow")

#HotIf WinActive("ahk_class TXGuiFoundation")
	~LButton & RButton::Esc
#HotIf

#HotIf WinActive(subjects.snowbreak)
	~$*F:: {
		if are("snowbreak", "MAP") || GetKeyState("Ctrl", "P")
			Click2(0.7, 0.7)
		else
			while GetKeyState("F", "P") {
				send("f")
				Sleep(20)
			}
	}

	~*Esc:: {
		let("snowbreak", "MAP")
	}

	~*W::
	~*S::
	~*A::
	~*D:: {
		never("snowbreak", "MAP")
	}

	; *G:: {
	; 	actions := [
	; 		"2000 click 0.9026 0.4313",
	; 		"2000 click 0.4363 0.7931",

	; 		"1000 click 0.0823 0.8340",
	; 		"500 click 0.5762 0.6528",
	; 		"500 click 0.4968 0.7715",

	; 		"500 click 0.4971 0.9250",

	; 		"1000 click 0.2244 0.8278",
	; 		"500 click 0.5762 0.6528",
	; 		"500 click 0.4968 0.7715",
	; 	]
	; 	for action in actions {
	; 		ExecuteCommand(action)
	; 	}
	; }
#HotIf

; F1: notepad
Launch_App1::Run("notepad")
; F2: steam
Browser_Home::Run("steam://nav/games")

GroupAdd("videoplayers", "ahk_exe mpv.exe")
GroupAdd("videoplayers", "ahk_exe PotPlayerMini64.exe")
#HotIf WinActive("ahk_group videoplayers")
	~LButton & RButton:: {
		SendInput("!{tab}")
	}
#HotIf

; commands: wsad
HD2Command(commands) {
	DllCall("keybd_event", "int", 162, "int", 29, "int", 0, "int", 0)	;CTRL DOWN
	Sleep(50)

	loop parse, commands {
		switch A_LoopField, false {
			case "W":
				DllCall("keybd_event", "Int", 0x26, "Int", 0x148, "Int", 0, "Int", 0)
				Sleep(50)
				DllCall("keybd_event", "Int", 0x26, "Int", 0x148, "Int", 2, "Int", 0)
				Sleep(50)
			case "S":
				DllCall("keybd_event", "Int", 0x28, "Int", 0x150, "Int", 0, "Int", 0)
				Sleep(50)
				DllCall("keybd_event", "Int", 0x28, "Int", 0x150, "Int", 2, "Int", 0)
				Sleep(50)
			case "A":
				DllCall("keybd_event", "Int", 0x25, "Int", 0x14b, "Int", 0, "Int", 0)
				Sleep(50)
				DllCall("keybd_event", "Int", 0x25, "Int", 0x14b, "Int", 2, "Int", 0)
				Sleep(50)
			case "D":
				DllCall("keybd_event", "Int", 0x27, "Int", 0x14d, "Int", 0, "Int", 0)
				Sleep(50)
				DllCall("keybd_event", "Int", 0x27, "Int", 0x14d, "Int", 2, "Int", 0)
				Sleep(50)
		}
	}

	DllCall("keybd_event", "int", 162, "int", 29, "int", 2, "int", 0)	;CTRL UP
	Sleep(50)
}



#HotIf WinActive("ahk_exe Palworld-Win64-Shipping.exe")
	l::{
		Send("{f down}")
	}
	~LButton & RButton::ESC

#HotIf

#HotIf WinActive("ahk_exe helldivers2.exe")

	RCtrl::LButton

	~*NumpadAdd:: {
		; 增援
		HD2Command("wsdaw")
	}
	~*NumpadSub:: {
		; 重新补给
		HD2Command("SSWD")
	}

	~*NumpadDiv:: {
		; 地狱火
		HD2Command("SWASWDSW")
	}
	~*NumpadMult:: {
		; 500KG
		HD2Command("WDSSS")
	}




	~*Numpad1:: {
		; 轨道激光
		HD2Command("DSWDS")
	}
	~*Numpad2:: {
		; 轨道炮
		HD2Command("DWSSD")
	}
	~*Numpad3:: {
		; 毒气
		HD2Command("SAAD")
	}




	~*Numpad4:: {
		; 类星体加农炮
		HD2Command("SSWAD")
	}
	~*Numpad5:: {
		; 补给背包
		HD2Command("SASWWS")
	}
	~*Numpad6:: {
		; tjb
		HD2Command("SAWSD")
	}


	~*Numpad7:: {
		; 迫击炮
		HD2Command("SWDDS")
	}
	~*Numpad8:: {
		; 火箭炮
		HD2Command("SWDDA")
	}
	~$*Numpad9:: {
		; 自动哨戒炮
		HD2Command("SWDWAW")
	}




	$F1:: {
		; 120mm火力网
		HD2Command("DDSADS")
	}

	$F2:: {
		; 380mm火力网
		HD2Command("DSWWASS")
	}

	$F3:: {
		; 汽油弹火力网
		HD2Command("DDSADW")
	}

	$F4:: {
		; 游走
		HD2Command("DSDSDS")
	}




	$F5:: {
		; smoke
		HD2Command("wdws")
	}


	$F6:: {
		; 飞鹰空袭
		HD2Command("WDSD")
	}

	$F7:: {
		; 飞鹰汽油弹
		HD2Command("WDSW")
	}

	$F8:: {
		; 飞鹰机枪扫射
		HD2Command("WDD")
	}





	$F9:: {
		; 机枪炮塔
		HD2Command("SWDDW")
	}
	+$F9:: {
		; 机枪炮塔
		HD2Command("SWDA")
	}

	$F10:: {
		; tesla
		HD2Command("SWDWAD")
	}

	$F11:: {
		; laser
		HD2Command("SWDSWD")
	}

	; *XButton1:: {
	; 	while GetKeyState("XButton1", "P") {
	; 		Click("Down")
	; 		Sleep(1020)
	; 		if GetKeyState("XButton1", "P")
	; 			break
	; 		Click("Up")
	; 		Sleep(50)	
	; 	}
	; }

	*End::
	+Numpad1:: {

	}

#HotIf