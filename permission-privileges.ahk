#Requires AutoHotkey v2+
#include utils-noro.ahk
;============================================
; 申请UIAccess
;============================================
PrivilegeWithUIAccess() {
	if not CanUIAccess() and not A_IsAdmin {
		try {

			if not A_IsCompiled {
				Run("*UIAccess " A_ScriptFullPath)
				ExitApp
			} else if ( result := MsgBox("由于脚本已编译为.exe，无法使用UIAccess进行绕行。`n[是]：提权为管理员`n[否]：忽略", ,"YesNo")) {
				msgbox(result)
				if result == "Yes"
					return PrivilegeAsAdmin()
				else
					return false
			}
		}
	}
	return true
}

;============================================
; 申请管理员权限
;============================================
PrivilegeAsAdmin() {
    if not (A_IsAdmin or RegExMatch(DllCall("GetCommandLine", "str"), " /restart(?!\S)")) {
        try {
            if A_IsCompiled
                Run('*RunAs "' A_ScriptFullPath '" /restart')
            else
                Run('*RunAs "' A_AhkPath '" /restart "' A_ScriptFullPath '"')
        }
        ExitApp
    }
    return true
}

PrivilegeWhatever(uiAccessPrefer := true) {
    if CanUIAccess() or A_IsAdmin
        return
    if A_IsCompiled or not uiAccessPrefer
        PrivilegeAsAdmin()
    else
        PrivilegeWithUIAccess()
}