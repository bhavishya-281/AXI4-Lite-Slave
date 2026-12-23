# AXI4-Lite Slave Register Peripheral

A compact five-channel AMBA AXI4-Lite-style register peripheral reconstructed from the CV specification with AI assistance in December 2026. This is a new reference implementation, not a recovered original project.

## Features
- Independent AW and W capture; either channel may arrive first.
- One outstanding write and one outstanding read; independent channels.
- Stable BVALID/BRESP and RVALID/RDATA/RRESP while stalled.
- Four byte write strobes; status is read-only; unmapped or unaligned addresses return SLVERR.
- 32-bit control, status and two scratch registers.

| Byte address | Register | Access |
|---|---|---|
| 0x00 | CONTROL | R/W |
| 0x04 | STATUS | Read-only |
| 0x08 | SCRATCH0 | R/W |
| 0x0C | SCRATCH1 | R/W |

## Directory structure
- `rtl/axi_lite_regs.sv` – RTL
- `testbench/tb_axi_lite_regs.sv` – self-checking directed testbench
- `simulation/run.sh` – Icarus runner
- `docs/architecture.md` – interface and test plan

Run with Icarus Verilog (SystemVerilog enabled):
```sh
bash simulation/run.sh
```
For Vivado simulation, use `tb_axi_lite_regs` as simulation top.

**Verification status:** RTL and testbench written; no simulation, synthesis, formal proof or AXI protocol checker run here. This is an educational implementation, not a formally certified AMBA IP block. AWPROT and ARPROT are not exposed; no protection policy is modeled.
