' =====================================================================
'  SCENARIO BATCH v3 - "current sheet is the base"
'
'  How it works
'    1. Set up XVA Pricer (Load Preset or by hand).
'    2. Fill the Scenarios tab with the changes per request.
'    3. Batch cell named use_scenarios = TRUE  -> Run Batch:
'         - snapshot of every cell the Scenarios columns can touch
'         - per request: restore snapshot, apply that request's row, price
'         - after the last request: restore snapshot (XVA Pricer = your base)
'       use_scenarios FALSE / missing -> RunBatch exactly as before.
'
'  WHAT TO DO (against what you typed from ScenarioBatch_v2.bas)
'    PresetConfig
'      a) Top of module: keep SCEN_SHEET / SCEN_FIRST_ROW, ADD Part 1.
'      b) DELETE: Function UsePresets, Function ValidateScenarios.
'      c) KEEP unchanged: SetValue, WriteCell, IsValidEntry,
'         ScenarioRowOf, ScenarioLabel, ApplyScenarioRow, ColLetter.
'      d) ADD Part 2 at the bottom.
'      e) OPTIONAL Part 3 (audit tags) inside SnapshotOverrides.
'    Automation (RunBatch)
'      f) DELETE the v2 Part 4 lines (usePre, curPreset, wantPreset,
'         PresetForRequest, ApplyPresetFile, the "Preset:" note).
'      g) ADD Part 4 below.
'    Batch tab
'      h) Formulas > Name Manager: rename use_presets -> use_scenarios
'         (Edit > Name), or create the name on your "Use scenarios" cell.
'    Then Debug > Compile VBAProject.
' =====================================================================


' =====================================================================
'  PART 1 - top of PresetConfig (with the other Dim / Const lines)
' =====================================================================
Dim mStart As Object


' =====================================================================
'  PART 2 - bottom of PresetConfig
' =====================================================================

' Master switch: Batch cell named use_scenarios = TRUE (missing name = off)
Function UseScenarios() As Boolean
    On Error Resume Next
    UseScenarios = (ThisWorkbook.Names("use_scenarios").RefersToRange.Value = True)
    On Error GoTo 0
End Function

' Reads the two header rows of a Scenarios column
Private Sub ParseHeader(ws As Worksheet, ByVal c As Long, sheetName As String, _
                        mode As String, key As String)
    Dim sect As String, p As Long
    sect = Trim$(ws.Cells(1, c).Text)
    If sect = "" Then sect = XVA_SHEET
    key = Trim$(ws.Cells(2, c).Text)
    p = InStr(sect, "[")
    If p = 0 Then
        sheetName = sect: mode = ""
    Else
        sheetName = Trim$(Left$(sect, p - 1))
        mode = LCase$(Application.Trim(Replace(Mid$(sect, p + 1), "]", "")))
    End If
End Sub

' Pre-flight check: every header resolves, no duplicate request rows
Function ValidateScenarios(ByVal fromReq As Long, ByVal toReq As Long) As Boolean
    Dim ws As Worksheet, c As Long, lastCol As Long, key As String, mode As String
    Dim sheetName As String, sh As Worksheet, tgt As Range, r0 As Long, n As Long
    Dim rq As Long, cnt As Long, msg As String

    ValidateScenarios = True
    On Error Resume Next
    Set ws = ThisWorkbook.Worksheets(SCEN_SHEET)
    On Error GoTo 0
    If ws Is Nothing Then
        MsgBox "Use scenarios is TRUE but there is no '" & SCEN_SHEET & "' sheet.", vbExclamation
        ValidateScenarios = False
        Exit Function
    End If

    lastCol = ws.Cells(2, ws.Columns.Count).End(xlToLeft).Column
    For c = 3 To lastCol
        ParseHeader ws, c, sheetName, mode, key
        Set sh = Nothing
        On Error Resume Next
        Set sh = ThisWorkbook.Worksheets(sheetName)
        On Error GoTo 0
        If key = "" Then
            msg = msg & ColLetter(c) & ": no key in row 2" & vbLf
        ElseIf sh Is Nothing Then
            msg = msg & ColLetter(c) & ": sheet not found: " & sheetName & vbLf
        ElseIf LCase$(key) = "points" And Left$(mode, 6) <> "curve " Then
            msg = msg & ColLetter(c) & ": 'points' needs a [curve ...] section in row 1" & vbLf
        ElseIf mode = "" Then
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
            msg = msg & ColLetter(c) & ": unknown section type: [" & mode & "]" & vbLf
        End If
    Next c

    For rq = fromReq To toReq
        cnt = Application.WorksheetFunction.CountIf(ws.Columns(1), rq)
        If cnt > 1 Then msg = msg & "Request " & rq & " appears " & cnt & " times" & vbLf
    Next rq

    If msg <> "" Then
        MsgBox "Scenarios sheet problems - batch not started:" & vbLf & vbLf & Left$(msg, 900), vbExclamation
        ValidateScenarios = False
    End If
End Function

' Records the current content of every cell a Scenarios column can change
Sub CaptureStartState()
    Dim ws As Worksheet, c As Long, lastCol As Long, key As String, mode As String
    Dim sheetName As String, sh As Worksheet, tgt As Range, cs() As String
    Dim r0 As Long, n As Long, r As Long

    Set mStart = CreateObject("Scripting.Dictionary")
    On Error Resume Next
    Set ws = ThisWorkbook.Worksheets(SCEN_SHEET)
    On Error GoTo 0
    If ws Is Nothing Then Exit Sub
    cs = Split(CURVE_COLS, ":")

    lastCol = ws.Cells(2, ws.Columns.Count).End(xlToLeft).Column
    For c = 3 To lastCol
        ParseHeader ws, c, sheetName, mode, key
        Set sh = Nothing
        On Error Resume Next
        Set sh = ThisWorkbook.Worksheets(sheetName)
        On Error GoTo 0
        If Not sh Is Nothing And key <> "" Then
            If Left$(mode, 6) = "curve " Then
                If FindCurveBlock(sh, Trim$(Mid$(mode, 7)), r0, n) Then
                    For r = r0 To r0 + n - 1
                        RememberStart sh.Range(cs(0) & r)
                        RememberStart sh.Range(cs(1) & r)
                    Next r
                End If
            Else
                Set tgt = Nothing
                If mode = "cells" Then
                    On Error Resume Next
                    Set tgt = ThisWorkbook.Names(key).RefersToRange
                    If tgt Is Nothing Then Set tgt = sh.Range(key)
                    On Error GoTo 0
                Else
                    Set tgt = FindTarget(sh, key)
                End If
                If Not tgt Is Nothing Then RememberStart tgt.Cells(1, 1).MergeArea.Cells(1, 1)
            End If
        End If
    Next c
End Sub

Private Sub RememberStart(c As Range)
    Dim k As String
    k = c.Worksheet.Name & "!" & c.Address(0, 0)
    If Not mStart.Exists(k) Then mStart(k) = c.Formula
End Sub

' Puts every recorded cell back exactly as it was when the batch started
Sub RestoreStartState()
    Dim k As Variant, p As Long, ev As Boolean
    If mStart Is Nothing Then Exit Sub
    ev = Application.EnableEvents
    Application.EnableEvents = False
    For Each k In mStart.Keys
        p = InStrRev(k, "!")
        ThisWorkbook.Worksheets(Left$(k, p - 1)).Range(Mid$(k, p + 1)).Formula = mStart(k)
    Next k
    Application.EnableEvents = ev
End Sub

' Label for the audit log: what the base came from
Function BaseLabel() As String
    On Error Resume Next
    BaseLabel = ThisWorkbook.Names("loaded_preset").RefersToRange.Text
    On Error GoTo 0
    If BaseLabel = "" Then BaseLabel = "(manual base)"
End Function

' Audit tag: a Scenarios target is "scenario" if changed from the base, else "base"
Function ScenarioTag(ByVal k As String, c As Range, ByVal src As String) As String
    ScenarioTag = src
    If mStart Is Nothing Then Exit Function
    If mStart.Exists(k) Then
        If CStr(mStart(k)) <> CStr(c.Formula) Then ScenarioTag = "scenario" Else ScenarioTag = "base"
    End If
End Function


' =====================================================================
'  PART 3 - OPTIONAL audit tags, inside SnapshotOverrides
' =====================================================================
'  1) In the label-override loop, just BEFORE the line
'         ws.Cells(nr, 1).Resize(1, 11).Value = Array(stamp, ...
'     add:
'         src = ScenarioTag(k, c, src)
'
'  2) In the curve loop, just AFTER the line
'         If src = "manual" Then src = SourceOf(sh.Name & "!" & tCell.Address(0, 0), tCell)
'     add:
'         src = ScenarioTag(kk, cur, src)
'         If src <> "scenario" Then src = ScenarioTag(sh.Name & "!" & tCell.Address(0, 0), tCell, src)


' =====================================================================
'  PART 4 - RunBatch (Automation module). Type without the leading '
' =====================================================================
'
' --- 4a. right after the  rwaNextOffset = ...  line,
'         BEFORE  ' Iterate through batch
'
'    Dim useScen As Boolean
'    useScen = UseScenarios()
'    If useScen Then
'        If Not ValidateScenarios(fromReq, toReq) Then Exit Sub
'        CaptureStartState
'    End If
'
' --- 4b. FIRST lines inside the loop, right after  For i = fromReq To toReq
'
'        If useScen Then
'            RestoreStartState
'            If Not ApplyScenarioRow(i) Then RestoreStartState: Exit Sub
'        End If
'
' --- 4c. right AFTER the line ending  .value = Now   (optional note)
'
'        With Range("BatchResultsStart").Offset(-10, (i - 1 - (fromReq - 1)) * 2)
'            .ClearComments
'            If useScen Then .AddComment "Scenario: " & ScenarioLabel(i)
'        End With
'
' --- 4d. right AFTER  Call PriceCVA   (optional, needs the log sheet)
'
'        SnapshotOverrides i, BaseLabel(), _
'            BatchSheet.Range("BatchStart").Offset(i, 1).Value & " | " & ScenarioLabel(i)
'
' --- 4e. right AFTER the main loop's  Next i   (restore your base)
'
'    If useScen Then RestoreStartState
'
' =====================================================================
