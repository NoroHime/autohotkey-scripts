/*
 * author: noro(NoroHime)
 */

#Requires AutoHotkey v2+
#SingleInstance Force
#MaxThreadsPerHotkey 2
#include permission-privileges.ahk
PrivilegeWhatever()

; usage: DetourKey("ctrl", "down")
DetourKey(key, UpDown := "", delay := 50) {
	DllCall("keybd_event", "Int", GetKeyVK(key), "Int", GetKeySC(key), "Int", UpDown == "up" ? 2 : 0, "Int", 0)
	Sleep(delay)
	if not UpDown {
		DllCall("keybd_event", "Int", GetKeyVK(key), "Int", GetKeySC(key), "Int", 2, "Int", 0)
		Sleep(delay)
	}
}

HD2BeaconCommand(sequence, isArrow := false) {
	DetourKey("ctrl", "down")
	loop parse, sequence {
		if isArrow {
				switch A_LoopField, false {
				case "W":
					DetourKey("Up")
				case "S":
					DetourKey("Down")
				case "A":
					DetourKey("Left")
				case "D":
					DetourKey("Right")
			}
		} else
			DetourKey(A_LoopField)
	}
	DetourKey("ctrl", "up")
}

global stratagems := Map(
	"DDW", "轨道精准打击",
	"SADDW", "唯一真旗",
)

MapToDisplayList(m) {
	list := []
	for k, v in m
		list.Push(k " - " v)
	return list
}

MapGetKeyByIndex(m, index) {
	i := 0
	for k, v in m {
		if ++i = index
			return k
	}
}

; ==================== 脚本控制 ====================

class FarmScript {
	static running := false
	static config := {seq: "DDW", isArrow: false, pickKey: "E", interval: 60, playSound: true}
	
	static toggle() {
		this.running := !this.running
		interval := this.config.interval * 1000
		
		if this.running {
			SetTimer(ObjBindMethod(this, "execute"), interval)
			TrayTip("脚本已启动，按F8关闭")
			this.execute()
		} else {
			TrayTip("脚本已停止")
		}
	}
	
	static execute() {
		if this.config.playSound
			SoundPlay(A_WinDir "\Media\Windows Balloon.wav")

		HD2BeaconCommand(this.config.seq, this.config.isArrow)
		loop 14 {
			if not this.running
				Reload
			
			DetourKey(this.config.pickKey, , 150)
			Sleep(1000)
		}
	}
}
class CommandRandomTimer {
	static running := false
	static config := {triggerKey: "F1", timeMin: 5, timeMax: 10, playSound: true}

	static toggle() {
		this.running := !this.running
		if this.running {
			; once time
			SetTimer(ObjBindMethod(this, "execute"), -Random(this.config.timeMin, this.config.timeMax) * 1000)
			TrayTip("随机触发" this.config.triggerKey "已启动(" this.config.timeMin "-" this.config.timeMax "s)")
		} else {
			TrayTip("脚本已停止")
		}
	}

	static execute() {

		if this.running
			SetTimer(ObjBindMethod(this, "execute"), -Random(this.config.timeMin, this.config.timeMax) * 1000)
		else {
			Reload()
			return
		}

		levelOld := A_SendLevel
		SendLevel(0)
		SendInput("{" this.config.triggerKey "}")
		SendLevel(levelOld)
		if this.config.playSound
			SoundPlay(A_WinDir "\Media\Windows Battery Critical.wav")
	}
}

; ==================== 设置界面 ====================

class SettingsGui extends Gui {
	__New() {
		super.__New(, "脚本设置")
		
		this.Add("Text", , "蓝币脚本 - F8键开启与关闭`n使用前请确保开启：无限战备、战备秒到、策略固定`n且自动呼叫的战备内容已装载为蓝币`n同时开启无限拾取蓝币，策略数量13或以上")
		
		this.Add("GroupBox", "w200 h70 Section", "战备的输入方式")
		this.Add("Radio", "vMethod Group xs+10 ys+20", "方向键")
		this.Add("Radio", "Checked", "WASD")
		
		this.Add("GroupBox", "w200 h90 xs Section", "自动呼叫的战备")
		this.ddl := this.Add("DropDownList", "vStratagem xs+10 ys+20 w180 Choose1", MapToDisplayList(stratagems))
		this.ddl.OnEvent("Change", ObjBindMethod(this, "OnStratagemChange"))
		this.Add("Text", "xs+10 y+5 h22 +0x200", "手动更改按键:")
		this.editSeq := this.Add("Edit", "vSeq yp x+5 w80", MapGetKeyByIndex(stratagems, 1))

		this.Add("GroupBox", "w200 h90 xs Section", "其他设置")
		this.Add("Text", "xs+10 ys+20 h22 +0x200", "拾取键:")
		this.Add("Edit", "vPickKey w30 yp x+5", "E")
		this.Add("Text", "xs+10 y+5 h22 +0x200", "循环时间(秒):")
		this.Add("Edit", "w50 yp x+5")
		this.Add("UpDown", "vInterval Range1-1000", 60)
		this.Add("Checkbox", "vBeaconSound xs+10 y+5 Checked", "播放提示音")
		

		this.Add("GroupBox", "w200 h120 xs Section", "随机触发按键 - F9切换")
		this.Add("Text", "xs+10 ys+20 h22 +0x200", "触发键:")
		this.Add("Edit", "vTriggerKey w30 yp x+5", "F1")
		this.Add("Text", "xs+10 y+5 h22 +0x200", "最小时间(秒):")
		this.Add("Edit", "w50 yp x+5")
		this.Add("UpDown", "vTimeMin Range1-1000", CommandRandomTimer.config.timeMin)
		this.Add("Text", "xs+10 y+5 h22 +0x200", "最大时间(秒):")
		this.Add("Edit", "w50 yp x+5")
		this.Add("UpDown", "vTimeMax Range1-1000", CommandRandomTimer.config.timeMax)
		this.Add("Checkbox", "vTriggerSound xs+10 y+5 checked", "播放提示音")

		this.Add("Button", "w75 h25 xs", "确定").OnEvent("Click", ObjBindMethod(this, "OnConfirm"))


		this.OnEvent("Close", (*) => ExitApp())
		this.Show()
	}
	
	OnStratagemChange(ctrl, info) {
		this.editSeq.Value := MapGetKeyByIndex(stratagems, ctrl.Value)
	}
	
	OnConfirm(btn, info) {
		saved := this.Submit()
		FarmScript.config.seq := saved.Seq
		FarmScript.config.isArrow := saved.Method = 1
		FarmScript.config.pickKey := saved.PickKey
		FarmScript.config.interval := saved.interval
		FarmScript.config.playSound := saved.BeaconSound
		CommandRandomTimer.config.triggerKey := saved.TriggerKey
		CommandRandomTimer.config.timeMin := saved.timeMin
		CommandRandomTimer.config.timeMax := saved.timeMax
		CommandRandomTimer.config.playSound := saved.TriggerSound
		TrayTip("配置已保存: " FarmScript.config.interval "s | " FarmScript.config.pickKey " | " FarmScript.config.seq " | " (FarmScript.config.isArrow ? "方向键" : "WASD"))
	}
}

; ==================== 启动 ====================

SettingsGui()

$*F8::{
	FarmScript.toggle()
}

$*F9::{
	CommandRandomTimer.toggle()
}