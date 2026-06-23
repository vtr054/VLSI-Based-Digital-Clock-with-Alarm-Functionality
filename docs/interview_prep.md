# Interview Preparation Guide: Digital Clock with Alarm Project

This guide compiles common technical interview questions, design trade-offs, and architectural justifications for this project. Use this to prepare for VLSI, FPGA, and Digital Design engineering interviews.

---

## 1. Clocking & Timing Strategy

### Q1: Why did you output a `clk_1hz_en` pulse instead of generating a divided clock line (`reg clk_1hz`) to clock the counters?
* **Answer**: Generating secondary clocks in RTL (e.g., using a toggle register inside an `always` block) is a **major anti-pattern** in FPGA and ASIC designs.
  - **Clock Skew**: Using a register output as a clock introduces clock routing delay (skew) relative to the primary system clock. This makes timing analysis difficult and can cause setup or hold time violations.
  - **Clock Trees**: FPGAs have dedicated clock routing tracks (global clock trees) that ensure low skew. Driving a clock from a normal look-up table (LUT) bypasses these trees.
  - **The Solution**: We keep the entire design running on the primary $100\text{ MHz}$ system clock and use single-cycle enable pulses (`clk_1hz_en`). The counters check if `en == 1` on the rising edge of `clk`, keeping everything perfectly synchronous.

---

## 2. Counter Architecture & Cascading

### Q2: How are the counters connected, and why is this method chosen?
* **Answer**: We designed the counters in a cascaded master-slave configuration using carry outputs:
  - The seconds counter runs on the 1Hz enable.
  - The minutes counter is enabled by the seconds `carry_out`.
  - The hours counter is enabled by the minutes `carry_out`.
* **Advantage**: It is highly modular and power-efficient. Instead of calculating the status of seconds and minutes in a single monolithic module, each module operates independently. The downstream counters only wake up and perform math when their enabling carries are high (1 clock cycle out of 60).

---

## 3. Seven-Segment Multiplexing & BCD Conversion

### Q3: How do you display different numbers on the 7-segment displays if they share the same cathode lines?
* **Answer**: We use **Time-Division Multiplexing (TDM)**.
  - An onboard refresh clock enable runs at $\approx 400\text{ Hz}$.
  - The controller cycles through the four displays one by one: grounding one anode (turning it on) and sending the corresponding segment values to the cathodes.
  - The cycling is fast enough ($\ge 60\text{ Hz}$) that persistence of vision makes all four digits appear active simultaneously without flicker.

### Q4: You used division (`/ 10`) and modulo (`% 10`) in your display module. Are these operators synthesizable? Are they efficient?
* **Answer**: Yes, they are synthesizable. Modern synthesis tools (like Vivado) recognize division and modulo by constant numbers (like 10) and automatically optimize them into combinational multiplier/adder arrays rather than generating a sequential shift-and-subtract division circuit.
* **Alternative (if resources are highly constrained)**: We could write a small combinational double-dabble (binary-to-BCD) converter block, or design the counters themselves as BCD counters (counting $0 \rightarrow 9$ for the ones place, and $0 \rightarrow 5$ for the tens place). BCD counters eliminate division entirely but make time increment operations slightly more complex. In this project, for values $\le 59$, Vivado's built-in constant division is highly optimized and standard practice for simplicity.

---

## 4. Input Conditioning (Debouncing)

### Q5: Why is button debouncing necessary, and how is it implemented?
* **Answer**: Mechanical buttons contain springs that bounce when pressed or released. To a high-speed FPGA running at 100MHz, a single physical button press appears as dozens of rapid high-low cycles, causing the clock to increment uncontrollably.
* **Our Debouncer Implementation**:
  - We use a shift register that samples the button at the slower refresh rate ($\approx 400\text{ Hz}$).
  - We require 4 consecutive stable samples ($\approx 10\text{ ms}$) before updating the debounced state.
  - We then use an edge detector (`debounced_state && !prev_debounced_state`) to output a single-cycle pulse, preventing continuous increments if the button is held down.

---

## 5. Verification & Simulation Speedups

### Q6: How did you test your design without waiting hours for the simulation to tick?
* **Answer**: We used a `SIMULATION` parameter to scale down the clock divider counts.
  - When `SIMULATION = 1`, the $100\text{ MHz} \rightarrow 1\text{ Hz}$ divider limit is overridden to $10$ clock cycles.
  - This shrinks the simulation time required for a clock second from $1\text{ second}$ to $100\text{ ns}$ (10 cycles of 10ns).
  - Additionally, we verified rollover cases by writing a testbench that entered time-setting mode, manually advanced the clock to `23:59:50`, and watched the natural rollover to `00:00:00` occur within a few hundred nanoseconds of simulation time.

---

## 6. RTL Design Principles & Synthesis

### Q7: What is the purpose of the asynchronous reset in your design?
* **Answer**: It ensures that upon power-up, or when the user asserts the reset switch, the registers are put into a known, valid initial state. We use an active-high asynchronous reset:
  `always @(posedge clk or posedge rst)`
  This immediately forces the counters to zero, preventing the FPGA from starting with undefined/metastable register values.

### Q8: What reports would you inspect after synthesis and implementation?
* **Answer**:
  - **Utilization Report**: To check LUT, Flip-Flop, and IO pin usage, verifying the design fits within the FPGA limits.
  - **Timing Summary Report**: To confirm that there are no setup or hold time violations (Worst Negative Slack, WNS $\ge 0$) under the 100MHz constraint.
  - **Power Report**: To estimate the static and dynamic power consumption of the design.
