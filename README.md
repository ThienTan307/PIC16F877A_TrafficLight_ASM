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

- **Timer0 Hardware Timebase:** `10 ms` interrupt tick (`TMR0 = 100` preload with `1:64` prescaler at `4 MHz`), accumulating `100` ticks (`Loop1Sec`) for an exact `1.00 s` countdown.
- **250 ms Blinking Yellow Phase:** Timer0 ISR toggles the active yellow signal (`RC1` / `RC4`) every `25` ticks (`250 ms`) during transition states (`RunFlag` bits 1 & 2).
- **74HC595 Multiplexing & Debounced Polling:** Drives 4 common-anode 7-segment digits (`3261BS`) via two shift registers (`RB0–RB3`) and 4 NPN transistors (`2SC1815` on `RA0–RA3`), while polling `START`/`STOP` (`RD0`/`RD1`) with software debouncing (`Delay_10ms`) without freezing display refresh.

---
## 🔀 Firmware Algorithm MAIN Flowchart

<img width="1171" height="752" alt="MAIN Flowchart" src="https://github.com/user-attachments/assets/5fbf8fe5-97c0-4256-b82d-436be3b42604" />

The `MAIN` routine runs a continuous 24-second, 4-phase traffic cycle synchronized by **Timer0** interrupts:

- **Initialization (`Begin`):** Configures digital I/O (`ADCON1 = 0x06`, `TRISA–TRISD`), sets `OPTION_REG` (`0b00000101`) with a **1:64 Prescaler**, preloads **`TMR0 = 100`** (`10 ms` tick at `4 MHz`), and enables Timer0 and global interrupts (`TMR0IE`, `GIE`).
- **4-Phase Traffic Cycle:**
  - **Phase 1:** Left **RED** (`12s`) – Right **GREEN** (`10s`), sets `Count = 10`.
  - **Phase 2:** Left **RED** (`2s`) – Right **YELLOW** (`2s`, blinking `250 ms`), sets `Count = 2`.
  - **Phase 3:** Left **GREEN** (`10s`) – Right **RED** (`12s`), sets `Count = 10`.
  - **Phase 4:** Left **YELLOW** (`2s`, blinking `250 ms`) – Right **RED** (`2s`), sets `Count = 2`.
- **1-Second Hold & Countdown Loop:** Within each phase, `Delay_1s` loads `Loop1Sec = 100` and continuously scans the 7-segment displays and pushbuttons (`Quet_Led_Va_Nut`) until the ISR decrements `Loop1Sec` to `0`, then decrements both digit counters and `Count`. Once `Count == 0` is **True (`Đúng`)**, execution advances to the next phase and wraps from **Phase 4** back to **Phase 1**.

---
## ⚡ Interrupt Service Routine (`NGẮT` — Vector `0x0004`)

<!-- Thay đường link src bên dưới bằng ảnh lưu đồ NGẮT mới cập nhật của bạn -->
<img width="2394" height="1728" alt="ISR Flowchart" src="https://github.com/user-attachments/assets/904504e3-04d1-448a-9807-df0d763ef1e8" />

The Interrupt Service Routine (`ISR`) maintains the `10 ms` timebase and yellow blink timing independently of the display multiplexing loop:

- **Context Saving (`Ngắt 0x0004`):** Saves the `W` and `STATUS` registers immediately upon entering interrupt vector `0x0004`.
- **Timer0 Overflow Check (`TMR0IF == 1 ?`):**
  - **False (`Sai`):** Bypasses timer handling and jumps directly to context restoration.
  - **True (`Đúng`):** Clears overflow flag `TMR0IF = 0` and preloads **`TMR0 = 100`** (`10 ms` tick at `4 MHz`).
- **Run State Gate (`RunFlag, 0 == 1 ?`):** Checks whether the system is active (`Đúng`) or paused via `STOP` (`Sai`, skips countdown accumulation).
- **1-Second Accumulation (`Loop1Sec == 0 ?`):** When `Loop1Sec` reaches `0` (`Đúng`), holds until `MAIN` reloads it; otherwise (`Sai`), decrements `Loop1Sec` by `1` (`100` ticks × `10 ms` = `1.00 s`).
- **Yellow Blink Control (`250 ms`):** Checks `RunFlag` bits 1 and 2 to toggle the active yellow LED every `25` ticks (`250 ms`) during Phase 2 and Phase 4.
- **Context Restore & Exit (`RETFIE`):** Restores `STATUS` and `W` registers and executes `RETFIE` to return control to `MAIN`.

---
## 🖼️ Hardware & Prototype Gallery

### 1. Schematic Diagram (Proteus 8)
<img width="1367" height="891" alt="Schematic Diagram" src="https://github.com/user-attachments/assets/0b9ca0a5-dd91-4a8e-a1a5-dc6aa2d2ca1c" />

### 2. PCB Copper Layout
<img width="1310" height="850" alt="PCB Copper Layout" src="https://github.com/user-attachments/assets/a38d0e45-7ac7-422b-8339-e689f789e4c8" />

### 3. 3D Board Visualization
<img width="1313" height="847" alt="3D Board Visualization" src="https://github.com/user-attachments/assets/24edf98c-ce17-4333-8cf5-22bc4240376a" />

### 4. Fabricated PCB — Top Side (Components & Jumpers)
<img width="2568" height="1926" alt="Fabricated PCB Top Side" src="https://github.com/user-attachments/assets/afbc151e-8fd6-4494-a93d-60c171be49fd" />

### 5. Fabricated PCB — Bottom Side (Copper Traces & Soldering)
<img width="2560" height="1916" alt="Fabricated PCB Bottom Side" src="https://github.com/user-attachments/assets/6c1e18df-7fb7-428e-99f6-b3e488abd204" />

### 6. Experimental Demonstration Video (Video thực nghiệm)
Full hardware test on the etched single-layer PCB demonstrating the 24-second 4-phase traffic sequence, `250 ms` yellow blinking transitions, 4-digit 7-segment multiplexing, and manual `START` / `STOP` button control:
link video tiktok:     https://www.tiktok.com/@_thientan307_/video/7716822098542628117

---

## 🔌 Hardware Pinout

| Pin | Connected To | Function |
| :--- | :--- | :--- |
| `RA0 – RA3` | `Q1 – Q4` (`2SC1815`) | 7-Segment Digit Select (`COM1–COM4`) |
| `RB0` | `74HC595` Pin 11 (`SH_CP`) | Shared Shift Register Clock |
| `RB1`, `RB3` | `74HC595` Pin 14 (`DS`) | Serial Data (Left / Right Display) |
| `RB2` | `74HC595` Pin 12 (`ST_CP`) | Shared Storage Latch Clock |
| `RC0 – RC2` | `D1, D3, D2` (`330Ω`) | Left Lane: Red, Yellow, Green |
| `RC3 – RC5` | `D4, D5, D6` (`330Ω`) | Right Lane: Red, Yellow, Green |
| `RD0`, `RD1` | `START` / `STOP` (`10kΩ`) | Manual Run / Pause (Debounced Polling) |
| `MCLR` | `RESET` (`10kΩ`) | Master Hardware Reset |

---

## ⏱️ Signal Timing (24s Cycle)

| State | Left Lane (`RC0–2`) | Right Lane (`RC3–5`) | Duration |
| :---: | :--- | :--- | :---: |
| **1** | 🔴 Red (`12s → 03s`) | 🟢 Green (`10s → 01s`) | `10s` |
| **2** | 🔴 Red (`02s → 01s`) | 🟡 Yellow (`02s → 01s`, Blinking `250ms`) | `2s` |
| **3** | 🟢 Green (`10s → 01s`) | 🔴 Red (`12s → 03s`) | `10s` |
| **4** | 🟡 Yellow (`02s → 01s`, Blinking `250ms`) | 🔴 Red (`02s → 01s`) | `2s` |

---

## 📂 Files & Quick Start

```text
├── main.s                                           # Doxygen-documented PIC-AS Assembly code
├── Laptrinh_dengiaothong_Pic_phinal - Copy.pdsprj   # Proteus 8 schematic & PCB project
└── README.md
