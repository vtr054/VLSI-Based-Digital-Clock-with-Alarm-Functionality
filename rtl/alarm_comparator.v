// =============================================================================
// Module: alarm_comparator
// Description: Compares current time (hours & minutes) with the set alarm time.
//              Asserts the alarm output if enabled and time matches.
//              Can be turned off or snoozed via btn_snooze.
// =============================================================================

module alarm_comparator (
    input  wire        clk,          // System clock
    input  wire        rst,          // Active-high asynchronous reset
    input  wire [4:0]  curr_hour,    // Current hours (0-23)
    input  wire [5:0]  curr_min,     // Current minutes (0-59)
    input  wire [4:0]  alarm_hour,   // Alarm hours (0-23)
    input  wire [5:0]  alarm_min,    // Alarm minutes (0-59)
    input  wire        alarm_en,     // Alarm enable switch
    input  wire        btn_snooze,   // Snooze/clear alarm button
    output reg         alarm_active  // Alarm trigger output (buzzer/LED)
);

    reg snooze_latched;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            alarm_active   <= 1'b0;
            snooze_latched <= 1'b0;
        end else begin
            // Check if alarm time matches current time
            if (alarm_en && (curr_hour == alarm_hour) && (curr_min == alarm_min)) begin
                if (btn_snooze) begin
                    snooze_latched <= 1'b1;
                    alarm_active   <= 1'b0;
                end else if (!snooze_latched) begin
                    alarm_active   <= 1'b1;
                end
            end else begin
                // Reset snooze latch once the alarm window has passed or alarm is disabled
                snooze_latched <= 1'b0;
                alarm_active   <= 1'b0;
            end
        end
    end

endmodule
