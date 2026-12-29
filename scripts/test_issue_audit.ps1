# Positive checks against known workloads, plus negative tests using private copies.
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest
$root = Split-Path $PSScriptRoot -Parent
$original = Join-Path $root 'results'
$audit = Join-Path $PSScriptRoot 'analyze_issue.ps1'
$scratch = Join-Path $root ('build/issue-audit-test-' + [guid]::NewGuid().ToString('N'))
$traceDirectory = Join-Path $scratch 'traces'
New-Item -ItemType Directory -Path $traceDirectory -Force | Out-Null
$metricsPath = Join-Path $scratch 'metrics.csv'
$summaryPath = Join-Path $scratch 'summary.csv'

function Check([bool]$Condition, [string]$Message) {
    if (-not $Condition) { throw $Message }
}
function Expect-Failure([string]$Expected) {
    $caught = $null
    try { & $audit -ResultsDirectory $scratch -Program D11 -Mode A }
    catch { $caught = $_.Exception.Message }
    Check ($null -ne $caught -and $caught -like "*$Expected*") "Expected failure containing '$Expected', got '$caught'"
    Write-Host "PASS: rejected $Expected"
}

$cases = @(Import-Csv (Join-Path $original 'metrics.csv') | Where-Object {
    ($_.program -eq 'D11' -and $_.mode -in @('A','B')) -or ($_.program -eq 'B04' -and $_.mode -eq 'B')
})
$cases | Export-Csv -LiteralPath $metricsPath -NoTypeInformation
foreach ($case in $cases) {
    $file = "$($case.program)-$($case.mode).csv"
    Copy-Item -LiteralPath (Join-Path $original "traces/$file") -Destination $traceDirectory
}
& $audit -ResultsDirectory $scratch -OutputCsv $summaryPath
$summary = @(Import-Csv -LiteralPath $summaryPath)
$a = $summary | Where-Object { $_.Program -eq 'D11' -and $_.Mode -eq 'A' }
$b = $summary | Where-Object { $_.Program -eq 'D11' -and $_.Mode -eq 'B' }
$loop = $summary | Where-Object { $_.Program -eq 'B04' }
Check ($summary.Count -eq 3) 'Expected three configurations'
Check ([int]$a.CompletionOvertakes -eq 0 -and [int]$b.CompletionOvertakes -eq 2) 'D11 A/B completion policy mismatch'
Check ([int]$b.FullWidthCycles -eq 3 -and [double]$b.IssueSlotUsePct -eq 23.08) 'D11 slot usage mismatch'
Check ([int]$loop.UnretiredIssued -eq 63 -and [double]$loop.UsefulSlotUsePct -eq 25.04) 'B04 speculative issue mismatch'
Write-Host 'PASS: known D11 and B04 calculations'

$tracePath = Join-Path $traceDirectory 'D11-A.csv'
$sourcePath = Join-Path $original 'traces/D11-A.csv'
$trace = @(Import-Csv -LiteralPath $tracePath)
$trace[2].issue2 = '99'
$trace | Export-Csv -LiteralPath $tracePath -NoTypeInformation
Expect-Failure 'issue exceeds configured width'

Copy-Item -LiteralPath $sourcePath -Destination $tracePath -Force
$trace = @(Import-Csv -LiteralPath $tracePath)
$trace[3].done0 = '2' # Force a younger instruction to complete ahead of I1.
$trace[7].done1 = '0' # Remove its authentic completion so it is not duplicated.
$trace | Export-Csv -LiteralPath $tracePath -NoTypeInformation
Expect-Failure 'in-order completion violation'

Copy-Item -LiteralPath $sourcePath -Destination $tracePath -Force
$changed = @(Import-Csv -LiteralPath $metricsPath)
($changed | Where-Object { $_.program -eq 'D11' -and $_.mode -eq 'A' }).committed = '7'
$changed | Export-Csv -LiteralPath $metricsPath -NoTypeInformation
Expect-Failure 'committed differs from metrics.csv'

Write-Host "PASS: all issue-audit tests. Test copies are in ignored build/ ($scratch)."
