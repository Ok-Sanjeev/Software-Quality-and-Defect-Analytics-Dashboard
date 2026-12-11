# build_workbook.ps1 - Generates Software_Quality_Analytics.xlsx with multi-sheet data & Excel formulas
$ErrorActionPreference = "Stop"

$baseDir = Split-Path -Parent $PSScriptRoot
$outXlsx = Join-Path $PSScriptRoot "Software_Quality_Analytics.xlsx"
$tmpDir = Join-Path $env:TEMP ("xlsx_build_" + [guid]::NewGuid().ToString("N"))
New-Item -ItemType Directory -Path "$tmpDir\_rels", "$tmpDir\xl\_rels", "$tmpDir\xl\worksheets" -Force | Out-Null

function Escape-Xml([string]$s) {
    if ($null -eq $s) { return "" }
    return $s.Replace("&", "&amp;").Replace("<", "&lt;").Replace(">", "&gt;").Replace('"', "&quot;")
}

function Col-Letter([int]$idx) {
    $res = ""
    while ($idx -gt 0) {
        $idx--
        $res = [char](65 + ($idx % 26)) + $res
        $idx = [math]::Floor($idx / 26)
    }
    return $res
}

function Build-SheetXml([array]$rows) {
    $sb = New-Object System.Text.StringBuilder
    [void]$sb.Append('<?xml version="1.0" encoding="UTF-8" standalone="yes"?>')
    [void]$sb.Append('<worksheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main"><sheetData>')
    for ($r = 0; $r -lt $rows.Count; $r++) {
        $rowNum = $r + 1
        [void]$sb.Append("<row r=`"$rowNum`">")
        $cols = $rows[$r]
        for ($c = 0; $c -lt $cols.Count; $c++) {
            $ref = (Col-Letter ($c + 1)) + $rowNum
            $val = [string]$cols[$c]
            if ($val.StartsWith("=")) {
                $f = Escape-Xml ($val.Substring(1))
                [void]$sb.Append("<c r=`"$ref`"><f>$f</f></c>")
            } elseif ($val -match '^-?\d+(\.\d+)?$') {
                [void]$sb.Append("<c r=`"$ref`"><v>$val</v></c>")
            } else {
                $esc = Escape-Xml $val
                [void]$sb.Append("<c r=`"$ref`" t=`"inlineStr`"><is><t>$esc</t></is></c>")
            }
        }
        [void]$sb.Append("</row>")
    }
    [void]$sb.Append('</sheetData></worksheet>')
    return $sb.ToString()
}

$execRows = Import-Csv (Join-Path $baseDir "data\processed\test_executions_clean.csv")
$defRows  = Import-Csv (Join-Path $baseDir "data\processed\defects_clean.csv")

# Sheet 1: KPI_Summary (using Excel COUNTIFS / AVERAGEIFS / SUM formulas)
$kpiData = @(
    @("Software Quality & Defect Analytics - Executive KPI Summary", "", "", "", "", "", ""),
    @("Sprint", "Total Executed", "Passed", "Failed", "Pass Rate (%)", "Defects Logged", "Avg MTTR (hrs)")
)
for ($s = 1; $s -le 6; $s++) {
    $r = $s + 2
    $sp = "Sprint $s"
    $kpiData += ,@($sp,
        "=COUNTIF(Test_Executions!B:B, A$r)",
        "=COUNTIFS(Test_Executions!B:B, A$r, Test_Executions!G:G, `"Pass`")",
        "=COUNTIFS(Test_Executions!B:B, A$r, Test_Executions!G:G, `"Fail`")",
        "=IF(B$r=0, 0, ROUND(100*C$r/B$r, 2))",
        "=COUNTIF(Defects!B:B, A$r)",
        "=IFERROR(ROUND(AVERAGEIF(Defects!B:B, A$r, Defects!H:H), 2), 0)"
    )
}
$kpiData += ,@("Overall Total / Avg", "=SUM(B3:B8)", "=SUM(C3:C8)", "=SUM(D3:D8)", "=ROUND(100*C9/B9, 2)", "=SUM(F3:F8)", "=ROUND(AVERAGE(G3:G8), 2)")

# Sheet 2: Test_Executions
$execHeader = @("execution_id", "sprint", "test_case_id", "module", "environment", "execution_date", "status", "duration_sec", "defect_id")
$execSheet = @($execHeader)
foreach ($row in $execRows) {
    $execSheet += ,@($row.execution_id, $row.sprint, $row.test_case_id, $row.module, $row.environment, $row.execution_date, $row.status, $row.duration_sec, $row.defect_id)
}

# Sheet 3: Defects
$defHeader = @("defect_id", "sprint_found", "module", "severity", "resolution_status", "reported_date", "resolved_date", "resolution_hours", "escaped_to_uat")
$defSheet = @($defHeader)
foreach ($row in $defRows) {
    $defSheet += ,@($row.defect_id, $row.sprint_found, $row.module, $row.severity, $row.resolution_status, $row.reported_date, $row.resolved_date, $row.resolution_hours, $row.escaped_to_uat)
}

# Sheet 4: Reconciliation_Checks
$recSheet = @(@("Execution ID", "Sprint", "Status", "Defect ID", "Reconciliation Check"))
for ($i = 0; $i -lt $execRows.Count; $i++) {
    $rIdx = $i + 2
    $recSheet += ,@(
        "=Test_Executions!A$rIdx",
        "=Test_Executions!B$rIdx",
        "=Test_Executions!G$rIdx",
        "=Test_Executions!I$rIdx",
        "=IF(AND(C$rIdx=`"Fail`", D$rIdx=`"`"), `"MISSING_DEFECT_LINK`", `"OK`")"
    )
}

Set-Content "$tmpDir\xl\worksheets\sheet1.xml" (Build-SheetXml $kpiData) -Encoding UTF8
Set-Content "$tmpDir\xl\worksheets\sheet2.xml" (Build-SheetXml $execSheet) -Encoding UTF8
Set-Content "$tmpDir\xl\worksheets\sheet3.xml" (Build-SheetXml $defSheet) -Encoding UTF8
Set-Content "$tmpDir\xl\worksheets\sheet4.xml" (Build-SheetXml $recSheet) -Encoding UTF8

[System.IO.File]::WriteAllText("$tmpDir\[Content_Types].xml", @'
<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">
  <Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>
  <Default Extension="xml" ContentType="application/xml"/>
  <Override PartName="/xl/workbook.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.sheet.main+xml"/>
  <Override PartName="/xl/worksheets/sheet1.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml"/>
  <Override PartName="/xl/worksheets/sheet2.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml"/>
  <Override PartName="/xl/worksheets/sheet3.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml"/>
  <Override PartName="/xl/worksheets/sheet4.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml"/>
</Types>
'@)

[System.IO.File]::WriteAllText("$tmpDir\_rels\.rels", @'
<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
  <Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="xl/workbook.xml"/>
</Relationships>
'@)

[System.IO.File]::WriteAllText("$tmpDir\xl\workbook.xml", @'
<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<workbook xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships">
  <sheets>
    <sheet name="KPI_Summary" sheetId="1" r:id="rId1"/>
    <sheet name="Test_Executions" sheetId="2" r:id="rId2"/>
    <sheet name="Defects" sheetId="3" r:id="rId3"/>
    <sheet name="Reconciliation_Checks" sheetId="4" r:id="rId4"/>
  </sheets>
</workbook>
'@)

[System.IO.File]::WriteAllText("$tmpDir\xl\_rels\workbook.xml.rels", @'
<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
  <Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet" Target="worksheets/sheet1.xml"/>
  <Relationship Id="rId2" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet" Target="worksheets/sheet2.xml"/>
  <Relationship Id="rId3" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet" Target="worksheets/sheet3.xml"/>
  <Relationship Id="rId4" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet" Target="worksheets/sheet4.xml"/>
</Relationships>
'@)

if (Test-Path $outXlsx) { Remove-Item $outXlsx -Force }
Add-Type -AssemblyName System.IO.Compression.FileSystem
[System.IO.Compression.ZipFile]::CreateFromDirectory($tmpDir, $outXlsx)
Remove-Item $tmpDir -Recurse -Force
Write-Host "Generated Excel workbook: $outXlsx"
