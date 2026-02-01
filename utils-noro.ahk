#Requires AutoHotkey v2+

DEBUG_PIXELMATCH :=	(1 << 0)
DEBUG_LOOPER :=		(1 << 1)

debugmessages := DEBUG_LOOPER

;============================================
; 辅助函数
;============================================


echo(text := "", timeout := 2000, positions := "top random center", hwnd := WinExist("A")) {

	if not IsNumber(hwnd) and not (hwnd := WinExist(hwnd))
		return

	try {
		WinGetClientPos(, , &Width, &Height, hwnd)
	} catch as e{
		ToolTip(text)

		if (timeout)
			SetTimer(ToolTip, timeout)

		return
	}

	if (RegExMatch(positions, "\bcenter\b")) {
		posX := Width / 2
		PosY := Height / 2
	} else
		MouseGetPos(&posX, &posY)

	posY -= 10
	posX -= 7 * strlen(text)

	if (RegExMatch(positions, "\brandom\b")) {
		posX += Random(-32, 32)
		posY += Random(-32, 32)
	}

	if (RegExMatch(positions, "\bup\b") or RegExMatch(positions, "\btop\b"))
		posY -= Height / 2 * 0.75

	if (RegExMatch(positions, "\bdown\b") or RegExMatch(positions, "\bbottom\b"))
		posY += Height / 2 * 0.75

	if (RegExMatch(positions, "\bleft\b"))
		posX -= Width / 2 * 0.75

	if (RegExMatch(positions, "\bright\b"))
		posX += Width / 2 * 0.75

	coordModeOld := A_CoordModeToolTip
	CoordMode("ToolTip", "Screen")
	PosClientToScreen(hwnd, &posX, &posY)
	ToolTip(text, posX, posY)
	CoordMode("ToolTip", coordModeOld)

	if (timeout)
		SetTimer(ToolTip, timeout)
}

; moveTo only: move to number of sequance, moveTo and moveTo2: moveTo is row moveTo2 is column
MoveToGrid(startX, startY, endX, endY, row, column, moveTo, moveTo2 := 0) {
	startX := calcX(startX)
	startY := calcY(startY)
	endX := calcX(endX)
	endY := calcY(endY)
	; 计算每个单元格的宽度和高度
	cellWidth := (endX - startX) / column
	cellHeight := (endY - startY) / row

	; 如果未提供第二个参数 moveTo2
	if (moveTo2 == 0) {
		targetRow := (moveTo - 1) // column  ; 行号
		targetCol := mod(moveTo - 1, column) ; 列号
	} else {
		targetRow := moveTo - 1
		targetCol := moveTo2 - 1
	}

	; 计算目标单元格的中心坐标
	targetX := startX + (targetCol + 0.5) * cellWidth
	targetY := startY + (targetRow + 0.5) * cellHeight

	; 移动鼠标到目标坐标
	MouseMove2(targetX, targetY)
}

PixelLoopHelper(color, x, y, fn?, range := 0, timeout := 2000, interval := 20, keys := "", inverse := false, mode?, hwnd := WinExist("A")) {

	if not IsNumber(hwnd) and not (hwnd := WinExist(hwnd))
		return

	if (IsSet(mode))
		Sendmode(mode)

	startTime := A_TickCount

	Loop {
		if (A_TickCount - startTime > timeout) {
			return false
		}

		if (keys) {
			Send(keys)
		} else if (IsSet(fn)) {
			fn()
		}

		Sleep(interval)

		if (inverse ? (not IsPixelColor(x, y, color, range, , hwnd)) : IsPixelColor(x, y, color, range, , hwnd)) {
			return true
		}
	}
}

SendUntilColor(keys, color, x, y, range := 10, timeout := 1000, interval := 10, mode?, hwnd?) {
	return PixelLoopHelper(color, x, y, , range, timeout, interval, keys, false, mode?, hwnd?)
}

WaitUntilColor(color, x, y, range := 10, timeout := 1000, interval := 10, hwnd?) {
	return PixelLoopHelper(color, x, y, , range, timeout, interval, , , , hwnd?)
}

SendUntilNotColor(keys, color, x, y, range := 10, timeout := 1000, interval := 10, mode?, hwnd?) {
	return PixelLoopHelper(color, x, y, , range, timeout, interval, keys, "inverse", mode?, hwnd?)
}

FunctionUntilColor(fn, color, x, y, range := 10, timeout := 1000, interval := 10, hwnd?) {
	return PixelLoopHelper(color, x, y, fn, range, timeout, interval, , , , hwnd?)
}

FunctionUntilNotColor(fn, color, x, y, range := 10, timeout := 1000, interval := 10, hwnd?) {
	return PixelLoopHelper(color, x, y, fn, range, timeout, interval, , "inverse", , hwnd?)
}

;============================================
; 检查某处像素的值
; @range		# or [startX, startY]
; @similar		(0, 255]
;============================================
IsPixelColor(x, y, colorRGB, range := 0, similar := 0, winTitle?) {

	x := calcX(x, winTitle?)
	y := calcY(Y, winTitle?)

	if (not range)

		return PixelGetColor(x, y) == colorRGB ? [x, y] : false

	else {

		if (IsObject(range)) {
			startX := x
			startY := y
			endX := calcX(range[1], winTitle?)
			endY := calcY(range[2], winTitle?)

		} else {
				
			startX := x - range, startY := y - range
			endX := x + range, endY := y + range
		}

		; 使用 PixelSearch 函数查找匹配像素
		if ( PixelSearch(&foundX, &foundY, startX, startY, endX, endY, colorRGB, similar) ) {
			if (debugmessages & DEBUG_PIXELMATCH) {
				ToolTip("#" PixelGetColor(foundX, foundY) "(" foundX ", " foundY ")", foundX, foundY)
				SetTimer(ToolTip, 1000)
			}
			return [foundX, foundY]
		} else {
			if (debugmessages & DEBUG_PIXELMATCH) {
				MouseGetPos(&mouseX, &mouseY)
				
				ToolTip("cursor#" PixelGetColor(mouseX, mouseY))
			}
			return false
		}
	}
}

IsKeyDoubleTapped(key, interval := 200) {
	return key == A_PriorHotkey and A_TimeSincePriorHotkey < interval
}


WIN_MINIMIZED := -1
WIN_MAXIMIZED := 1
WIN_NORMAL := 0

; 定义常量
CURSOR_NORMAL := 32512
CURSOR_IBEAM := 32513
CURSOR_WAIT := 32514
CURSOR_CROSS := 32515
CURSOR_UPARROW := 32516
CURSOR_SIZE := 32640
CURSOR_ICON := 32641
CURSOR_SIZENWSE := 32642
CURSOR_SIZENESW := 32643
CURSOR_SIZEWE := 32644
CURSOR_SIZENS := 32645
CURSOR_SIZEALL := 32646
CURSOR_NO := 32648
CURSOR_HAND := 32649
CURSOR_APPSTARTING := 32650


SetSystemCursor(cursorID) {
	hCursor := DllCall("LoadCursor", "Ptr", 0, "Int", cursorID, "Ptr")
	if not hCursor
		return
	DllCall("SetSystemCursor", "Ptr", hCursor, "UInt", CURSOR_NORMAL)
}

RestoreSystemCursor() {
	DllCall("SystemParametersInfo", "UInt", 87, "UInt", 0, "Ptr", 0, "UInt", 0)
}

IsMouseOver(hwnd := WinExist("A")) {
	if not IsNumber(hwnd) and not (hwnd := WinExist(hwnd))
		return
	MouseGetPos(, , &mouse_hwnd)
	return hwnd == mouse_hwnd
}

Scroll(amount) {
	; 获取当前窗口的句柄
	MouseGetPos(, , &hwnd)
	; 发送滚动消息到当前窗口
	DllCall("user32.dll\SendMessage", "Ptr", hwnd, "UInt", 0x115, "Ptr", amount, "Ptr", 0)
}

GetInstallDirectory() {
	return RegRead("HKLM\SOFTWARE\AutoHotkey", "InstallDir", "")
}

GetHostDirectory() {
	SplitPath(A_AhkPath, , &dir)
	return dir
}

GetHostExecutableName() {
	SplitPath(A_AhkPath, &fileName)
	return fileName
}

CanUIAccess() {
	; 定义正则表达式
	static pattern := "AutoHotkey(\d{2})_UIA\.exe"

	; 使用 RegExMatch 匹配并提取子模式
	if (RegExMatch(GetHostExecutableName(), pattern, &match)) {
		; match[1] 包含第一个捕获组的内容
		return match[1]
	} else {
		return false
	}
}
calcX(x, hwnd := WinExist("A")) {

	if (x > 1)
		return x

	if not IsNumber(hwnd) and not (hwnd := WinExist(hwnd))
		return

	try {
		WinGetClientPos(, , &width, , hwnd)

	} catch as e{
		return
	}

	return x <= -1 ? x + width : x * width
}

calcY(y, hwnd := WinExist("A")) {

	if (y > 1)
		return y

	if not IsNumber(hwnd) and not (hwnd := WinExist(hwnd))
		return

	try {
		WinGetClientPos(, , , &height, hwnd)

	} catch as e {
		return
	}

	return y <= -1 ? y + height : y * height

}


MouseMove2(x, y, rest*) {
	MouseMove(calcX(x), calcY(y), rest*)
}

Click2(x, y?, hwnd := WinExist("A"), restore := false) {

	if not IsNumber(hwnd) and not (hwnd := WinExist(hwnd))
		return

	if (IsObject(x)) {

		y := x[2]
		x := x[1]
	}
	x := calcX(x, hwnd)
	y := calcY(y, hwnd)

	coordModeOld := A_CoordModeMouse
	CoordMode("Mouse", "Client")

	if restore {
		RememberMouse()
		BlockInput("MouseMove")
	}

	Click(x, y, options?)

	; if (IsSet(time))
	; 	Sleep(time)

	if restore {
		RestoreMouse()
		BlockInput("MouseMoveOff")
	}

	CoordMode("Mouse", coordModeOld)
}

ControlClick2(x, y, hwnd := WinExist("A"), button?, option?) {
	if not IsNumber(hwnd) and not (hwnd := WinExist(hwnd))
		return
	ControlClick("x" calcX(x, hwnd) " y" calcY(y, hwnd), hwnd, , button?, , option?)
}

ControlSend2(keys, hwnd := WinExist("A"), control?) {
	ControlSend(keys, control?, hwnd)
}

RememberMouse(delay := 20){
	if (delay >= 0)
		Sleep(delay)
	global savedMouseX, savedMouseY
	MouseGetPos(&savedMouseX, &savedMouseY)
	return [savedMouseX, savedMouseY]
}

RestoreMouse(pos := false, delay := 20) {
	global savedMouseX, savedMouseY
	if (delay >= 0)
		Sleep(delay)
	if (pos)
		MouseMove(pos[1], pos[2])
	else if savedMouseX and savedMouseY
		MouseMove(savedMouseX, savedMouseY)
}

ImageSearch2(image, startX, startY, endX, endY, hwnd := WinExist("A"), imageBase := ".\resources\", option := "") {

	if not IsNumber(hwnd) and not (hwnd := WinExist(hwnd))
		return

	startX := calcX(startX, hwnd)
	startY := calcY(startY, hwnd)
	endX := calcX(endX, hwnd)
	endY := calcY(endY, hwnd)

	PosClientToScreen(hwnd, &startX, &startY)
	PosClientToScreen(hwnd, &endX, &endY)
	; echo(startX " " startY " " endX " " endY, 10000)

	pixelModeOld := A_CoordModePixel
	CoordMode("Pixel", "Screen")

	found := ImageSearch(&foundX, &foundY, startX, startY, endX, endY, option imageBase image)
	
	CoordMode("Pixel", pixelModeOld)

	return found ? [foundX, foundY] : false
}

SeekImages(images, coord := "Client", options := "") {

	coordModeOld := A_CoordModePixel
	CoordMode("Pixel", coord)

	WinGetClientPos(, , &width, &height, "A")

	for (image in images) {
		if (ImageSearch(&foundX, &foundY, 0, 0, width, height, options ? options " " image : image)) {
			imagefile := image
			break
		}
	}
	CoordMode("Pixel", coordModeOld)
	if (IsSet(foundX) and foundX)
		return [foundX, foundY, imagefile]
	else
		return false
}

; 函数：获取指定目录的所有文件并返回为数组
GetDirectoryFiles(pattern := "*.*", absolutePath := true) {
	files := []  ; 初始化文件数组

	; 使用 DirGetFiles 获取匹配的文件列表
	Loop files, pattern, "F" {
		if (absolutePath)
			files.Push(A_LoopFileFullPath)  ; 添加文件到数组
		else
			files.Push(A_LoopFileName)  ; 添加文件到数组
	}

	return files  ; 返回文件数组
}

; 将屏幕坐标转换为客户端坐标
PosScreenToClient(hWnd, &x, &y) {
	pt := Buffer(8)  ; 创建一个8字节的缓冲区
	NumPut("Int", x, pt, 0)  ; 将x坐标写入缓冲区
	NumPut("Int", y, pt, 4)  ; 将y坐标写入缓冲区

	; 调用 ScreenToClient 函数
	DllCall("user32\ScreenToClient", "ptr", hWnd, "ptr", pt)

	; 从缓冲区读取转换后的坐标
	x := NumGet(pt, 0, "Int")
	y := NumGet(pt, 4, "Int")
}


; 将屏幕坐标转换为客户端坐标
PosClientToScreen(hWnd, &x, &y) {
	pt := Buffer(8)  ; 创建一个8字节的缓冲区
	NumPut("Int", x, pt, 0)  ; 将x坐标写入缓冲区
	NumPut("Int", y, pt, 4)  ; 将y坐标写入缓冲区

	; 调用 ClientToScreen 函数
	DllCall("user32\ClientToScreen", "ptr", hWnd, "ptr", pt)

	; 从缓冲区读取转换后的坐标
	x := NumGet(pt, 0, "Int")
	y := NumGet(pt, 4, "Int")
}

;============================================
; 检测光标是否位于坐标系中心
; tolerance		容错像素
; coord 		"Client" or "Window"
;============================================
IsMouseAtCenter(tolerance := 2, coord := "Client") {

	coordModeOld := A_CoordModeMouse

	CoordMode("Mouse", coord)
	; 获取活动窗口句柄及其尺寸
	if coord == "Client"
		WinGetClientPos(&x, &y, &width, &height)
	else
		WinGetPos(&x, &y, &width, &height)

	; 计算窗口中心坐标
	centerX := width // 2
	centerY := height // 2
	
	; 获取鼠标当前坐标
	MouseGetPos(&mouseX, &mouseY)
	; echo("x" x " y " y " w " width " h " height " mx " mouseX " my " mouseY " cx " centerX " cy " centerY)

	CoordMode("Mouse", coordModeOld)

	; 检查鼠标是否在容错范围内
	return Abs(mouseX - centerX) <= tolerance and Abs(mouseY - centerY) <= tolerance
}


; Enumerator Guide see [https://www.autohotkey.com/boards/viewtopic.php?t=88725] 
; and [https://www.autohotkey.com/boards/viewtopic.php?style=19&t=105032

class ItemToPropertyMapProxy {

	__new() {
		this.defineProp("__item", {value: Map()})

	}
	__call(name, params) {
		if (this.__item.HasMethod(name))
			return this.__item.%name%(params*)
		else
			throw Error("not specify function " name)
	}

	__get(name, args) {
		return this[name]
	}

	__set(name, args, value) {
		this[name] := value
	}
}

AddFlags(&var, flags) {
	return var |= flags
}

RemoveFlags(&var, flags) {
	return var &= ~flags
}

IncludeFlags(var, flags) {
	return var & flags
}

HasFlags(var, flags) {
	return var & flags == flags
}

ToggleFlags(&var, flags) {
	return var ^= flags
}

AssignObject(target, properties, AsProperty := true) {
	if (IsObject(target)) {
		props := Object.prototype.OwnProps.call(properties)
		for k, v in props {
			if (AsProperty)
				target.%k% := v
			else
				target[k] := v
		}
	}
	return target
}

ClientAspectRatio(hwnd := WinExist("A")) {
	if not IsNumber(hwnd) and not (hwnd := WinExist(hwnd))
		return
	WinGetClientPos(, , &width, &height, hwnd)
	return width / height
}

class AspectRatio {

	static aliases := [
		[21/9, "21:9", "ultrawide"],
		[16/9, "16:9", "standard widescreen"],
		[16/10, "16:10", "productivity widescreen"],
		[4/3, "4:3", "classic"],
	]

	static tolerance := 0.06

	; AspectRatio.alias() // [16/9, "16:9", "standard widescreen"]
	; AspectRatio.alias(AspectRatio.get("title1"))
	
	static alias(ratio := AspectRatio.get()) {

		if not IsNumber(ratio)
			ratio := ClientAspectRatio(ratio)

		for entry in AspectRatio.aliases {
			if Abs(entry[1] - ratio) <= AspectRatio.tolerance
				return [ratio, entry[2], entry[3]]
		}

		return [ratio, Format("{:.2f}:1", ratio), "uncommon"]
	}

	; AspectRatio.is("21:9", AspectRatio.get("title1"))
	static is(description, ratio?) {
		if (IsNumber(SubStr(description, 1, 1)))
			return AspectRatio.alias(ratio?)[2] == description
		else
			return AspectRatio.alias(ratio?)[3] == description
	}

	static get(hwnd := WinExist("A")) {

		if not IsNumber(hwnd) and not (hwnd := WinExist(hwnd))
			return

		return ClientAspectRatio(hwnd)
	}
}


CalculateAspectRatio(a, b) {
	; 确保 a 和 b 都是正整数
	a := Abs(Round(a))
	b := Abs(Round(b))
	
	; 计算最大公约数 (GCD)
	gcd := GreatestCommonDivisor(a, b)
	
	; 使用最大公约数简化比例
	return [a // gcd, b // gcd]
}

; 辅助函数: 计算最大公约数 (使用欧几里得算法)
GreatestCommonDivisor(a, b) {
	while (b != 0) {
		t := b
		b := Mod(a, b)
		a := t
	}
	return a
}

EveryKeysPhysicalState(keys*) {
	for key in keys
		if not GetKeyState(key, "P")
			return false
	return true
}

NotKeysPhysicalState(keys*) {
	for key in keys
		if GetKeyState(key, "P")
			return false
	return true
}

AnyKeysPhysicalState(keys*) {
	for key in keys
		if GetKeyState(key, "P")
			return true
	return false
}


DumpObjectMsgbox(pairs) {
	for k, v in pairs.OwnProps()
		if not v is Func
			msgbox(k ": " v)
}
DumpArrayMsgbox(list) {
	concat := "["
	for item in list
		if not item is Func
			concat .= "`"" item "`", "

	concat .= "]"
	msgbox(concat)
}

; dont put those function generated by Func.prototype.bind()
FlexibleCall(fn, args*) {

	static CheckParamSize(fn, size) {

		min := fn.MinParams
		max := fn.MaxParams

		; 1: one more param
		; 0: passed
		; -2: 2 params needed

		if size > max
			return size - max
		else if size >= min
			return 0
		else
			return size - min
	}

	if not failed := CheckParamSize(fn, args.length)
		return fn(args*)
	else if failed > 0 {
		args.capacity -= failed
		return fn(args*)
	} else {
		name := fn.name || "<anonymous>"
		throw Error(name " too few param, need " fn.MinParams " but give " args.length, name)
	}
}