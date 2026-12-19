
Set shell = CreateObject("WScript.Shell")
Set fso = CreateObject("Scripting.FileSystemObject")

folder = fso.GetParentFolderName(WScript.ScriptFullName)
command = """" & folder & "\gymBro\start-gymBro.bat"" silent"

shell.Run command, 0, False
