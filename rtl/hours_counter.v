// =============================================================================
// Module: hours_counter
// Description: Modulo-24 counter for keeping track of hours (0 to 23).
//              Increments on the system clock edge when enable is asserted.
// =============================================================================

module hours_counter (
    input  wire       clk,        // System clock
    input  wire       rst,        // Active-high asynchronous reset
    input  wire       en,         // Enable signal
    output reg  [4:0] count       // 5-bit count value (0 to 23)
);

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            count <= 5'd0;
        end else begin
            if (en) begin
                if (count == 5'd23) begin
                    count <= 5'd0;
                end else begin
                    count <= count + 1'b1;
                end
            end
        end
    end

endmodule
