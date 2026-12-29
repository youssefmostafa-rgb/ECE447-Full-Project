[CmdletBinding()]
param(
    [string]$Program = '*',
    [string]$Mode = '*',
    [string]$ResultsDirectory = (Join-Path $PSScriptRoot '../results'),
    [string]$OutputCsv,
    [switch]$Timeline
)

$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest

function Require([bool]$Condition, [string]$Message) {
    if (-not $Condition) { throw $Message }
}

function Get-Width([string]$Label) {
    if ($Label -eq 'S') { return 1 }
    if ($Label -match '^C4x-ren[01]$') { return 4 }
    if ($Label -match '^(A|B|C|Cwin\d+|C2x-ren[01])$') { return 2 }
    throw "Unknown configuration: $Label"
}

function Analyze-Trace($Metric) {
    $label = "$($Metric.program)-$($Metric.mode)"
    $width = Get-Width $Metric.mode
    $rows = @(Import-Csv -LiteralPath (Join-Path $ResultsDirectory "traces/$label.csv"))
    $cycles = $rows.Count
    Require ($cycles -gt 0) "$label does not contain cycle rows"
    $issued = @{}; $completed = @{}; $committed = @{}
    $histogram = @(0, 0, 0, 0, 0)
    $busyCycles = @(0, 0, 0, 0, 0, 0)
    $lastIssue = 0; $lastCommit = 0; $maxDone = 0
    $overtakes = 0; $flushes = 0; $recovery = 0
    $branch = 0; $data = 0; $resource = 0

    for ($index = 0; $index -lt $cycles; $index++) {
        $row = $rows[$index]
        $cycle = $index + 1
        Require ([int]$row.cycle -eq $cycle) "$label : non-consecutive cycle at row $cycle"
        $events = @{}
        foreach ($stage in @('issue', 'done', 'commit')) {
            $ids = @()
            for ($lane = 0; $lane -lt 4; $lane++) {
                $id = [int]$row."$stage$lane"
                Require ($id -ge 0) "$label cycle $cycle : negative $stage ID"
                if ($id -ne 0) {
                    Require ($lane -lt $width) "$label cycle $cycle : $stage exceeds configured width"
                    $ids += $id
                }
            }
            $events[$stage] = $ids
        }
        $histogram[$events.issue.Count]++
        foreach ($id in $events.issue) {
            Require (-not $issued.ContainsKey($id)) "$label cycle $cycle : repeated issue of I$id"
            if ($Metric.mode -in @('S', 'A', 'B')) {
                Require ($id -gt $lastIssue) "$label cycle $cycle : in-order issue violation at I$id"
            }
            $issued[$id] = $cycle
            $lastIssue = $id
        }
        # Compare with previous cycles only: simultaneous completions are not overtakes.
        foreach ($id in $events.done) {
            Require ($issued.ContainsKey($id) -and [int]$issued[$id] -lt $cycle) "$label cycle $cycle : I$id completed without earlier issue"
            Require (-not $completed.ContainsKey($id)) "$label cycle $cycle : repeated completion of I$id"
            if ($id -lt $maxDone) { $overtakes++ }
            $completed[$id] = $cycle
        }
        foreach ($id in $events.done) { $maxDone = [Math]::Max($maxDone, $id) }
        foreach ($id in $events.commit) {
            Require ($completed.ContainsKey($id) -and [int]$completed[$id] -lt $cycle) "$label cycle $cycle : I$id committed without earlier completion"
            Require ($id -gt $lastCommit) "$label cycle $cycle : retirement order violation at I$id"
            $committed[$id] = $cycle
            $lastCommit = $id
        }
        $mask = [int]$row.busy
        Require ($mask -ge 0 -and $mask -lt 64) "$label cycle $cycle : invalid six-bit busy mask"
        for ($unit = 0; $unit -lt 6; $unit++) {
            if ($mask -band (1 -shl $unit)) { $busyCycles[$unit]++ }
        }
        foreach ($signal in @('flush', 'data_wait', 'resource_wait')) {
            Require ([int]$row.$signal -in @(0, 1)) "$label cycle $cycle : invalid $signal flag"
        }
        # Match the testbench's mutually exclusive stall accounting.
        if ([int]$row.flush) { $flushes++; if ($width -gt 1) { $recovery = 3 } }
        if ($recovery -gt 0) {
            Require ($events.issue.Count -eq 0) "$label cycle $cycle : issued during branch recovery"
            $branch++; $recovery--
        } elseif ([int]$row.data_wait) { $data++ }
        elseif ([int]$row.resource_wait) { $resource++ }
        if ([int]$row.flush -and $width -eq 1) { $recovery = 2 }

        if ($Timeline) {
            Write-Host ('{0,4}  {1,-18} {2,-18} {3,-18}' -f $cycle, ($events.issue -join ','), ($events.done -join ','), ($events.commit -join ','))
        }
    }
    if ($Metric.mode -in @('S', 'A')) {
        Require ($overtakes -eq 0) "$label : in-order completion violation"
    }
    $checks = @{cycles=$cycles; committed=$committed.Count; branch_flushes=$flushes; branch_stalls=$branch; data_stalls=$data; resource_stalls=$resource}
    foreach ($key in $checks.Keys) {
        Require ([int]$Metric.$key -eq $checks[$key]) "$label : $key differs from metrics.csv"
    }
    $units = @('int0','int1','int2','int3','fp','lsu')
    for ($unit = 0; $unit -lt 6; $unit++) {
        Require ([Math]::Abs([double]$Metric.($units[$unit]) - $busyCycles[$unit]/$cycles) -le 0.000051) "$label : $($units[$unit]) busy utilization differs from metrics.csv"
    }
    Require ($committed.Count -gt 0) "$label : no committed instructions"
    Require ([Math]::Abs([double]$Metric.IPC - $committed.Count/$cycles) -le 0.000051) "$label : IPC differs from metrics.csv"
    Require ([Math]::Abs([double]$Metric.CPI - $cycles/$committed.Count) -le 0.000051) "$label : CPI differs from metrics.csv"
    [pscustomobject]@{
        Program=$Metric.program; Mode=$Metric.mode; Width=$width; Cycles=$cycles
        Issued=$issued.Count; Committed=$committed.Count; UnretiredIssued=($issued.Count-$committed.Count)
        EmptyCycles=$histogram[0]; SingleIssueCycles=$histogram[1]; DualIssueCycles=$histogram[2]
        TripleIssueCycles=$histogram[3]; QuadIssueCycles=$histogram[4]; FullWidthCycles=$histogram[$width]
        IssueSlotUsePct=[Math]::Round(100*$issued.Count/($width*$cycles), 2)
        UsefulSlotUsePct=[Math]::Round(100*$committed.Count/($width*$cycles), 2)
        CompletionOvertakes=$overtakes; IPC=[Math]::Round($committed.Count/$cycles, 4)
    }
}

$metrics = @(Import-Csv -LiteralPath (Join-Path $ResultsDirectory 'metrics.csv'))
# The full regression stores metrics but not per-cycle traces for R00-R11.
$selected = @($metrics | Where-Object { $_.program -notmatch '^R\d+$' -and $_.program -like $Program -and $_.mode -like $Mode })
Require ($selected.Count -gt 0) 'No saved trace configurations match the requested filters.'
Require (-not $Timeline -or $selected.Count -eq 1) 'Timeline requires exactly one program and mode.'
if ($Timeline) { Write-Host 'Cycle  Issue IDs          Done IDs           Commit IDs' }
$summary = @(foreach ($metric in $selected) { Analyze-Trace $metric })
$summary | Format-Table Program,Mode,Cycles,Issued,Committed,FullWidthCycles,IssueSlotUsePct,UsefulSlotUsePct,CompletionOvertakes -AutoSize | Out-Host
if ($OutputCsv) { $summary | Export-Csv -LiteralPath $OutputCsv -NoTypeInformation }
Write-Host "PASS: $($summary.Count) saved trace configurations audited; no simulator was run."
