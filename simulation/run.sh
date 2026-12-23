#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
command -v iverilog >/dev/null || { echo "Install Icarus Verilog first." >&2; exit 127; }
mkdir -p build
iverilog -g2012 -Wall -s tb_axi_lite_regs -o build/tb_axi_lite_regs.vvp rtl/axi_lite_regs.sv testbench/tb_axi_lite_regs.sv
(cd build && vvp tb_axi_lite_regs.vvp)
