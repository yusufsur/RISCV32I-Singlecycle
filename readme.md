# RISC-V Single-Cycle Processor (RV32I)

This repository contains a Single-Cycle RISC-V Processor compliant with the **RV32I** Base Integer Instruction Set.

## Overview

-   **Architecture**: Single-Cycle Harvard Architecture (separate Instruction and Data Memory).
-   **ISA**: RV32I (Base Integer, 32-bit).
-   **Features**:
    -   Full integer instruction set support (ALU, Load/Store, Branch/Jump).
    -   Parameterized memory initialization.
    -   Dedicated Load/Store unit (`ls_memunit`) for memory width handling (Byte, Half, Word).

## Directory Structure

-   `rtl/`: Contains the synthesizer source code.
    -   `riscv_singlecycle.sv`: Top-level module.
    -   `control_unit.sv`: Main decoder and control signal generator.
    -   `ALU.sv`: Arithmetic Logic Unit.
    -   `register_file.sv`: 32x32-bit Register File (x0 hardwired to 0).
    -   `instruction_memory.sv` / `data_memory.sv`: Memory models.
    -   `ls_memunit.sv`: Handles byte/half-word extraction and sign-extension.
    -   `PCounter.sv`: Program Counter logic.
-   `tb/`: Testbench files

## Top-Level Interface (`riscv_singlecycle`)

| Port | Direction | Description |
| :--- | :--- | :--- |
| `clk_i` | Input | System Clock |
| `rstn_i` | Input | Active-Low Asynchronous Reset |
| `data_o` | Output | Data read from memory (debug/monitoring) |
| `update_o` | Output | Retire signal (High when an instruction completes) |
| `pc_o` | Output | Value of the retired Program Counter |
| `instr_o` | Output | The retired instruction word |
| `reg_addr_o` | Output | Destination register address |
| `reg_data_o` | Output | Data written to the destination register |
| `mem_addr_o` | Output | Data Memory address being accessed |
| `mem_data_o` | Output | Data written to Data Memory |
| `mem_wrt_o` | Output | Data Memory write enable |

## Supported Instructions

The control unit supports the standard RV32I opcode map:
-   **R-Type**: `ADD`, `SUB`, `SLL`, `SLT`, `SLTU`, `XOR`, `SRL`, `SRA`, `OR`, `AND`
-   **I-Type**: `JALR`, `LB`, `LH`, `LW`, `LBU`, `LHU`, `ADDI`, `SLTI`, `SLTIU`, `XORI`, `ORI`, `ANDI`, `SLLI`, `SRLI`, `SRAI`
-   **S-Type**: `SB`, `SH`, `SW`
-   **B-Type**: `BEQ`, `BNE`, `BLT`, `BGE`, `BLTU`, `BGEU`
-   **U-Type**: `LUI`, `AUIPC`
-   **J-Type**: `JAL`

## Configuration

The top module allows specifying initialization files for memories:
```systemverilog
module riscv_singlecycle #(
    parameter DMemInitFile  = "dmem.mem",
    parameter IMemInitFile  = "imem.mem"
) ...
```
These files should contain the initial hex values for Data and Instruction memories, respectively.
