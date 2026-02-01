#Requires AutoHotkey v2+

WinWatchActivation(winTitle := "A", OnActive?, OnDeactive?) {

	static	running := false,
			watchings := []

	GroupAdd("watching_activation", winTitle)
	watchings.push([winTitle, OnActive?, OnDeactive?])

	static TimerActivationWatcher() {

		actived := 0

		loop {

			try {
				actived := WinGetID("A")
			} catch TargetError as e {
				actived := 0
			}

			if WinActive("ahk_group watching_activation") {

				for entry in watchings {
					title := entry[1]
					whenActive := entry.has(2) ? entry[2] : false

					if (hwnd := WinActive(title) and whenActive)
						whenActive()
				}

				WinWaitNotActive(actived)

				for entry in watchings {
					title := entry[1]
					whenDeactive := entry.has(3) ? entry[3] : false

					if WinExist(title " ahk_id " actived) and whenDeactive
						whenDeactive()
				}

			} else {
				WinWaitActive("ahk_group watching_activation")
			}
		}
	}

	if not running {
		SetTimer(TimerActivationWatcher, -1)
		running := true
	}
}

; WinWatchExistence(winTitle := "A", OnOpen?, OnClose?) {
; 	static	running := false,
; 			watchings := []

; 	GroupAdd("watching_existence", winTitle)
; 	watchings.push([winTitle, OnOpen?, OnClose?])

; 	static TimerExistenceWatcher() {

; 	}
; 	if not running {
; 		SetTimer(TimerExistenceWatcher, -1)
; 		running := true
; 	}
; }