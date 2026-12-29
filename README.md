# ECE447 | Dual-issue superscalar processor

Run the **processor** from this folder. Windows users with Vivado can follow [VIVADO.md](VIVADO.md) with no WSL or Python dependency for the supplied XSim cases. The complete handoff includes the report and presentation under docs/. The standalone code ZIP omits team information and submission documents.

## Online replay

Start with [the EDA Playground instructions](playground/README.md). Five batch files reproduce all 154 configurations on EDA Playground. The nine standalone exercises cover the six benchmarks, D08 and D11 on all four cores, plus scalar D02. The examples include their input and expected data. They run independently of the local file system.

## Run locally

From Windows PowerShell on the prepared laptop, use these commands after extracting the ZIP.

```powershell
.\run.cmd --all
.\run.cmd --case D11 --waves
.\waves.cmd D11-C
```

On Ubuntu use `bash run.sh --all`, `bash run.sh --case D11 --waves` and `bash scripts/demo.sh D11-C`. Dependencies are Bash, Python 3.9 or later, Icarus Verilog with vvp, and GTKWave for viewing. With a standard install these tools can be on PATH. The Dell also supports the verified local Ubuntu tools under ~/.local/share/ece447-tools. On this machine the programs used Icarus 12.0, GTKWave 3.3.116 and Verilator 5.020.

The default regression regenerates the image files and results. It checks 154 simulations, including 12 deterministic random programs across four configurations. A mismatch, missing program, malformed input or timeout fails the run. Focused runs go into build/focused/. Additional Verilator cross-checks can be run separately after a full run with `python3 scripts/crosscheck.py` on Linux with Verilator 5, make and a C++ compiler.

## Implementation map

| Milestone | Code | Evidence |
|---|---|---|
| 1 | rtl/scalar.v, rtl/isa.vh, rtl/fp.vh, scripts/isa.py | S traces, D02 store of 14, D03 load-use bubble, report pp. 2–3 |
| 2 | rtl/superscalar.v with POLICY 1 or 2 | B01, B02 and D11 traces and VCDs for A and B |
| 3 | POLICY 3, RAT, physical values, ready and free bits, ROB and window | tb/check_rob.svh, B02 rename switches, D08 recovery and D11 bypass |
| 4 | tb/core_tb.sv, scripts/regress.py and scripts/crosscheck.py | results/metrics.csv, results/verilator.txt, full handoff report and slides |

S is the five-stage baseline. A issues and completes in order. B issues in order and completes out of order. C issues and completes out of order with renaming. All commit in program order. The main design has two integer lanes, one floating-point unit and one LSU. B02 also exercises a separate four-wide configuration. Cwin4 and Cwin16 change only the scheduler search depth from its usual eight oldest ROB entries.

## Reading the evidence

- B01 and B02 follow questions 1 and 2 on page 1 of the Superscalar & VLIW Sheet. HALT is appended. B03 follows lecture 4 slide 21 and runs one bubble-sort pass. B04–B06 perform the same 64 updates. D01–D13 are directed tests, U01–U03 add coverage and R00–R11 are generated from seeds 0–11.
- Each image is hexadecimal, one 32-bit word per line. The first word counts expected retirements. Next come 512 instruction words, 256 initial data words, 48 initial registers, 256 final data words, 48 final registers, then tuples of PC, destination, value and byte address. No-write destinations use 63. Unused register tags in traces use 127.
- In results/traces, zero IDs indicate empty slots. PC is a word index starting at zero. Each nonzero issue ID identifies a dynamic instruction. Unit IDs 0–3 indicate integers, 4 FP and 5 memory. Busy is a six-bit mask. Columns a, b and d hold issue-time operand and result tags. The dependency CSVs record reaching RAW definitions and false dependencies.
- Raw VCD time includes the preload offset. The matching -demo files begin at processor cycle zero and stop after the last active cycle. The GTKWave launcher prefers the latest focused trace. A full run also produces aggregate CPI, IPC, speedup, stall and utilization values for random programs.
- The scalar and superscalar modules are Verilog. The testbench uses SystemVerilog. Both cores passed Verilator RTL lint. Yosys processed the scalar front end but timed out elaborating the superscalar core locally. No FPGA synthesis, timing closure or XSim run is claimed. The simplified floating-point format and conservative branch and memory policies are documented in the report.

## Additional checks

Run `python3 scripts/check_fp.py` under Linux with Icarus to compare 8,192 finite arithmetic operations against exact integer arithmetic. In the full package run `python3 scripts/check_browser.py` to compare the saved online logs with the benchmark counters and traces. Use `python3 scripts/online_suite.py --verify` for the five complete regression logs. Both checks use saved evidence offline.

For M2/M4, the [issue and completion audit](docs/Issue-Audit.md) measures issue-slot usage, speculative work and completion overtakes, and validates the saved trace counters without requiring Python, WSL or a simulator. Run `./scripts/analyze_issue.ps1` in PowerShell, or `./scripts/analyze_issue.ps1 -Program D11 -Mode B -Timeline` for a focused demonstration. Run `./scripts/test_issue_audit.ps1` for the auditor's positive and negative tests.

## Submission and academic integrity

The full package contains scripts/publication.py and scripts/slides.py to rebuild the report and presentation on Windows with Calibri, Cambria, ReportLab, Pillow and python-pptx. Update team.csv only with verified details. Page 21 lists assigned responsibilities. The Git history identifies AI-generated work. Team members must review, understand, test and document their own contributions. Preserve the repository history separately. See docs/Review.md for the demo and verification checklist.

Course sources are I. Qamar’s Fall 2026 ECE447 project specification, Superscalar & VLIW Sheet and SuperScalar CPUs slides. OpenAI Codex assisted with the plan, implementation, verification, measurements and documentation.
