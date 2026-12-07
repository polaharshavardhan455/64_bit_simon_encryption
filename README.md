# Design and Verification of an Iterative SIMON 64/128 Lightweight Encryption Core (Verilog HDL)

![HDL](https://img.shields.io/badge/HDL-Verilog-blue)
![Simulator](https://img.shields.io/badge/Simulator-Icarus%20Verilog-green)
![Status](https://img.shields.io/badge/Status-In%20Development-orange)
![License](https://img.shields.io/badge/License-MIT-lightgrey)

A compact, low-power hardware implementation of the **SIMON 64/128** block cipher, built for resource-constrained **IoT devices** such as tiny sensors, smart-home nodes and other edge devices.

---

## Table of Contents
1. [Abstract](#abstract)
2. [Why SIMON?](#why-simon)
3. [Existing vs. Proposed Model](#existing-vs-proposed-model)
4. [SIMON 64/128 Parameters](#simon-64128-parameters)
5. [Architecture](#architecture)
6. [Design Modules](#design-modules)
7. [Repository Structure](#repository-structure)
8. [Software Used](#software-used)
9. [How to Simulate](#how-to-simulate)
10. [Verification and Test Vector](#verification-and-test-vector)
11. [Project Status](#project-status)
12. [Applications](#applications)
13. [Future Work](#future-work)
14. [Team and Guide](#team-and-guide)
15. [References](#references)
16. [License](#license)

---

## Abstract
This project presents the design and verification of an **iterative SIMON 64/128 lightweight encryption core** using Verilog HDL. It provides low-area, low-power data security for IoT devices where power and chip-area budgets are very tight and heavy ciphers like AES are costly to implement.

SIMON 64/128 works on a 64-bit block with a 128-bit key, using 32-bit half-words (n = 32), four key words (m = 4) and 44 rounds. Each round uses only **left circular shifts, bitwise AND, bitwise XOR and round-key mixing**, followed by a swap of the two 32-bit halves, which makes it very simple to build in hardware.

Instead of 44 separate round circuits, **one round block is built and reused over 44 clock cycles**, saving chip area in exchange for a 44-cycle latency per block.

The design is split into a round function, a key schedule, a control unit and a top-level module, and is verified using a simulation testbench and waveform analysis.

## Why SIMON?
- Uses only simple logic (rotate, AND, XOR), with no S-boxes and no column mixing.
- Very small gate count and low switching power.
- Designed by the NSA as a hardware-friendly lightweight cipher family.
- Well suited to battery-powered, low-cost devices.

## Existing vs. Proposed Model

| Aspect | Existing systems | Proposed model |
|---|---|---|
| Software cipher on MCU | Slower, higher energy use | Dedicated hardware core |
| AES in hardware | S-boxes and mix-columns increase area and power | Only rotate, AND and XOR |
| Fully unrolled SIMON | 44 separate round circuits, large area | **1 round block reused for 44 cycles** |
| Trade-off | Fast but big, or small but slow | Small area, 44-cycle latency per block |

## SIMON 64/128 Parameters

| Parameter | Value |
|---|---|
| Block size (2n) | 64 bits |
| Half-word size (n) | 32 bits |
| Key size (mn) | 128 bits |
| Key words (m) | 4 |
| Rounds (T) | 44 |
| Rotation constants | 1, 8, 2 |
| Z sequence | z3 |
| Latency | 44 clock cycles per block |

**Round function** (for round key `k`, state `(x, y)`):

```
f(x)  = (ROL(x,1) & ROL(x,8)) ^ ROL(x,2)
x'    = y ^ f(x) ^ k
y'    = x            // swap of the two halves
```

**Key schedule** (m = 4, c = 0xFFFFFFFC):

```
k[i+4] = c ^ z3[i mod 62] ^ k[i] ^ (k[i+3] >>> 3) ^ (k[i+3] >>> 4) ^ (k[i+1] >>> 1)
```

where `>>>` is a right rotation and the first four round keys `k0..k3` come directly from the 128-bit key.

## Architecture

```
            +-----------------------------------------------+
 key[127:0] |   +-----------------+      round key (32b)     |
 ---------> |   | simon_key_sched |-------------+            |
            |   +-----------------+             |            |
            |            ^                      v            |
 plaintext  |            |              +--------------+     |   ciphertext
 ---------> |   +----------------+      | simon_round  |     | ------------->
 [63:0]     |   | simon_control  |----->| (1 round,    |     |   [63:0]
 start ---> |   | counter 0..43  | load | combinational|     |
            |   | done flag      | step +------+-------+     |   done
            |   +----------------+             |             | ------------->
            |                      state regs (L, R) <-------+
            +-----------------------------------------------+
                               simon_top
```

Each clock cycle the state registers `(L, R)` are updated with the output of the single round block. After 44 cycles, `done` is asserted and the ciphertext is valid.

## Design Modules

| File | Description |
|---|---|
| `src/simon_round.v` | Single round logic: rotations by 1, 8 and 2, AND, XOR, round-key mixing and L/R swap |
| `src/simon_key_schedule.v` | Generates the 32-bit round key for each round |
| `src/simon_control.v` | Round counter (0 to 43), load/step control and `done` flag |
| `src/simon_top.v` | Top-level module connecting everything |
| `tb/tb_simon_top.v` | Testbench using the published SIMON 64/128 test vector |

## Repository Structure

```
simon-64-128-core/
├── src/                    # RTL design files
│   ├── simon_round.v
│   ├── simon_key_schedule.v
│   ├── simon_control.v
│   └── simon_top.v
├── tb/                     # Testbench
│   └── tb_simon_top.v
├── docs/                   # Report, block diagrams, waveform screenshots
├── sim/                    # Simulation output (VCD files are git-ignored)
├── .gitignore
├── LICENSE
└── README.md
```

## Software Used
- **Verilog HDL**: design language
- **Icarus Verilog / EDA Playground**: simulation
- **GTKWave**: waveform viewer
- **VS Code**: code editor
- **Testbench**: self-checking simulation

## How to Simulate

**Using Icarus Verilog and GTKWave (local):**

```bash
# compile
iverilog -o sim/simon_tb src/simon_round.v src/simon_key_schedule.v \
         src/simon_control.v src/simon_top.v tb/tb_simon_top.v

# run
vvp sim/simon_tb

# view waveforms
gtkwave sim/simon_tb.vcd
```

**Using EDA Playground:** paste the `src/` files and `tb/tb_simon_top.v`, select *Icarus Verilog* and run.

## Verification and Test Vector

The testbench uses the published SIMON 64/128 test vector from the SIMON and SPECK specification paper:

| Item | Value |
|---|---|
| Key (k3 k2 k1 k0) | `1b1a1918 13121110 0b0a0908 03020100` |
| Plaintext (x, y) | `656b696c 20646e75` |
| Expected ciphertext | `44c8fc20 b9dfa07a` |

The testbench prints **PASS** or **FAIL** and dumps a VCD file for waveform inspection (`round_cnt`, `L`, `R`, `round_key`, `done`).

## Project Status

- [x] Project definition and architecture
- [x] Round function (`simon_round.v`)
- [x] Testbench skeleton with test vector
- [ ] Key schedule (`simon_key_schedule.v`)
- [ ] Control unit (`simon_control.v`)
- [ ] Top module (`simon_top.v`)
- [ ] Simulation passes the test vector
- [ ] Waveform screenshots added to `docs/`
- [ ] (Optional) Synthesis area/power estimate

## Applications
- Secure sensor nodes
- Smart-home devices
- Wearables and other embedded IoT systems
- Low-power edge nodes

## Future Work
- Synthesis for FPGA or ASIC and area/power reporting
- Decryption support and encrypt/decrypt mode select
- Block cipher modes (CBC, CTR) on top of the core
- Comparison with fully unrolled SIMON and AES cores

## Team and Guide

| Role | Name |
|---|---|
| Project Guide | _<Guide name>_ |
| Team members | _<Name 1>, <Name 2>, <Name 3>_ |
| Institution | _<College / Department>_ |

## References
1. R. Beaulieu et al., *The SIMON and SPECK Families of Lightweight Block Ciphers*, IACR Cryptology ePrint Archive, 2013/404.
2. NSA, *Simon and Speck* specification and test vectors.

## License
Released under the [MIT License](LICENSE).
# 64_bit_simon_encryption
