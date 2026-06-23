// =============================================================================
// Module: seconds_counter
// Description: Modulo-60 counter for keeping track of seconds (0 to 59).
//              Increments on the system clock edge when enable is asserted.
//              Generates a single-cycle carry_out pulse on rollover to 0.
// =============================================================================

module seconds_counter (
    input  wire       clk,        // System clock
    input  wire       rst,        // Active-high asynchronous reset
    input  wire       en,         // Enable signal (usually from 1Hz clock divider)
    output reg  [5:0] count,      // 6-bit count value (0 to 59)
    output reg        carry_out   // Active-high carry-out pulse
);

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            count     <= 6'd0;
            carry_out <= 1'b0;
        end else begin
            if (en) begin
                if (count == 6'd59) begin
                    count     <= 6'd0;
                    carry_out <= 1'b1;
                end else begin
                    count     <= count + 1'b1;
                    carry_out <= 1'b0;
                end
            end else begin
                carry_out <= 1'b0;
            end
        end
    end

endmodule
