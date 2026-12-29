# Running the processor in AMD Vivado XSim

This is a behavioral simulation. No board, device constraint, Python interpreter or FPGA bitstream is needed. The bundled results are from Icarus and Verilator. The Vivado launcher has not been run on the original laptop.

1. Extract the ZIP to a short writable directory such as C:\ECE447. Open the directory that contains vivado.cmd.
2. Open a Vivado-configured Windows Command Prompt. Alternatively, in Command Prompt run `call "YOUR_VIVADO_INSTALLATION\settings64.bat"` with the actual installed path. Check `where xvlog`, `where xelab` and `where xsim`.
3. In the extracted directory, run `vivado.cmd D11 C`. The launcher compiles the processor and testbench and copies the expected image into the simulation directory. The default mode opens the GUI.
4. Select core_tb in Scopes. Add clk, init_en, cycles, issue0, issue1, complete0, complete1, retire0, retire1, dest0, dest1, unit_busy, flush, halted and fault to Wave. Use unsigned decimal for IDs. Restart if needed and choose Run All. Keep the window open at finish.
5. Zoom around 8180–8310 ns for D11. The first 8180 ns initialize the core. The additional 304 ns after HALT check the final state. In the console expect `PASS 13 6 3 0 0 0 3 1 0 0 8 0` for D11 C. The numbers are cycles, commits, data stalls, resource stalls, branch stalls, redirects, INT0–INT3 busy cycles, FP busy cycles and LSU busy cycles. GUI closure alone does not prove success.
6. To run without the GUI use `vivado.cmd D11 C batch`. Inspect build/xsim-D11-C/simulation.log and cycles.csv. Compare against results/traces/D11-C.csv and results/metrics.csv.

| Command | Capture | Expected |
|---|---|---|
| vivado.cmd D02 S | Scalar result and PASS | 8 cycles, 4 commits, one store of 14 |
| vivado.cmd B01 A | Both issue lanes and busy mask | 12 cycles and 13 commits |
| vivado.cmd D11 A | First two completions | IDs 1 and 2 together in cycle 8 |
| vivado.cmd D11 B | Early completion with in-order issue | ID 2 completes at cycle 4 before ID 1 |
| vivado.cmd D11 C | Independent younger issue | ID 4 issues at cycle 4 before ID 3 |
| vivado.cmd B02 C | Physical destination and source tags | Distinct tags for the two writes to R7 |
| vivado.cmd D08 C | Redirect, retire IDs, fault | ID 1 retires at cycle 5, wrong-path IDs 2 and 3 never commit |

Send back the Vivado version, console PASS or first error, cycles.csv and screenshots labeled with case, policy and cycle range. For a failure include xvlog.log, xelab.log and the simulator log. No need to share the simulator cache.

**Manual fallback** — In the prepared build/xsim-D11-C directory, use `xvlog -sv -i ../../rtl -i ../../tb -d POLICY=3 ../../rtl/superscalar.v ../../tb/core_tb.sv` then `xelab -debug typical work.core_tb -s ece447_core` and `xsim ece447_core -gui`. The working folder must contain D11.hex copied as case.hex. B01 and B02 also need `-d SHORT=1`.

See [AMD Vivado UG900 simulator command options](https://docs.amd.com/r/en-US/ug900-vivado-logic-simulation/xelab-xvhdl-and-xvlog-xsim-Command-Options).
