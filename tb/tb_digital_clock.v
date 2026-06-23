// =============================================================================
// Testbench: tb_digital_clock
// Description: Comprehensive testbench for the digital clock.
//              Tests reset, time setting, rollover (seconds, minutes, hours),
//              alarm setting, alarm match, and snooze.
// =============================================================================

`timescale 1ns / 1ps

module tb_digital_clock;

    // Inputs
    reg clk;
    reg rst;
    reg alarm_en;
    reg disp_mode;
    reg set_time_mode;
    reg set_alarm_mode;
    reg btn_hour_inc;
    reg btn_min_inc;
    reg btn_snooze;

    // Outputs
    wire [3:0] anode;
    wire [6:0] seg;
    wire       dp;
    wire       alarm_led;
    wire       alarm_buzzer;

    // Clock frequency parameters
    // Using SIMULATION = 1 to reduce division limits:
    // - 1Hz clock enable runs every 10 clock cycles (LIMIT_1HZ = 9)
    // - Refresh clock enable runs every 2 clock cycles (LIMIT_REFRESH = 1)
    localparam CLK_PERIOD = 10; // 100 MHz clock -> 10ns period

    // Instantiate Unit Under Test (UUT)
    digital_clock_top #(
        .SYSTEM_CLK_FREQ(100), // Dummy frequency, overridden by SIMULATION=1
        .SIMULATION(1)         // Simulation Speedup Enable
    ) uut (
        .clk(clk),
        .rst(rst),
        .alarm_en(alarm_en),
        .disp_mode(disp_mode),
        .set_time_mode(set_time_mode),
        .set_alarm_mode(set_alarm_mode),
        .btn_hour_inc(btn_hour_inc),
        .btn_min_inc(btn_min_inc),
        .btn_snooze(btn_snooze),
        .anode(anode),
        .seg(seg),
        .dp(dp),
        .alarm_led(alarm_led),
        .alarm_buzzer(alarm_buzzer)
    );

    // Clock Generation
    always begin
        clk = 1'b0;
        #(CLK_PERIOD/2);
        clk = 1'b1;
        #(CLK_PERIOD/2);
    end

    // Helper task to pulse Hour Button
    task pulse_hour_button;
        begin
            btn_hour_inc = 1'b1;
            #(CLK_PERIOD * 4); // Hold button long enough for debouncer (takes 4 refresh ticks)
            btn_hour_inc = 1'b0;
            #(CLK_PERIOD * 4); // Wait between presses
        end
    endtask

    // Helper task to pulse Minute Button
    task pulse_min_button;
        begin
            btn_min_inc = 1'b1;
            #(CLK_PERIOD * 4); // Hold button
            btn_min_inc = 1'b0;
            #(CLK_PERIOD * 4); // Wait
        end
    endtask

    // Helper task to pulse Snooze Button
    task pulse_snooze_button;
        begin
            btn_snooze = 1'b1;
            #(CLK_PERIOD * 4);
            btn_snooze = 1'b0;
            #(CLK_PERIOD * 4);
        end
    endtask

    // Main Test Vector Execution
    initial begin
        // Initialize Inputs
        rst            = 1'b0;
        alarm_en       = 1'b0;
        disp_mode      = 1'b0;
        set_time_mode  = 1'b0;
        set_alarm_mode = 1'b0;
        btn_hour_inc   = 1'b0;
        btn_min_inc    = 1'b0;
        btn_snooze     = 1'b0;

        $display("\n=== STARTING DIGITAL CLOCK SIMULATION ===");
        
        // ----------------------------------------------------
        // Test Case 1: Active-High Asynchronous Reset
        // ----------------------------------------------------
        $display("[Time %0d ns] TC1: Asserting System Reset", $time);
        rst = 1'b1;
        #(CLK_PERIOD * 3);
        rst = 1'b0;
        #(CLK_PERIOD * 2);
        
        // Verify time registers are initialized to 0
        if (uut.curr_hour == 0 && uut.curr_min == 0 && uut.curr_sec == 0) begin
            $display("[SUCCESS] TC1: Clock counters reset to 00:00:00");
        end else begin
            $display("[FAILURE] TC1: Clock counters did not reset to 00:00:00");
        end

        // ----------------------------------------------------
        // Test Case 2: Time-Setting Mode (Set Clock to 23:59:50)
        // ----------------------------------------------------
        $display("[Time %0d ns] TC2: Entering Time-Setting Mode...", $time);
        set_time_mode = 1'b1;
        #(CLK_PERIOD * 2);

        // Increment hours to 23
        $display("[Time %0d ns] TC2: Incrementing hours to 23", $time);
        repeat (23) begin
            pulse_hour_button();
        end

        // Increment minutes to 59
        $display("[Time %0d ns] TC2: Incrementing minutes to 59", $time);
        repeat (59) begin
            pulse_min_button();
        end

        set_time_mode = 1'b0; // Exit Time-Setting Mode
        $display("[Time %0d ns] TC2: Time-Setting completed. Current Clock: %02d:%02d:%02d", 
                 $time, uut.curr_hour, uut.curr_min, uut.curr_sec);

        // Verify values
        if (uut.curr_hour == 23 && uut.curr_min == 59) begin
            $display("[SUCCESS] TC2: Clock set to 23:59:00 successfully!");
        end else begin
            $display("[FAILURE] TC2: Clock time setting failed. Clock is %02d:%02d:%02d",
                     uut.curr_hour, uut.curr_min, uut.curr_sec);
        end

        // ----------------------------------------------------
        // Test Case 3: Verify Rollover (Seconds -> Minutes -> Hours -> Days)
        // ----------------------------------------------------
        $display("[Time %0d ns] TC3: Observing Rollover (23:59:00 -> 00:00:00)", $time);
        // Under SIMULATION=1, 1 second is 10 clock periods (100 ns).
        // To count 60 seconds (from 0 to 59 and roll over to 00:00:00), 
        // we need 600 clock cycles = 6000 ns.
        #(CLK_PERIOD * 600);
        
        $display("[Time %0d ns] TC3: Current Clock after 60s run: %02d:%02d:%02d", 
                 $time, uut.curr_hour, uut.curr_min, uut.curr_sec);
        if (uut.curr_hour == 0 && uut.curr_min == 0) begin
            $display("[SUCCESS] TC3: Rollover to 00:00:00 successful!");
        end else begin
            $display("[FAILURE] TC3: Rollover failed. Clock is %02d:%02d:%02d",
                     uut.curr_hour, uut.curr_min, uut.curr_sec);
        end

        // ----------------------------------------------------
        // Test Case 4: Alarm Setting Mode (Set Alarm to 00:02)
        // ----------------------------------------------------
        $display("[Time %0d ns] TC4: Entering Alarm-Setting Mode...", $time);
        set_alarm_mode = 1'b1;
        #(CLK_PERIOD * 2);

        // Set alarm hour to 0 (already 0)
        // Set alarm minute to 2
        pulse_min_button();
        pulse_min_button();

        set_alarm_mode = 1'b0; // Exit Alarm-Setting Mode
        $display("[Time %0d ns] TC4: Alarm-Setting completed. Alarm registered: %02d:%02d", 
                 $time, uut.alarm_hour_reg, uut.alarm_min_reg);

        if (uut.alarm_hour_reg == 0 && uut.alarm_min_reg == 2) begin
            $display("[SUCCESS] TC4: Alarm set to 00:02 successfully!");
        end else begin
            $display("[FAILURE] TC4: Alarm configuration failed.");
        end

        // ----------------------------------------------------
        // Test Case 5: Alarm Enabling and Triggering
        // ----------------------------------------------------
        $display("[Time %0d ns] TC5: Enabling Alarm Switch...", $time);
        alarm_en = 1'b1;
        #(CLK_PERIOD * 2);

        // Currently, time is around 00:00:00 + a few ns.
        // We let the clock run for 2 simulation minutes (120 seconds = 1200 clock cycles = 12000 ns)
        // to reach 00:02:00.
        $display("[Time %0d ns] TC5: Advancing clock to 00:02:00 to trigger alarm...", $time);
        #(CLK_PERIOD * 1200);

        $display("[Time %0d ns] TC5: Clock is %02d:%02d:%02d. Alarm LED: %b, Buzzer: %b", 
                 $time, uut.curr_hour, uut.curr_min, uut.curr_sec, alarm_led, alarm_buzzer);

        if (alarm_led == 1'b1) begin
            $display("[SUCCESS] TC5: Alarm triggered and alarm_led turned ON!");
        end else begin
            $display("[FAILURE] TC5: Alarm failed to trigger. alarm_led is OFF.");
        end

        // Let the alarm beep for a few cycles to see beeping behavior
        #(CLK_PERIOD * 20);
        $display("[Time %0d ns] TC5: Checking buzzer toggling (beeping)...", $time);
        
        // ----------------------------------------------------
        // Test Case 6: Snooze Functionality
        // ----------------------------------------------------
        $display("[Time %0d ns] TC6: Pressing Snooze Button...", $time);
        pulse_snooze_button();
        
        $display("[Time %0d ns] TC6: Clock is %02d:%02d:%02d. Alarm LED after snooze: %b, Buzzer: %b", 
                 $time, uut.curr_hour, uut.curr_min, uut.curr_sec, alarm_led, alarm_buzzer);

        if (alarm_led == 1'b0 && alarm_buzzer == 1'b0) begin
            $display("[SUCCESS] TC6: Snooze button successfully turned OFF alarm.");
        end else begin
            $display("[FAILURE] TC6: Snooze failed to turn off alarm.");
        end

        // ----------------------------------------------------
        // Test Case 7: Display Mode Switching (HH:MM vs MM:SS)
        // ----------------------------------------------------
        $display("[Time %0d ns] TC7: Testing display mode switching...", $time);
        disp_mode = 1'b0; // HH:MM
        #(CLK_PERIOD * 10);
        $display("[Time %0d ns] TC7: Mode 0 (HH:MM) - Anodes: %b, Segments: %b", $time, anode, seg);

        disp_mode = 1'b1; // MM:SS
        #(CLK_PERIOD * 10);
        $display("[Time %0d ns] TC7: Mode 1 (MM:SS) - Anodes: %b, Segments: %b", $time, anode, seg);

        // ----------------------------------------------------
        // Test Case 8: Alarm Disable
        // ----------------------------------------------------
        $display("[Time %0d ns] TC8: Disabling Alarm Switch", $time);
        alarm_en = 1'b0;
        #(CLK_PERIOD * 10);

        $display("=== SIMULATION COMPLETED ===");
        $finish;
    end

endmodule
