// =============================================================================
// Module: digital_clock_top
// Description: Top-level module for the digital clock with alarm functionality.
//              - Instantiates and links the clock divider, counters,
//                debouncers, alarm comparator, and display controller.
//              - Supports normal time keeping, time setting, and alarm setting.
// =============================================================================

module digital_clock_top #(
    parameter SYSTEM_CLK_FREQ = 100_000_000,
    parameter SIMULATION      = 0            // Set to 1 in testbench to accelerate simulation
)(
    input  wire       clk,             // FPGA Onboard Clock (100 MHz)
    input  wire       rst,             // Active-high Reset (Slide Switch)
    
    // Control Switches
    input  wire       alarm_en,        // Enable Alarm (Slide Switch)
    input  wire       disp_mode,       // 0 = HH:MM, 1 = MM:SS (Slide Switch)
    input  wire       set_time_mode,   // Time Setting Mode (Slide Switch)
    input  wire       set_alarm_mode,  // Alarm Setting Mode (Slide Switch)
    
    // Interactive Push Buttons
    input  wire       btn_hour_inc,    // Button to increment hours
    input  wire       btn_min_inc,     // Button to increment minutes
    input  wire       btn_snooze,      // Button to snooze/turn off active alarm
    
    // Outputs
    output wire [3:0] anode,           // Active-low display select
    output wire [6:0] seg,             // Active-low cathode segments
    output wire       dp,              // Active-low decimal point
    output wire       alarm_led,       // LED indicator for alarm active
    output wire       alarm_buzzer     // Beeping buzzer output
);

    // Internal Clock Enable Signals
    wire clk_1hz_en;
    wire clk_refresh_en;

    // Debounced Button Pulses
    wire db_hour_inc;
    wire db_min_inc;
    wire db_snooze;

    // Counter Outputs
    wire [5:0] curr_sec;
    wire [5:0] curr_min;
    wire [4:0] curr_hour;

    // Carry lines
    wire sec_carry;
    wire min_carry;

    // Alarm Registers
    reg [4:0] alarm_hour_reg;
    reg [5:0] alarm_min_reg;

    // Alarm signals
    wire alarm_active_raw;
    reg  buzzer_beep;

    // Instantiate Clock Divider
    clock_divider #(
        .SYSTEM_CLK_FREQ(SYSTEM_CLK_FREQ),
        .REFRESH_FREQ(400),
        .SIMULATION(SIMULATION)
    ) clk_div_inst (
        .clk(clk),
        .rst(rst),
        .clk_1hz_en(clk_1hz_en),
        .clk_refresh_en(clk_refresh_en)
    );

    // Instantiate Button Debouncers
    debouncer deb_hour (
        .clk(clk),
        .clk_en(clk_refresh_en),
        .rst(rst),
        .btn_in(btn_hour_inc),
        .pulse_out(db_hour_inc)
    );

    debouncer deb_min (
        .clk(clk),
        .clk_en(clk_refresh_en),
        .rst(rst),
        .btn_in(btn_min_inc),
        .pulse_out(db_min_inc)
    );

    debouncer deb_snooze_inst (
        .clk(clk),
        .clk_en(clk_refresh_en),
        .rst(rst),
        .btn_in(btn_snooze),
        .pulse_out(db_snooze)
    );

    // Clock Setting & Alarm Setting Registers
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            alarm_hour_reg <= 5'd0;
            alarm_min_reg  <= 6'd0;
        end else if (set_alarm_mode) begin
            // In Alarm Setting Mode, increment alarm registers using button pulses
            if (db_hour_inc) begin
                if (alarm_hour_reg == 5'd23)
                    alarm_hour_reg <= 5'd0;
                else
                    alarm_hour_reg <= alarm_hour_reg + 1'b1;
            end
            if (db_min_inc) begin
                if (alarm_min_reg == 6'd59)
                    alarm_min_reg <= 6'd0;
                else
                    alarm_min_reg <= alarm_min_reg + 1'b1;
            end
        end
    end

    // Enable Routing for Clock Counters
    // In Time Setting Mode:
    //   - Seconds freeze (set_time_mode disables normal 1Hz clock ticking)
    //   - Minutes/Hours increment via push button pulses
    // In Normal Time Mode:
    //   - Seconds tick at 1Hz
    //   - Minutes increment on seconds carry
    //   - Hours increment on minutes carry
    wire sec_en, min_en, hr_en;
    
    assign sec_en = (set_time_mode) ? 1'b0 : clk_1hz_en;
    assign min_en = (set_time_mode) ? db_min_inc : sec_carry;
    assign hr_en  = (set_time_mode) ? db_hour_inc : min_carry;

    // Instantiate Clock Counters
    seconds_counter seconds_inst (
        .clk(clk),
        .rst(rst),
        .en(sec_en),
        .count(curr_sec),
        .carry_out(sec_carry)
    );

    minutes_counter minutes_inst (
        .clk(clk),
        .rst(rst),
        .en(min_en),
        .count(curr_min),
        .carry_out(min_carry)
    );

    hours_counter hours_inst (
        .clk(clk),
        .rst(rst),
        .en(hr_en),
        .count(curr_hour)
    );

    // Instantiate Alarm Comparator
    alarm_comparator comparator_inst (
        .clk(clk),
        .rst(rst),
        .curr_hour(curr_hour),
        .curr_min(curr_min),
        .alarm_hour(alarm_hour_reg),
        .alarm_min(alarm_min_reg),
        .alarm_en(alarm_en),
        .btn_snooze(db_snooze),
        .alarm_active(alarm_active_raw)
    );

    // Buzzer Pulse Logic (Beeps at 1 Hz when alarm is active)
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            buzzer_beep <= 1'b0;
        end else if (clk_1hz_en) begin
            buzzer_beep <= ~buzzer_beep;
        end
    end

    assign alarm_led    = alarm_active_raw;
    assign alarm_buzzer = alarm_active_raw && buzzer_beep;

    // Multiplex Display Time Source:
    // If setting the alarm, display the alarm time. Otherwise display current time.
    wire [4:0] display_hours   = (set_alarm_mode) ? alarm_hour_reg : curr_hour;
    wire [5:0] display_minutes = (set_alarm_mode) ? alarm_min_reg  : curr_min;
    wire [5:0] display_seconds = (set_alarm_mode) ? 6'd0            : curr_sec;

    // Instantiate Multiplexed Display Controller
    display_controller display_inst (
        .clk(clk),
        .rst(rst),
        .clk_refresh_en(clk_refresh_en),
        .hours(display_hours),
        .minutes(display_minutes),
        .seconds(display_seconds),
        .disp_mode(disp_mode),
        .anode(anode),
        .seg(seg),
        .dp(dp)
    );

endmodule
