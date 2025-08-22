#Requires AutoHotkey v2.0

global g_SaveDir := A_Desktop

global g_ConfigFile := A_ScriptDir "\config.txt"
global g_SaveDir := A_Desktop

if FileExist(g_ConfigFile)
{
    try
        g_SaveDir := FileRead(g_ConfigFile, "UTF-8")
}

mainGui := Gui("Resize", "GitAria")
mainGui.SetFont("s10", "Segoe UI")
TraySetIcon("app.ico", IconNumber := 1)

mainGui.Add("Text",, "Download link:")
linkEdit := mainGui.Add("Edit", "w400 vArtifactLink")

mainGui.Add("Text",, "Filename:")
fileNameEdit := mainGui.Add("Edit", "w400 vFileName", "")
mainGui.Add("Text",, "Leave empty to not modify it:")

mainGui.Add("Text",, "Save to:")
saveDirEdit := mainGui.Add("Edit", "w350 vSaveDir", g_SaveDir)
btnBrowse := mainGui.Add("Button", "x+5 w40", "...")
btnBrowse.OnEvent("Click", ChooseFolder)

btnDownload := mainGui.Add("Button", "xm y+10 w150 h30", "Download")
btnDownload.OnEvent("Click", StartDownload)

mainGui.Show()

ChooseFolder(*)
{
    global saveDirEdit
    selected := DirSelect()
    if (selected != "")
        saveDirEdit.Value := selected
}

StartDownload(*)
{
    global linkEdit, saveDirEdit, fileNameEdit, g_ConfigFile

    url := linkEdit.Value
    outDir := saveDirEdit.Value
    outFile := fileNameEdit.Value

    if (url = "")
    {
        MsgBox "Please, enter a valid link.", "Error"
        return
    }

    if (!DirExist(outDir))
    {
        MsgBox "Target folder does not exist.", "Error"
        return
    }
    try FileDelete(g_ConfigFile)
    FileAppend(outDir, g_ConfigFile, "UTF-8")
    cmd := ""
    exePath := A_ScriptDir "\aria2c\aria2c.exe"
    if (outFile = "")
    {
        cmd := Format('"{1}" -x16 -s16 -d "{2}" "{3}"', exePath, outDir, url)
    }
    else
    {
       if InStr(outFile, ".zip") = 0
       {
            outFile := outFile . ".zip"
       }
       cmd := Format('"{1}" -x16 -s16 -d "{2}" -o "{3}" "{4}"', exePath, outDir, outFile, url)
    }
    Run cmd
}

