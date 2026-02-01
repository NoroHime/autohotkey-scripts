#Requires AutoHotkey v2+

#include dynamic-config.ahk

states := {}
subjects := {}

SubjectAssign(subject, content?) {

	if not IsObject(subject)
		pairs := {%subject%: content}
	else
		pairs := subject

	for subject, content in pairs.OwnProps() {
		states.%subject% := DynamicConfig().states.%subject%
		subjects.%subject% := content
	}
}

StateAssign(state*) {
	static generated := 0
	for s in state {
		if not states.HasOwnProp(s)
			states.%StrUpper(s)% := (1 << generated++)
	}
}

states.assign := (this, args*) => StateAssign(args*)
subjects.assign := (this, args*) => SubjectAssign(args*)

; states.assign("ate")
; ; States.assign("rotten")
; ; States.assign("wet")
; ; TrayTip(StateStrByBin(StateBinByStr("ate")))
; subjects.assign("human", "a perfume smell human")
; ; let("human", "ate")
; ; StatesAdd("human", "ate")
; msgbox(are("human", "ate"))

StatesStorage(subject) {
	DynamicConfig().states.%subject% := states.%subject%
}

StatesRestore(subject) {
	states.%subject% := DynamicConfig().states.%subject%
}

StateBinByStr(sState*) {
	
	binary := 0

	for s in sState
		binary += states.%s%

	return binary
}

StateStrByBin(iState) {

	for subject, state in states.OwnProps()
		if IsNumber(state) and iState & state and not subjects.hasProp(subject) {
			return subject
		}

	return ""
}

StatesArrayByBin(iState) {
	arrayed := []
	while iState {
		state_name_single := StateStrByBin(iState)
		arrayed.push(state_name_single)
		iState -= StateBinByStr(state_name_single)
	}
	return arrayed
}

are(subject, state*) {

	binary := 0

	for s in state {
		if not IsNumber(s)
			s := StateBinByStr(s)
		binary += s
	}

	return states.%subject% & binary
}

let(subject, state*) {

	binary := 0

	for s in state {
		if not IsNumber(s)
			s := StateBinByStr(s)
		binary += s
	}

	states.%subject% |= binary
	StatesStorage(subject)
}

never(subject, state*) {

	binary := 0

	for s in state {
		if not IsNumber(s)
			s := StateBinByStr(s)
		binary += s
	}

	states.%subject% &= ~binary
	StatesStorage(subject)
}

toggle(subject, state*) {

	binary := 0

	for s in state {
		if not IsNumber(s)
			s := StateBinByStr(s)
		binary += s
	}

	states.%subject% ^= binary
	StatesStorage(subject)

	return states.%subject% & binary
}