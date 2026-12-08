<img width="1367" height="891" alt="image" src="https://github.com/user-attachments/assets/1d53ca80-3a46-47ae-a9fb-f918986bcf05" /><div align="center">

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

### Simulation & PCB Design (Proteus 8)

| Schematic | PCB Layout | 3D View |
| :---: | :---: | :---: |
| [<img width="1367" height="891" alt="image" src="https://github.com/user-attachments/assets/2cf924ec-7881-40e2-a693-347ced319e72" />] | [Dán ảnh PCB Layout vào đây] | [Dán ảnh PCB 3D vào đây] |

### Fabricated Hardware (Etched PCB)

| Top Side (Components & Jumpers) | Bottom Side (Copper Traces & Solder) |
| :---: | :---: |
| [Dán ảnh mặt trên mạch thật vào đây] | [Dán ảnh mặt dưới mạch thật vào đây] |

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
