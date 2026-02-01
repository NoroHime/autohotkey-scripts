#Requires AutoHotkey v2+

#include permission-privileges.ahk
#include utils-noro.ahk
#include states-manager.ahk

states.assign("TYPING", "ALTMODE")
subjects.assign("zzz", "ahk_exe ZenlessZoneZero.exe")
; ===================================
; Zenless Zone Zero - Regular (no typing)
; ===================================
#HotIf WinActive(subjects.zzz) and not (states.zzz & states.TYPING)

	^a:: {
		states.zzz ^= states.ALTMODE
		if (states.zzz & states.ALTMODE)
			TrayTip("ALTERNATIVE mode on")
		else
			TrayTip("no longer in ALTERNATIVE mode")
	}

	~*^i:: {
		TrayTip("entered TYPING mode now")
		states.zzz |= states.TYPING
	}

	~*F:: {
		if not IsMouseAtCenter() and AspectRatio.is("21:9") {
			; big confirms
			if (found := IsPixelColor(0.452, 0.57, 0x00CC0D, [0.5224, 0.6882]))
				Click2(found, , 1)
			; coffee
			else if (found := IsPixelColor(0.9000, 0.9194, 0xFFC300))
				Click2(found, , 1)
			; ; conversation
			; else if (found := IsPixelColor(0.8291, 0.6910, 0x111111, 5))
			; 	Click2(found, , 1)
			else
				Click2(0.89, 0.95, 1)
		}
	}

	*^D::
	~*Home:: {
		if not IsMouseAtCenter() and AspectRatio.is("21:9")
			if IsPixelColor(0.08, 0.05, 0x090909, 5)
				Click2(0.08, 0.05)
			else {
				SendInput("{esc down}")
				Sleep(1)
				SendInput("{esc up}")
			}
	}

	^w::ESC

#HotIf

; ===================================
; Zenless Zone Zero - Vanilla (no any mode)
; ===================================
#HotIf WinActive(subjects.zzz) and not (states.zzz & (states.TYPING|states.ALTMODE))
	$*RButton:: {
		if not IsMouseAtCenter() and IsMouseOver(subjects.zzz) {
			if IsPixelColor(0.9477, 0.0481, 0xC52B0C, 1) {
				TrayTip("clicking right close")
				Click2(0.9477, 0.0481)
			}
			else {
				SendInput("{Esc down}")
				Sleep(20)
				SendInput("{Esc up}")
			}
		} else {
			SendInput("{RButton down}")
			Sleep(1)
			SendInput("{RButton up}")
		}
	}
	~LButton & RButton::Esc

#HotIf

; ===================================
; Zenless Zone Zero - Typing Mode
; ===================================
#HotIf WinActive(subjects.zzz) and states.zzz & states.TYPING
	~*^i:: {
		TrayTip("no longer TYPING mode")
		let("zzz", "TYPING")
	}
#HotIf

; ===================================
; Zenless Zone Zero - Arcade Gaming
; ===================================
#HotIf WinActive(subjects.zzz) and states.zzz & states.ALTMODE
	LButton::J
	RButton::K
	Left::A
	Right::D
	Up::W
	Down::S
	MButton::LButton
#HotIf
