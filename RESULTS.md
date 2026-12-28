# Verification results

Recorded in Icarus Verilog 12.0 and Yosys 0.72 (YoWASP build).

| Configuration | Checked transfers | Result |
|---|---:|---|
| WAIT_STATES=0 | 224 | PASS |
| WAIT_STATES=2 | 224 | PASS |

Generic Yosys synthesis completed and the final check reported zero problems. Yosys reported the small register bank was mapped to registers. No FPGA device-specific timing or bitstream was evaluated.

`make test` regenerates the waveform and verification log; `make synth` regenerates the generic synthesis netlist.
