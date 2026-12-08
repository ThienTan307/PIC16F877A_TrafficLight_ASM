<div align="center">

# 🚦 PIC16F877A Traffic Light Controller

**Two-Way Traffic Signal & Dual 7-Segment Countdown in Pure PIC-AS Assembly**

<kbd>MCU: PIC16F877A (4 MHz)</kbd> &nbsp;
<kbd>Language: PIC-AS Assembly</kbd> &nbsp;
<kbd>EDA: Proteus 8 & MPLAB X</kbd> &nbsp;
<kbd>PCB: Single-Layer DIY Etched</kbd>

</div>

---

## ✨ Core Features

- **Timer1 Hardware Timebase:** `10 ms` interrupt tick (`0xD8F0` preload at `4 MHz`), `100 ticks = 1.00 s` exact countdown.
- **Two-Edge Interrupt Debouncing:** `RBIE` (`RB4/RB5`) + `Timer1` (`20 ms` filter) triggers strictly **on button release** without freezing LED scanning.
- **74HC595 Multiplexing:** Drives 4 common-anode 7-segment digits (`3261BS`) using 2 shift registers and 4 NPN transistors (`2SC1815`).

---

## 🖼️ Hardware & Prototype Gallery

### 1. Schematic Diagram (Proteus 8)

<img width="1367" height="891" alt="image" src="https://github.com/user-attachments/assets/0b9ca0a5-dd91-4a8e-a1a5-dc6aa2d2ca1c" />

### 2. PCB Copper Layout
DAN_ANH_PCB_LAYOUT_VAO_DAY

### 3. 3D Board Visualization
DAN_ANH_PCB_3D_VAO_DAY

### 4. Fabricated PCB — Top Side (Components & Jumpers)
DAN_ANH_MACH_THAT_MAT_TREN_VAO_DAY

### 5. Fabricated PCB — Bottom Side (Copper Traces & Soldering)
DAN_ANH_MACH_THAT_MAT_DUOI_VAO_DAY

---

## 🔌 Hardware Pinout

| Pin | Connected To | Function |
| :--- | :--- | :--- |
| `RA0 – RA3` | `Q1 – Q4` (`2SC1815`) | 7-Segment Digit Select (`COM1–COM4`) |
| `RB0` | `74HC595` Pin 11 (`SH_CP`) | Shift Register Clock |
| `RB1`, `RB3` | `74HC595` Pin 14 (`DS`) | Serial Data (Left / Right Display) |
| `RB2` | `74HC595` Pin 12 (`ST_CP`) | Latch Clock |
| `RB4`, `RB5` | Pushbuttons (Internal Pull-up) | Interrupt Control (`RBIE`) |
| `RC0 – RC2` | `D1, D3, D2` (`330Ω`) | Left Lane: Red, Yellow, Green |
| `RC3 – RC5` | `D4, D5, D6` (`330Ω`) | Right Lane: Red, Yellow, Green |
| `RD0`, `RD1` | `START` / `STOP` (`10kΩ`) | Manual Run / Pause |
| `MCLR` | `RESET` (`10kΩ`) | Master Hardware Reset |

---

## ⏱️ Signal Timing (24s Cycle)

| State | Left Lane (`RC0–2`) | Right Lane (`RC3–5`) | Duration |
| :---: | :--- | :--- | :---: |
| **1** | 🔴 Red (`12s → 03s`) | 🟢 Green (`10s → 01s`) | `10s` |
| **2** | 🔴 Red (`02s → 01s`) | 🟡 Yellow (`02s → 01s`) | `2s` |
| **3** | 🟢 Green (`10s → 01s`) | 🔴 Red (`12s → 03s`) | `10s` |
| **4** | 🟡 Yellow (`02s → 01s`) | 🔴 Red (`02s → 01s`) | `2s` |

---

## 📂 Files & Quick Start

```text
├── main.s                                           # Doxygen-documented PIC-AS Assembly code
├── Laptrinh_dengiaothong_Pic_phinal - Copy.pdsprj   # Proteus 8 schematic & PCB project
└── README.md
```

1. **Build:** Compile `main.s` in **MPLAB X IDE** (`PIC16F877A`, `PIC-AS` toolchain) to generate the `.hex` file.
2. **Run:** Load `.hex` into `U1` (`4 MHz`) in **Proteus 8**, start simulation, and press `START` (`RD0`) or `RB4`.

---

## 👤 Author

**Võ Trần Thiên Tân** — Class `24TDH1`, Faculty of Electrical Engineering, Da Nang University of Science and Technology (DUT)
