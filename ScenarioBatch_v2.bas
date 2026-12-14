' =====================================================================
'  SCENARIO BATCH - consolidated update (types in one pass)
'
'  WHERE EACH PART GOES
'    Part 1  top of PresetConfig (with the other Const lines)      [NEW]
'    Part 2  PresetConfig: REPLACE your SetValue and WriteCell     [CHANGED]
'    Part 3  PresetConfig: add at the bottom                       [NEW]
'            (if you typed ScenarioRowOf / ScenarioLabel /
'             ApplyScenarioRow / ValidateScenarios / ColLetter
'             from ScenarioBatch.bas, delete those first)
'    Part 4  Automation module, inside RunBatch                    [CHANGED]
'
'  Then: Debug > Compile VBAProject.
' =====================================================================


' =====================================================================
'  PART 1 - constants (top of PresetConfig, before any Sub/Function)
' =====================================================================
Const SCEN_SHEET As String = "Scenarios"
Const SCEN_FIRST_ROW As Long = 3


' =====================================================================
'  PART 2 - replace SetValue and WriteCell
'  (adds: formula-by-label via baseline, drop-down validation check)
' =====================================================================

Function SetValue(sect As String, key As String, v As String, ln As Long) As Boolean
    Dim sh As Worksheet, c As Range
    On Error Resume Next
    Set sh = ThisWorkbook.Worksheets(sect)
    On Error GoTo 0
    If sh Is Nothing Then AddLog ln, "sheet not found: " & sect: Exit Function

    Set c = FindTarget(sh, key)
    If c Is Nothing Then AddLog ln, "not found: " & key: Exit Function
    Set c = c.Cells(1, 1).MergeArea.Cells(1, 1)
    If c.HasFormula Then AddLog ln, "skipped formula cell " & c.Address(0, 0): Exit Function

    ' a formula override goes through the baseline so Clear can undo it
    If Left$(Trim$(CStr(ToValue(v))), 1) = "=" Then
        SetValue = WriteCell(c, v, ln): Exit Function
    End If

    On Error GoTo Fail
    c.Value = ToValue(v)
    If Not mPresetVals Is Nothing Then mPresetVals(sh.Name & "!" & c.Address(0, 0)) = c.Value
    If Not IsValidEntry(c) Then
        AddLog ln, "'" & v & "' is not an allowed value for " & c.Address(0, 0): Exit Function
    End If
    SetValue = True
    Exit Function
Fail:
    AddLog ln, "cannot write " & c.Address(0, 0)
End Function

Function WriteCell(c As Range, ByVal v As String, ln As Long, Optional useBaseline As Boolean = True) As Boolean
    Dim x As Variant
    If useBaseline Then RememberBaseline c
    x = ToValue(v)
    On Error GoTo Fail
    If VarType(x) = vbString Then
        If Left$(x, 1) = "=" Then
            If c.NumberFormat = "@" Then c.NumberFormat = "General"
            c.Formula = x
        Else
            c.Value = x
        End If
    Else
        c.Value = x
    End If
    If Not mPresetVals Is Nothing Then mPresetVals(c.Worksheet.Name & "!" & c.Address(0, 0)) = c.Formula
    If Not IsValidEntry(c) Then
        AddLog ln, "'" & v & "' is not an allowed value for " & c.Address(0, 0): Exit Function
    End If
    WriteCell = True
    Exit Function
Fail:
    AddLog ln, "cannot write " & c.Address(0, 0) & " - " & Err.Description
End Function


' =====================================================================
'  PART 3 - new routines (bottom of PresetConfig)
' =====================================================================

' True if the cell has no Data Validation, or its value passes it
Function IsValidEntry(c As Range) As Boolean
    IsValidEntry = True
    On Error Resume Next
    IsValidEntry = c.Validation.Value
    On Error GoTo 0
End Function

' Master switch: Batch cell named use_presets = TRUE (missing name = off)
Function UsePresets() As Boolean
    On Error Resume Next
    UsePresets = (ThisWorkbook.Names("use_presets").RefersToRange.Value = True)
    On Error GoTo 0
End Function

' Row on the Scenarios sheet for a request number (0 = none)
Function ScenarioRowOf(ByVal reqNo As Long) As Long
    Dim ws As Worksheet, r As Long, last As Long, v As Variant
    On Error Resume Next
    Set ws = ThisWorkbook.Worksheets(SCEN_SHEET)
    On Error GoTo 0
    If ws Is Nothing Then Exit Function
    last = ws.Cells(ws.Rows.Count, 1).End(xlUp).Row
    For r = SCEN_FIRST_ROW To last
        v = ws.Cells(r, 1).Value
        If Not IsError(v) And Not IsEmpty(v) Then
            If IsNumeric(v) Then
                If CLng(v) = reqNo Then ScenarioRowOf = r: Exit Function
            End If
        End If
    Next r
End Function

' Scenario name for a request (blank if none)
Function ScenarioLabel(ByVal reqNo As Long) As String
    Dim r As Long
    r = ScenarioRowOf(reqNo)
    If r > 0 Then ScenarioLabel = Trim$(ThisWorkbook.Worksheets(SCEN_SHEET).Cells(r, 2).Text)
End Function

' Applies the request's Scenarios row on top of the loaded base preset.
' Key "points" under a [curve ...] section = whole curve in one cell,
' e.g.  *: 30; 2: 40    or    *: 45%; 1>0.5: 50%
Function ApplyScenarioRow(ByVal reqNo As Long) As Boolean
    Dim ws As Worksheet, r As Long, c As Long, lastCol As Long
    Dim sect As String, key As String, cell As Range, ok As Boolean, evMode As Boolean
    Dim pt As Variant, s As String, k2 As String, v2 As String

    ApplyScenarioRow = True
    r = ScenarioRowOf(reqNo)
    If r = 0 Then Exit Function
    Set ws = ThisWorkbook.Worksheets(SCEN_SHEET)
    If mPresetVals Is Nothing Then Set mPresetVals = CreateObject("Scripting.Dictionary")
    mLog = ""
    evMode = Application.EnableEvents
    Application.EnableEvents = False

    lastCol = ws.Cells(2, ws.Columns.Count).End(xlToLeft).Column
    ok = True
    For c = 3 To lastCol
        Set cell = ws.Cells(r, c)
        If IsError(cell.Value) Then
            AddLog r, ColLetter(c) & ": error value in scenario cell": ok = False
        ElseIf Trim$(CStr(cell.Value)) <> "" Then
            sect = Trim$(ws.Cells(1, c).Text)
            If sect = "" Then sect = XVA_SHEET
            key = Trim$(ws.Cells(2, c).Text)
            If LCase$(key) = "points" Then
                For Each pt In Split(Replace(CStr(cell.Value), ";", ","), ",")
                    s = Trim$(Replace(CStr(pt), ":", ": "))
                    If s <> "" Then
                        If SplitKV(s, k2, v2) Then
                            If Not ApplyEntry(sect, k2, v2, r) Then ok = False
                        Else
                            AddLog r, ColLetter(c) & ": cannot read '" & s & "'": ok = False
                        End If
                    End If
                Next pt
            ElseIf Not ApplyEntry(sect, key, YamlValue(cell.Value), r) Then
                ok = False
            End If
        End If
    Next c

    Application.EnableEvents = evMode
    If Not ok Then
        MsgBox "Scenario for request " & reqNo & " (" & ws.Cells(r, 2).Text & _
               ") had problems (line = Scenarios row):" & vbLf & vbLf & Left$(mLog, 900), vbExclamation
    End If
    ApplyScenarioRow = ok
End Function

' Pre-flight check before the batch starts
Function ValidateScenarios(ByVal fromReq As Long, ByVal toReq As Long) As Boolean
    Dim ws As Worksheet, c As Long, lastCol As Long, sect As String, key As String
    Dim p As Long, mode As String, sheetName As String, sh As Worksheet, tgt As Range
    Dim r0 As Long, n As Long, rq As Long, cnt As Long, eff As String, pr As String
    Dim msg As String

    ValidateScenarios = True
    On Error Resume Next
    Set ws = ThisWorkbook.Worksheets(SCEN_SHEET)
    On Error GoTo 0
    If ws Is Nothing Then Exit Function

    ' 1) every column header must point at something real
    lastCol = ws.Cells(2, ws.Columns.Count).End(xlToLeft).Column
    For c = 3 To lastCol
        sect = Trim$(ws.Cells(1, c).Text)
        If sect = "" Then sect = XVA_SHEET
        key = Trim$(ws.Cells(2, c).Text)
        p = InStr(sect, "[")
        If p = 0 Then sheetName = sect Else sheetName = Trim$(Left$(sect, p - 1))
        mode = ""
        If p > 0 Then mode = LCase$(Application.Trim(Replace(Mid$(sect, p + 1), "]", "")))

        If key = "" Then
            msg = msg & ColLetter(c) & ": no key in row 2" & vbLf
        Else
            Set sh = Nothing
            On Error Resume Next
            Set sh = ThisWorkbook.Worksheets(sheetName)
            On Error GoTo 0
            If sh Is Nothing Then
                msg = msg & ColLetter(c) & ": sheet not found: " & sheetName & vbLf
            ElseIf LCase$(key) = "points" And Left$(mode, 6) <> "curve " Then
                msg = msg & ColLetter(c) & ": 'points' needs a [curve ...] section in row 1" & vbLf
            ElseIf p = 0 Then
                If FindTarget(sh, key) Is Nothing Then msg = msg & ColLetter(c) & ": not found: " & key & vbLf
            ElseIf mode = "cells" Then
                Set tgt = Nothing
                On Error Resume Next
                Set tgt = ThisWorkbook.Names(key).RefersToRange
                If tgt Is Nothing Then Set tgt = sh.Range(key)
                On Error GoTo 0
                If tgt Is Nothing Then msg = msg & ColLetter(c) & ": cell not found: " & key & vbLf
            ElseIf Left$(mode, 6) = "curve " Then
                If Not FindCurveBlock(sh, Trim$(Mid$(mode, 7)), r0, n) Then _
                    msg = msg & ColLetter(c) & ": curve block not found: " & Mid$(mode, 7) & vbLf
            Else
                msg = msg & ColLetter(c) & ": unknown section type: " & sect & vbLf
            End If
        End If
    Next c

    ' 2) no duplicate request rows; scenario rows need a base preset
    For rq = fromReq To toReq
        cnt = Application.WorksheetFunction.CountIf(ws.Columns(1), rq)
        If cnt > 1 Then msg = msg & "Request " & rq & " appears " & cnt & " times" & vbLf
        pr = PresetForRequest(rq)
        If pr <> "" Then eff = pr
        If ScenarioRowOf(rq) > 0 And eff = "" Then
            msg = msg & "Request " & rq & ": scenario row but no base preset (use defaults.yaml)" & vbLf
        End If
    Next rq

    If msg <> "" Then
        MsgBox "Scenarios sheet problems - batch not started:" & vbLf & vbLf & Left$(msg, 900), vbExclamation
        ValidateScenarios = False
    End If
End Function

' Column number -> letter
Function ColLetter(ByVal c As Long) As String
    ColLetter = Split(ThisWorkbook.Worksheets(1).Cells(1, c).Address(True, False), "$")(0)
End Function


' =====================================================================
'  PART 4 - RunBatch (Automation module)
'  These REPLACE the preset lines you added to RunBatch earlier.
'  Delete the old ones first (incl. the old Dim curPreset / wantPreset),
'  otherwise VBA reports "Duplicate declaration".
' =====================================================================
'
' --- 4a. ABOVE  For i = fromReq To toReq  -----------------------------
'
'    Dim usePre As Boolean, curPreset As String, wantPreset As String
'    usePre = UsePresets()
'    If usePre Then
'        For i = fromReq To toReq
'            wantPreset = PresetForRequest(i)
'            If wantPreset <> "" Then
'                If Dir$(PresetPath(wantPreset)) = "" Then
'                    MsgBox "Preset file missing for request " & i & ":" & vbLf & PresetPath(wantPreset)
'                    Exit Sub
'                End If
'            End If
'        Next i
'        If Not ValidateScenarios(fromReq, toReq) Then Exit Sub
'    End If
'
' --- 4b. FIRST lines inside the loop (before the J13 / MAIN_CONTROL lines)
'
'        If usePre Then
'            wantPreset = PresetForRequest(i)
'            If wantPreset = "" Then wantPreset = curPreset
'            If wantPreset <> "" Then
'                If Not ApplyPresetFile(PresetPath(wantPreset), False, False) Then
'                    MsgBox "Preset problem at request " & i & " - batch stopped"
'                    Exit Sub
'                End If
'                curPreset = wantPreset
'            End If
'            If Not ApplyScenarioRow(i) Then Exit Sub
'        End If
'
' --- 4c. right AFTER the line ending  .value = Now  ---------------------
'
'        With Range("BatchResultsStart").Offset(-10, (i - 1 - (fromReq - 1)) * 2)
'            .ClearComments
'            If usePre And curPreset <> "" Then _
'                .AddComment "Preset: " & curPreset & vbLf & "Scenario: " & ScenarioLabel(i)
'        End With
'
' --- 4d. right AFTER  Call PriceCVA  -----------------------------------
'
'        SnapshotOverrides i, curPreset, _
'            BatchSheet.Range("BatchStart").Offset(i, 1).Value & " | " & ScenarioLabel(i)
'
' =====================================================================
