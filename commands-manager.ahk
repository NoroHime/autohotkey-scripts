#Requires AutoHotkey v2+
#include utils-noro.ahk

commands := Map()

CommandAssign(command, todo?) {
	if not IsObject(command)
		pairs := {%command%: todo}
	else
		pairs := command

	for command, todo in pairs.OwnProps() {
		if not todo.MaxParams
			throw Error("todo function at least param needed (hwnd, args*)")
		commands.set(command, todo)
	}
}

commands.assign := (this, args*) => CommandAssign(args*)

ExecuteCommand(fullCommand?, args?, delay?) {

	try {
		hwnd := WinGetId("A")
	} catch as e {
		hwnd := 0
	}

	if not IsSet(fullCommand) {
		title := hwnd ? "输入命令 - " WinGetTitle(hwnd) : "输入命令"
		input := InputBox("如: clientmouse", title, "W400 H100", "clientmouse")
		if input.result == "OK"
			fullCommand := input.value
		else
			return
		WinWaitActive(hwnd)
	}

	try {

		if (RegExMatch(fullCommand, "^(\S+)\s*(.+)*$", &match)) {

			args := IsSet(args) ? args : StrSplit(match[2], " ")

			if IsNumber(match[1]) {

				delay := match[1]
				command := args.removeAt(1)
			} else {
				command := match[1]
			}


			if commands.has(command) and hwnd {

				todo := commands.get(command)
				return FlexibleCall(todo, hwnd, args*)

			} else if IsSet(%command%) and %command% is Func
				return FlexibleCall(%command%, args*)
		}
	} finally {
		if IsSet(delay) and delay
			Sleep(delay)
	}
}

commands.assign("clientmouse", CopyClientMousePos)

commands.assign("aspectratio", hwnd => AspectRatio.alias(AspectRatio.get(hwnd))[3])
commands.assign("resize", (hwnd, w, h) => winMove(, , w, h, hwnd))
commands.assign("click", (hwnd, x, y) => Click2(x, y, hwnd))
commands.assign("key", (hwnd, keys) => Send(keys))

CopyClientMousePos(hwnd) {
	MouseGetPos(&mouseX, &mouseY)
	WinGetClientPos(, , &width, &height, hwnd)
	A_Clipboard := Format("{:.4f}, {:.4f}", mouseX / width, mouseY / height)
	TrayTip("mouse pos of client ratio copied")
}
