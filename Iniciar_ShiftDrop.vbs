' ShiftDrop v2.9 Async
' Concebido, idealizado e desenvolvido por Jean Lucca Machado da Silva.
Option Explicit
Dim sh, fso, dir, cmd
Set sh = CreateObject("WScript.Shell")
Set fso = CreateObject("Scripting.FileSystemObject")
dir = fso.GetParentFolderName(WScript.ScriptFullName)
cmd = "powershell.exe -NoLogo -NoProfile -NonInteractive -ExecutionPolicy Bypass -STA -WindowStyle Hidden -File """ & dir & "\ShiftDrop.ps1"""
sh.Run cmd, 0, False
