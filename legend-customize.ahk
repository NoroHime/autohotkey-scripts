#Requires AutoHotkey v2+

#include dynamic-config.ahk

OnClipboardChange WhenClipChangedLegend

TrayTip("脚本已启动", , "Iconi")

DynamicConfig().variables.counter := inputbox("1、剪切板更新uid提示声`n2、存储并累加更新计数器`n3、在以下输入框更新数值`n4、退出时关闭微信输入法", "脚本已启动", , DynamicConfig().variables.counter).value

WhenClipChangedLegend(DataType) {
	static UIDLastSent := 0

	if DataType == 1 and strlen(A_Clipboard) == 9 and UIDLastSent != A_Clipboard {
		UIDLastSent := A_Clipboard
		SoundPlay(A_WinDir "\Media\Alarm02.wav")
		TrayTip(++DynamicConfig().variables.counter)
	}
}

OnExit OnScriptExit

OnScriptExit(ExitReason, ExitCode){
	
	if ExitReason == "Menu" {

		KillProcesses("wetype_renderer.exe", "wetype_update.exe", "wetype_server.exe", "wetype_servive.exe")
		TrayTip("已结束微信输入法")
	}
}

KillProcesses(PIDOrNames*) {
	for proc in PIDOrNames
		While ProcessExist(proc)
			ProcessClose(proc)
}