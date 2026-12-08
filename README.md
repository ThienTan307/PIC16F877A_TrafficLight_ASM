<div align="center">

# 🚦 Bare-Metal Traffic Light Controller (PIC16F877A)

**Deterministic Two-Way Traffic Signal & Dual 7-Segment Countdown System in Pure PIC-AS Assembly**

![MCU](https://img.shields.io/badge/MCU-PIC16F877A-00599C?style=for-the-badge&logo=microchip&logoColor=white)
![Language](https://img.shields.io/badge/Language-PIC--AS%20Assembly-E34F26?style=for-the-badge)
![EDA](https://img.shields.io/badge/EDA-Proteus%208%20%7C%20MPLAB%20X-2EA44F?style=for-the-badge)
![Hardware](https://img.shields.io/badge/Hardware-Custom%20Etched%20PCB-8A2BE2?style=for-the-badge)

</div>

---

## 📌 Overview

A standalone, bare-metal two-way traffic light controller with dual 2-digit countdown displays, written entirely in **PIC16F877A Assembly (`PIC-AS`)** without external libraries. The system combines a **Timer1 hardware timebase**, **PortB Interrupt-on-Change (`RBIE`)**, **two-edge non-blocking button debouncing**, and **74HC595 serial-to-parallel LED multiplexing**, validated from Proteus simulation to a custom-etched physical PCB.

### ✨ Key Engineering Highlights
- **Exact 1-Second Hardware Timebase (`Timer1` ISR):** Preloaded with `0xD8F0` at `4 MHz` ($T_{cy} = 1\,\mu\text{s}$) to generate an exact `10 ms` tick (`100 ticks = 1.00 s`), preventing time drift during 7-segment display scanning.
- **Interrupt-Driven Two-Edge Debouncing (`RBIE` + `Timer1`):** Uses a 4-state FSM (`IDLE` → `PRESS_DEBOUNCE` → `WAIT_RELEASE` → `RELEASE_DEBOUNCE`) with `20 ms` filtering so actions trigger cleanly **upon button release** without freezing LED multiplexing.
- **Pin-Efficient 4-Digit Multiplexing:** Drives two `3261BS` common-anode 2-digit displays via dual `74HC595` shift registers (`U2`, `U3`) and four `2SC1815` NPN digit-select transistors (`Q1–Q4`).

---

## 🖼️ Hardware & PCB Gallery

### 1. Simulation & PCB Design (Proteus 8)

| Schematic Capture (`12s` Red / `10s` Green) | PCB Copper Layout & Jumper Routing | 3D Board Visualization |
| :---: | :---: | :---: |
| <img src="LINK_ANH_SCHEMATIC" width="100%"/> | <img src="LINK_ANH_PCB_LAYOUT" width="100%"/> | <img src="LINK_ANH_PCB_3D" width="100%"/> |

### 2. Fabricated Hardware Prototype (DIY Etched PCB)

| Top Layer (Component Placement & Jumpers) | Bottom Layer (Etched Copper Traces & Soldering) |
| :---: | :---: |
| <img src="LINK_ANH_MACH_THAT_TOP" width="100%"/> | <img src="LINK_ANH_MACH_THAT_BOT" width="100%"/> |

---

## 🔌 System Architecture & Hardware Pinout

```text
+-----------------------------------------------------------------------------+
|                        PIC16F877A HARDWARE PINOUT MAP                       |
+-------------------+-----------------------+---------------------------------+
| PIC16F877A Pin    | Target Component      | Function / Signal               |
+-------------------+-----------------------+---------------------------------+
| RA0 - RA3         | Q1-Q4 (2SC1815 + 1k)  | 7-Seg Digit Select (COM1-COM4)  |
| RB0               | U2, U3 Pin 11 (SH_CP) | 74HC595 Shift Register Clock    |
| RB1 / RB3         | U2 / U3 Pin 14 (DS)   | Serial Data (Left / Right 7Seg) |
| RB2               | U2, U3 Pin 12 (ST_CP) | 74HC595 Storage Latch Clock     |
| RB4 / RB5         | External Buttons      | Interrupt-on-Change (RBIE)      |
| RC0 - RC2         | D1, D3, D2 (+ 330R)   | Left Lane: Red, Yellow, Green   |
| RC3 - RC5         | D4, D5, D6 (+ 330R)   | Right Lane: Red, Yellow, Green  |
| RD0 / RD1         | START / STOP (+ 10k)  | Active-Low Manual Controls      |
| MCLR (Pin 1)      | RESET (+ 10k Pull-up) | Hardware Master Reset           |
| OSC1 / OSC2       | 4 MHz Crystal + 22pF  | System Clock (Tcy = 1 us)       |
+-------------------+-----------------------+---------------------------------+
```

---

## ⏱️ Traffic Signal State Machine (24s Cycle)

| Phase | Left Lane (`RC0–RC2`) | Right Lane (`RC3–RC5`) | `PORTC` Binary | Duration |
| :---: | :--- | :--- | :---: | :---: |
| **State 1** | 🔴 Red (`12s → 03s`) | 🟢 Green (`10s → 01s`) | `0b00100001` | `10 s` |
| **State 2** | 🔴 Red (`02s → 01s`) | 🟡 Yellow (`02s → 01s`) | `0b00010001` | `2 s` |
| **State 3** | 🟢 Green (`10s → 01s`) | 🔴 Red (`12s → 03s`) | `0b00001100` | `10 s` |
| **State 4** | 🟡 Yellow (`02s → 01s`) | 🔴 Red (`02s → 01s`) | `0b00001010` | `2 s` |

---

## 📂 Repository Structure

```text
├── main.s                                           # Doxygen-documented PIC-AS Assembly firmware
├── Laptrinh_dengiaothong_Pic_phinal - Copy.pdsprj   # Proteus 8 schematic, PCB layout & 3D model
└── README.md                                        # Project documentation
```

---

## 🛠️ Build & Simulation

1. **Assemble Firmware:** Open `main.s` in **MPLAB X IDE** (`PIC16F877A`, **`PIC-AS`** toolchain) and build to generate the `.hex` file.
2. **Run Simulation:** Open the `.pdsprj` file in **Proteus 8**, load the `.hex` binary into `U1` (`4 MHz`), run simulation, and press **`START`** (`RD0`) or toggle **`RB4`** to begin.

---

## 👤 Author

**Võ Trần Thiên Tân** — Class `24TDH1`  
Control Engineering & Automation, Faculty of Electrical Engineering  
Da Nang University of Science and Technology (DUT)
