# Demonstration and review

The lecture handouts and specification stay outside the distributed code. Never include identifying course materials, full Moodle downloads or local tool folders in the friend handoff.

## 15-minute oral demo

| Time | Present | Evidence |
|---|---|---|
| 0–2 min | Design goal, custom ISA and five-stage baseline | Report pages 3–5, D02 and D03 |
| 2–5 min | Two-wide design, hazards and register mapping | Slides 3–4, Q2 tag trace |
| 5–6 min | How the model and testbench detect errors | D08 and tb/check_rob.svh |
| 6–10 min | Run D11, show the VCD and explain online traces | Slides 6–11 and commands in the README |
| 10–13 min | Compare workload cycles, unrolling and window sizes | Metrics and slides 12–15 |
| 13–15 min | Explain the design trade-off and limitations | Slide 16, then Q&A |

**Omar Ahmed** is assigned M1 and M3. Review the ISA and hazard handling, track R7 through I2 and I4 in B02, and explain when the old tag becomes free. Test a scalar input change and a wrong-path recovery case.

**Yousef Mostafa** is assigned M2 and M4. Review the A/B completion rules, distinguish busy cycles from operations and explain why more issue capacity can lose on the plain loop. Reproduce the metrics and rehearse the demo.

Each person should also explain the other milestones. Record actual edits and review notes under the correct author and retain the AI disclosure. Only claim work actually performed.

## Evidence for questions

Use slides 17–19 as backup material after the 15-minute presentation. The EDA Playground screenshots on report pages 22–24 show all 154 configurations. Page 25 shows the full D11 session, and page 14 pairs its detailed output with the waveform. Pages 11–16 show the selected demonstrations. Do not add their case counts to the 154.

## Specific questions to practice

- Why does R0 accept writes? Both sheet programs require it. A missing register is encoded as 63.
- What prevents a speculative store from corrupting memory? Its address and data stay in the ROB until ordered retirement. A redirect discards all younger entries.
- Why does the two-way Q2 run stay at ten cycles after renaming? The earlier start of I4 changes the schedule but the last commit stays at cycle ten. In the four-wide run the earlier I4 shortens the final chain by a cycle.
- Can the model prove real clock speedup? It counts simulated cycles at equal periods. It does not establish post-route frequency.
- How do you change a test? Edit programs/D02.asm, run the focused regression, and inspect build/focused/traces. The independent hand check requires a store of 14 for the original D02. Use a new filename for variations.
