# Online simulation

## Full regression on EDA Playground

The five groups reproduce all 154 local configurations on [EDA Playground](https://www.edaplayground.com/). Use SystemVerilog/Verilog, Icarus Verilog 12.0 and `-Wall -g2012`. Paste `suite/design.sv` in the design pane once. Run each of the five testbench files separately in the testbench pane.

| Testbench | Programs | Configurations |
|---|---|---:|
| suite/SHEET.sv | Two course sheet programs, window sizes and renaming controls | 16 |
| suite/LOOPS.sv | Bubble sort and array versions, including window sizes | 24 |
| suite/DIRECTED.sv | D01–D13, including the D13 window sweep | 54 |
| suite/UNIT.sv | U01–U03 | 12 |
| suite/RANDOM.sv | R00–R11 | 48 |

Each batch resets the core before each workload and compares retirement fields, 304 state words and 12 counters. The interpreter supplies the architectural reference. Counter expectations come from the local regression. The single-program waveforms below are focused replays of cases in this suite.

Rebuild from the project root with `python scripts/playground.py` and then `python scripts/online_suite.py`. After capturing new logs and screenshots, verify the group evidence in the full project with `python scripts/online_suite.py --verify`. The log for each group is stored as `docs/evidence/EDA-GROUP.txt` alongside its PNG.

## Individual EDA Playground runs

Open [EDA Playground](https://www.edaplayground.com/) and sign in. Start a new playground with SystemVerilog/Verilog and Icarus Verilog 12.0. Use the compile options `-Wall -g2012`. No libraries or external data files are required.

1. Choose a folder under `eda/`, for example `eda/D11/`. Paste `testbench.sv` into the testbench pane and `design.sv` into the design pane.
2. Click Run. Read the result at the end of the Log pane. Running does not require saving or publishing a playground.
3. For D11 expect the scalar core to take 16 cycles and modes A, B and C to take 13 each. Each should retire six instructions. Under policy C, ID 2 finishes at cycle 4 and retires at cycle 9. Zero is an empty instruction slot.
4. Repeat using both files of each case. B01 and B02 use the one-cycle sheet timing. B03–B06 print the final eight cycles and compare retired PCs throughout. D02 is a short scalar example that checks 8 cycles, 4 commits, HALT, fault and the stored value.

| Test | Scalar cycles | A | B | C | Committed |
|---|---:|---:|---:|---:|---:|
| B01 mixed operations | 17 | 12 | 12 | 12 | 13 |
| B02 register reuse | 13 | 11 | 11 | 10 | 9 |
| B03 bubble-sort pass | 106 | 109 | 109 | 105 | 77 |
| B04 plain array | 515 | 641 | 641 | 577 | 321 |
| B05 array ×2 | 323 | 385 | 385 | 353 | 257 |
| B06 array ×4 | 259 | 289 | 289 | 289 | 225 |
| D08 redirect | 9 | 10 | 10 | 10 | 3 |
| D11 long multiply | 16 | 13 | 13 | 13 | 6 |
| D02 forwarding | 8 | — | — | — | 4 |

## Waveforms and other replays

The single-file `.v` versions use top `test` and SystemVerilog 2012. For [RTL Studio](https://rtlstudio.dev/) place the two pane files in the design and testbench editors and rename `module test;` to `module tb;` to match the default top. Use Quick Run and open the waveform. In Surfer press Space, type `scope_add tb` and press Enter. Display the two issue, done and retire lanes, destination tags, flush and clock. IDs are hexadecimal in the capture and decimal in the log. The RTL Studio captures cover B01, B02, D08 and D11.

Paste `D02.v` as a single file in [Coddy Verilog Playground](https://coddy.tech/playground/verilog). Click Run and switch between Output and Waveform. The clock during preload is different in the compact benches. Compare active cycles.

After changing the assembly, RTL or measurements, run the main regression first, then `python scripts/playground.py` from the project root. Regeneration does not update screenshots. Capture new runs and compare their logs before citing the updated results.
