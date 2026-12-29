# Issue and completion audit (M2 / M4)

This extension is a Windows-native, offline evaluation tool for the dual-issue processor. It reads the recorded cycle-level events and independently recomputes summary metrics. It makes **no RTL changes** and does not replace functional simulation or golden-model checking.

## Run

From the project root in PowerShell:

```powershell
.\scripts\analyze_issue.ps1
.\scripts\analyze_issue.ps1 -Program D11 -Mode B -Timeline
.\scripts\analyze_issue.ps1 -Program 'B0*' -Mode '*'
.\scripts\test_issue_audit.ps1
```

Use `-OutputCsv .\issue-summary.csv` to export the full analysis. To inspect freshly generated focused simulations instead of the bundled traces, use `-ResultsDirectory .\build\focused` after running the existing focused regression. The random regressions have aggregate metrics but no saved cycle traces, so they are intentionally excluded. No additional installation is needed in PowerShell.

## What is measured

| Metric | Meaning |
|---|---|
| Empty / single / dual / triple / quad issue cycles | Histogram of nonzero dynamic IDs in the four issue columns |
| Full-width cycles | Cycles that issue exactly the configured instruction width: 1, 2, or 4 |
| Issue slot use | Issued instructions / (cycles × width), including instructions later discarded |
| Useful slot use | Committed instructions / (cycles × width), equivalent to IPC / width |
| Unretired issued | Issued dynamic IDs that never commit, e.g. discarded speculative work |
| Completion overtakes | Number of completion events whose ID is lower than the highest ID completed in a strictly earlier cycle; not a count of all inverted pairs |

The audit rejects nonconsecutive cycles, lane-width violations, duplicate issue/completion events, completion without an earlier issue, retirement without an earlier completion, and incorrect order for the selected policy. Issue must be in order for S/A/B; completion must be in order for S/A; retirement must be in order for every core. It also checks recorded branch recovery, stalls, unit busy fractions, commits, IPC and CPI against metrics.csv. Unit busy fractions describe occupied unit cycles, **not** how many instructions were issued.

## Demonstration from saved traces

| Case | Mode | Cycles | Issued | Committed | Full-width cycles | Issue use | Useful use |
|---|---|---:|---:|---:|---:|---:|---:|
| D11 | A | 13 | 6 | 6 | 3 | 23.08% | 23.08% |
| D11 | B | 13 | 6 | 6 | 3 | 23.08% | 23.08% |
| B04 | B | 641 | 384 | 321 | 128 | 29.95% | 25.04% |

In D11, Mode B issues I1 and I2 together in cycle 3. I2 completes at cycle 4 while I1 completes at cycle 8. Both retire together at cycle 9. Mode A reports their completions in order. Mode B records two completion overtakes, versus zero for A, although both cases need 13 total cycles. This is a concrete example of why out-of-order completion alone does not guarantee higher throughput.

In B04, 384 issued instructions occupy 384 of 1,282 possible issue slots, but only 321 commit. The 63 unretired issues help explain the gap between activity and useful progress. These are trace-based metrics at the same simulated clock period, not measured physical FPGA frequency or energy.

## Contribution and review

The extension supports Yousef Mostafa's assigned M2 and M4 milestones. The implementation and initial test harness were assisted by OpenAI Codex. Before submission, the student should reproduce the audit, inspect the D11 and B04 traces, and record their own review, tests, or changes truthfully. Do not imply that the complete existing processor or the assisted extension was independently written by one team member.
