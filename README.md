# Programmable Protocol Emulator ASIC & Compiler Toolchain (IHP 130nm CMOS5L)

## 1. Architecture Overview
Designed for the **Jane Street x Tiny Tapeout Protocol Emulator ASIC Competition**, this project implements a deterministic, 16-bit programmable pin-banging processor (`tt_um_protocol_emu`) within an 8x4 tile budget (~1.0 mm²).

- **Post-Fabrication Reprogrammability:** Features a built-in SPI slave program loader (`ui_in[7:5]`) writing into a 64x16-bit instruction memory (`imem`), enabling completely new communication protocols to be loaded after silicon fabrication.
- **Cycle-Accurate Execution:** Includes a 12-bit hardware delay counter (`WAIT_CYC`), conditional pin polling (`WAIT_PIN`), and cycle-accurate tri-state bidirectional control (`uio_oe`) essential for open-drain protocols like I2C.
- **ASIC-Safe Reset:** All state registers and instruction memory deterministically reset to `0` on active-low `rst_n`.

## 2. Custom 16-Bit Instruction Set (ISA)
| Opcode | Mnemonic | Description |
| :--- | :--- | :--- |
| `0x0` | `NOP` | No operation (1 clock cycle) |
| `0x1` | `SET_OUT val` | Drive 8-bit output pins (`uo_out` / `uio_out`) |
| `0x2` | `SET_DIR mask` | Configure bidirectional pin directions (`uio_oe`: 1=Out, 0=In) |
| `0x3` | `WAIT_CYC n` | Hardware-accurate stall for `n` clock cycles |
| `0x4` | `WAIT_PIN cond` | Conditional stall until target input pin matches state |
| `0x5` | `JMP addr` | Zero-overhead jump to instruction address |

## 3. Python Compiler Toolchain (`emu_asm.py`) & Verification
The included Python assembler compiles human-readable protocol scripts into 16-bit machine code bitstreams (`.hex`).
- **Verified Protocols:** Includes pre-compiled bitstreams for **UART (8N1)** (`uart_8n1_program.hex`), **SPI Mode 0** (`spi_mode0_program.hex`), and **I2C Master** (`i2c_master_program.hex`).
- **AI-Assisted Design Note:** AI tools were utilized to accelerate ISA verification, boundary-case analysis for tri-state bus contention, and automated test vector generation.
