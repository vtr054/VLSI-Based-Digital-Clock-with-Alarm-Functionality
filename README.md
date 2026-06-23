# VLSI-Based Digital Clock with Alarm Functionality

An industry-grade, highly modular digital clock and alarm system designed in Verilog HDL. This project demonstrates clean synchronous design principles, time-multiplexed seven-segment display control, physical button debouncing, and parameter-based simulation speedup, mapped and verified for the Xilinx Artix-7 FPGA (Digilent Basys 3).

---

## 1. Project Overview & Problem Statement

### The Problem
Traditional hardware clocks often rely on simple, uncoordinated timer modules or resource-heavy microcontrollers. In VLSI/FPGA design, implementing timing systems requires careful consideration of clock domains, hardware debouncing, resource optimization, and display pin-sharing limitations. 

### The Solution
This project implements a fully synchronous 24-hour clock and alarm system using Verilog:
- **Synchronous Counting**: Cascaded modulo-60 and modulo-24 counters driven by synchronous clock-enable strobes.
- **Dynamic Display Multiplexing**: Time-division multiplexing to cycle a 4-digit seven-segment display between Hours:Minutes and Minutes:Seconds.
- **Reliable Hardware Interfacing**: Shift-register based button debouncers to eliminate physical switch bounces on the FPGA board.
- **Alarm System**: Integrated comparator logic featuring a **Snooze/Clear** mechanism.

---

## 2. System Architecture

```
                  +----------------------------------------------+
                  |               DIGITAL CLOCK TOP              |
                  |                                              |
                  |  +---------------+                           |
       clk ------>|  | Clock Divider |                           |
                  |  |               |-- clk_1hz_en ----------------+
                  |  +---------------+                           |  |
                  |          |                                   |  |
                  |     clk_refresh_en                           |  |
                  |          |                                   |  |
                  |          v                                   |  |
                  |  +---------------+                           |  |
  btn_inc_hr ---->|  |   Debouncer   |-- db_hour_inc ------------+  |
  btn_inc_min ---->|  |               |-- db_min_inc ---------+  |  |  |
  btn_snooze ---->|  |       &       |-- db_snooze -------+  |  |  |  |
                  |  | Edge Detector |                    |  |  |  |  |
                  |  +---------------+                    |  |  |  |  |
                  |                                       |  |  |  |  |
                  |                                       v  v  v  v  |
                  |                                    +-----------------+
                  |                                    | Control Logic   |
                  |                                    | (Set Mode Muxes)|
                  |                                    +-----------------+
                  |                                       |   |   |   |
                  |                     +-----------------+   |   |   |
                  |                     | sec_en              |   |   |
                  |                     v                     |   |   |
                  |             +-----------------+           |   |   |
                  |             | Seconds Counter |           |   |   |
                  |             |     (0 - 59)    |           |   |   |
                  |             +-----------------+           |   |   |
                  |                      | sec_carry          |   |   |
                  |                      v                    |   |   |
                  |                     +-----------------+<--+   |   |
                  |                     | Minutes Counter | min_en|   |
                  |                     |     (0 - 59)    |       |   |
                  |             +------>+-----------------+       |   |
                  |             | curr_   | min_carry             |   |
                  |             | min     v                       |   |
                  |             |       +-----------------+<------+   |
                  |             |       |  Hours Counter  | hr_en     |
                  |             |       |     (0 - 23)    |           |
                  |             |       +-----------------+           |
                  |             |         | curr_hour                 |
                  |             |         v                           |
                  |             |       +-----------------+           |
                  |             |       |  Alarm Registers|<----------+
                  |             |       | (HR & MIN Regs) | set_alarm_mode
                  |             +-------+-----------------+
                  |                       |      |
                  |                 alarm_hour   | alarm_min
                  |                       v      v
                  |             +---------------------------------+
   alarm_en ------------------->|         Alarm Comparator        |
   btn_snooze ----------------->|                                 |--> alarm_led
                  |             +---------------------------------+--> alarm_buzzer (beep)
                  |                               
                  |             +---------------------------------+
  disp_mode ------------------->|    Display Selector / Muxes     |
                  |             +---------------------------------+
                  |                       | disp_hour/min/sec
                  |                       v
                  |             +---------------------------------+
                  |             |   7-Segment Display Controller  |
                  |             |                                 |--> anode[3:0]
                  |             +---------------------------------+--> seg[6:0], dp
                  +----------------------------------------------+
```

---

## 3. Directory Layout

```
VLSI-Digital-Clock-Alarm/
│
├── rtl/
│   ├── clock_divider.v       # 100MHz to 1Hz/400Hz enable pulse generator
│   ├── seconds_counter.v     # Modulo-60 seconds accumulator
│   ├── minutes_counter.v     # Modulo-60 minutes accumulator
│   ├── hours_counter.v       # Modulo-24 hours accumulator
│   ├── alarm_comparator.v    # Alarm time comparator and snooze logic
│   ├── seven_seg_decoder.v   # BCD value to segment signals decoder
│   ├── display_controller.v  # Multiplexes and splits values into BCD
│   └── digital_clock_top.v   # Top-level routing block
│
├── tb/
│   └── tb_digital_clock.v    # Comprehensive simulation testbench
│
├── constraints/
│   └── basys3_clock.xdc      # Physical pin constraints for Basys 3 board
│
├── simulation/               # Simulation control scripts
├── waveforms/                # Waveform format configuration files
├── reports/                  # Synthesis & implementation reports
├── images/                   # Screenshots of waveforms and outputs
├── docs/
│   ├── project_report.md     # Detailed digital design report
│   └── interview_prep.md     # Technical interview Q&A guide
└── README.md
```

---

## 4. Hardware and Virtual Simulation Modes

This project supports both real FPGA implementation and simulated execution.

### Simulation Flow (Accelerated Mode)
During simulation, waiting for a real second (100,000,000 clock cycles) is impractical. The modules expose a `SIMULATION` parameter which overrides clock division factors.
* `SIMULATION = 1`: Counts 10 clock periods ($100\text{ ns}$) to trigger a 1Hz enable pulse. This allows rapid simulation of minutes, hours, and rollovers.

### Hardware Flow (Real-Time Mode)
* `SIMULATION = 0`: Divides the 100MHz clock by $10^8$ to produce a real-time $1\text{ Hz}$ ticking clock.

---

## 5. How to Simulate the Design

### Option A: Using ModelSim / QuestaSim
1. Open ModelSim and create a new project.
2. Add all files in `rtl/` and `tb/tb_digital_clock.v`.
3. Compile all files.
4. Start simulation on work library `tb_digital_clock`.
5. Add waveforms (`add wave -r /*`).
6. Run simulation: `run -all`.

### Option B: Using Xilinx Vivado Simulator
1. Create a project in Vivado targeting Artix-7 `xc7a35tcpg236-1`.
2. Add all files in `rtl/` as **Design Sources**.
3. Add `tb/tb_digital_clock.v` as a **Simulation Source**.
4. Click **Run Simulation** $\rightarrow$ **Run Behavioral Simulation**.
5. Observe the console outputs and waveform traces.

### Option C: Using EDA Playground (Zero-Install)
1. Go to [EDA Playground](https://www.edaplayground.com/).
2. Select **Icarus Verilog** or **Aldec Riviera-PRO** as the simulator.
3. Paste the contents of `tb_digital_clock.v` in the testbench pane (`testbench.sv`).
4. Paste the contents of all RTL files into the design pane (`design.sv`).
5. Check **Open EPWave after run** to inspect waveforms.
6. Click **Run**.

---

## 6. How to Implement on FPGA (Basys 3)

1. Open Xilinx Vivado and create a new RTL project.
2. Add all RTL files as design sources, and `constraints/basys3_clock.xdc` as the constraints file.
3. Set `digital_clock_top` as the design root.
4. Run **Synthesis** and inspect output reports.
5. Run **Implementation** (Placement & Routing).
6. Click **Generate Bitstream** to compile the `.bit` file.
7. Connect your Basys 3 board, open the Vivado **Hardware Manager**, and program the Artix-7 chip with the bitstream.

### Board Switch & Button Configurations:
* **Reset**: Toggle switch `SW0` (V17) UP (Reset active) and DOWN (Reset inactive).
* **Alarm Enable**: Switch `SW1` (V16) UP enables alarm comparison.
* **Display Mode**: Switch `SW2` (W16) UP shows Minutes:Seconds, DOWN shows Hours:Minutes.
* **Set Time Mode**: Switch `SW3` (W17) UP. Press buttons to increment:
  - `BTNU` (Up): Increment Hours
  - `BTNL` (Left): Increment Minutes
* **Set Alarm Mode**: Switch `SW4` (W15) UP. Displays the alarm register:
  - Press `BTNU` to increment alarm Hour.
  - Press `BTNL` to increment alarm Minute.
* **Snooze / Off**: Press `BTNC` (Center) when alarm triggers to clear it.

---

## 7. Portfolio Verification & Screenshots Checklist

When uploading this project to GitHub as proof of work, ensure you include:
- [ ] **Waveform Rollover**: Screenshot showing hours and minutes rolling over from `23:59:59` to `00:00:00`.
- [ ] **Waveform Alarm**: Screenshot showing `alarm_led` and `alarm_buzzer` asserting when `curr_hour == alarm_hour` and `curr_min == alarm_min`.
- [ ] **Waveform Snooze**: Screenshot showing the snooze pulse driving `alarm_led` and `alarm_buzzer` low while time matches the alarm time.
- [ ] **Vivado Utilization**: Screenshot of the post-implementation utilization report.
- [ ] **Vivado RTL Schematic**: Image of the generated RTL schematic diagram (go to *Schematic* in Vivado Flow Navigator).

---

## 8. Learning Outcomes
By building this project, you will demonstrate:
1. **Synchronous Register Transfer Level (RTL) Design**: Keeping all logic elements synchronous to a single master clock.
2. **Modular Verilog / SystemVerilog Practices**: Organizing complex systems into clean sub-modules.
3. **Simulation and Verification Skills**: Writing self-checking testbenches and analyzing waveforms.
4. **FPGA Hardware Mapping**: Working with constraints files, hardware debouncing, and multiplexed display controls.
