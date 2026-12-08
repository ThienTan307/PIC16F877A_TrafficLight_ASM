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
## 🔀 Firmware Algorithm Flowchart

<img width="892" height="772" alt="image" src="https://github.com/user-attachments/assets/8a1b06d5-8ee0-4f25-adec-9e26fff5a569" />


The firmware splits execution into two concurrent paths to maintain flicker-free 7-segment multiplexing alongside deterministic 1-second timing:

- **Main Program (`MAIN`):** Configures I/O ports (`PORTA–PORTD`) and `PORTB` internal pull-ups, sets **Timer0** (`Prescaler 1:64`, preload `TMR0 = 100` for a `10 ms` tick at `4 MHz`), enables interrupts (`T0IE`, `RBIE`, `GIE`), and steps through the 4-phase traffic cycle (`12s/10s → 2s/2s → 10s/12s → 2s/2s`). Inside each phase, `Delay_1s` continuously scans the four 7-segment digits via dual `74HC595` shift registers while polling `RunFlag` and waiting for `Co1s == 1` before decrementing the BCD display digits and phase counter (`Count`).
- **Interrupt Service Routine (`ISR` — Vector `0x0004`):** Saves `W` and `STATUS` context on entry, services both interrupt sources, and exits via `RETFIE`:
  - **External Interrupt (`RBIF`):** Captures button state changes on `RB4/RB5`, clears `RBIF`, temporarily masks `RBIE`, and starts a `20 ms` debounce window.
  - **Internal Timer0 Interrupt (`T0IF`):** Clears `T0IF`, reloads `TMR0 = 100` (`10 ms`), accumulates `100` ticks to assert `Co1s = 1` every `1.00 s` when `RunFlag == 1`, and completes the `20 ms` two-edge debounce filter to toggle `RunFlag` upon button release before re-enabling `RBIE`.
## 🖼️ Hardware & Prototype Gallery

### 1. Schematic Diagram (Proteus 8)
<img width="1367" height="891" alt="image" src="https://github.com/user-attachments/assets/0b9ca0a5-dd91-4a8e-a1a5-dc6aa2d2ca1c" />

### 2. PCB Copper Layout
<img width="1310" height="850" alt="image" src="https://github.com/user-attachments/assets/a38d0e45-7ac7-422b-8339-e689f789e4c8" />


### 3. 3D Board Visualization
<img width="1313" height="847" alt="image" src="https://github.com/user-attachments/assets/24edf98c-ce17-4333-8cf5-22bc4240376a" />

### 4. Fabricated PCB — Top Side (Components & Jumpers)
<img width="2568" height="1926" alt="image" src="https://github.com/user-attachments/assets/afbc151e-8fd6-4494-a93d-60c171be49fd" />

### 5. Fabricated PCB — Bottom Side (Copper Traces & Soldering)
<img width="2560" height="1916" alt="image" src="https://github.com/user-attachments/assets/6c1e18df-7fb7-428e-99f6-b3e488abd204" />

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
