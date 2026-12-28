# APB4-Compatible Register Interface
Synthesizable SystemVerilog register peripheral with four 32-bit registers, independent setup/access phases, configurable wait states, byte-lane writes and invalid-address error responses. This is a clean, independently reconstructed implementation of the APB project described in the ECE portfolio.

## Block diagram

```mermaid
flowchart LR
  A[APB master] --> B[Setup capture]
  B --> C[Wait-state controller]
  B --> D[Address / byte-lane decode]
  C --> E[Completion]
  D --> F[Four 32-bit registers]
  F --> G[Read data / error]
  E --> G
  G --> A
```

## Register map
| Byte offset | Register | Reset | Access |
|---|---|---|---|
| 0x00 | REG0 | 0x0 | R/W |
| 0x04 | REG1 | 0x0 | R/W |
| 0x08 | REG2 | 0x0 | R/W |
| 0x0C | REG3 | 0x0 | R/W |

Unaligned or out-of-range offsets return PSLVERR on the completing access; invalid writes do not modify registers. PSTRB controls individual byte lanes. PPROT is exposed but is not used for access control. The 8-bit PADDR is a local byte offset.

## Transaction
1. SETUP: master asserts PSEL, leaves PENABLE low, and provides control/address/write data.
2. ACCESS: master raises PENABLE and holds controls stable until PREADY.
3. Complete at a rising PCLK edge with PSEL, PENABLE and PREADY high; writes occur only on this edge. PSLVERR qualifies invalid accesses on that cycle. A subsequent transfer starts with PENABLE low.
4. PRESETn asynchronously clears all four registers.

## Simulation and synthesis
Install Icarus Verilog and optionally Yosys. From repository root:
```sh
make test
make synth
gtkwave build/apb4.vcd
```
ModelSim/Questa: run `do sim.do` in the transcript. The self-checking testbench covers reset, reads/writes, partial and zero-byte strobes, misaligned/out-of-range addresses, back-to-back transactions, 200 pseudo-random accesses against a scoreboard, and configured 0/2 wait cycles.

FPGA integration: instantiate the peripheral under an APB master/interconnect, constrain the real PCLK to the board oscillator and map physical I/O only after choosing the target board. Spartan-6 requires a supported toolflow (e.g. Xilinx ISE); no board-specific bitstream, timing closure or hardware validation is claimed.

## Interview discussion
Explain SETUP versus ACCESS, synchronous completion, wait states, byte strobes, missed/invalid addresses, the scoreboard and the difference between RTL simulation and hardware timing validation.

See [RESULTS.md](RESULTS.md) for the recorded verification checks.
