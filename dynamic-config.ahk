#Requires AutoHotkey v2+
class DynamicConfigSection {

	__new(section, path := "config.ini", default := 0) {

		this.defineProp("_section", {
			value: section
		})

		this.defineProp("_file", {
			value: path
		})

		this.defineProp("_default", {
			value: default
		})
	}

	__get(name, args) {
		return IniRead(this._file, this._section, name, this._default)
	}

	__set(name, args, value) {
		if (value is Array)
			IniDelete(this._file, this._section, name)
		else
			IniWrite(value, this._file, this._section, name)
	}
	
	toString() {
		return IniRead(this._file, this._section)
	}

	__enum(numberOfVars) {
		items := {}
		loop parse this.ToString(), "`n" {
			item := StrSplit(A_LoopField, "=")
			items.%item[1]% := item[2]
		}
		return items.OwnProps()
	}
}

class DynamicConfig {

	__new(path := "config.ini") {
		this.defineProp("_file", {
			value: path
		})
	}

	__get(name, args) {
		return DynamicConfigSection(name, this._file)
	}

	__set(name, args, value) {
		if (value is Array)
			IniDelete(this._file, name)
		else if (value is Object)
			for k, v in value.OwnProps()
				IniWrite(v, this._file, name, k)
		else
			throw Error("section must given object or array")
	}

	__enum(numberOfVars) {
		dynamicSections := []

		loop parse IniRead(this._file), "`n" {
			dynamicSections.push(DynamicConfigSection(A_LoopField, this._file))
		}

		return dynamicSections.__enum(numberOfVars)
	}
}