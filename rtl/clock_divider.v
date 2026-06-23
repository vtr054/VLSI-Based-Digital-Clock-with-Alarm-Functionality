// =============================================================================
// Module: clock_divider
// Description: Divides the high-frequency system clock (e.g., 100 MHz) to
//              produce a 1 Hz clock enable (for time keeping) and a refresh
//              clock enable (for 7-segment display multiplexing).
//              Uses enable pulses instead of driving clock ports to avoid skew.
// =============================================================================

module clock_divider #(
    parameter SYSTEM_CLK_FREQ = 100_000_000, // 100 MHz
    parameter REFRESH_FREQ    = 400,         // 400 Hz display refresh
    parameter SIMULATION      = 0            // 1 = simulation mode, 0 = hardware mode
)(
    input  wire clk,            // System Clock (100 MHz)
    input  wire rst,            // Active-high asynchronous reset
    output reg  clk_1hz_en,     // 1 Hz clock enable pulse
    output reg  clk_refresh_en  // Refresh clock enable pulse (approx. 400 Hz)
);

    // Calculate maximum count limits based on simulation parameter
    localparam integer LIMIT_1HZ = SIMULATION ? 32'd9 : (SYSTEM_CLK_FREQ - 1);
    localparam integer LIMIT_REFRESH = SIMULATION ? 32'd1 : ((SYSTEM_CLK_FREQ / REFRESH_FREQ) - 1);

    // Counter registers
    reg [31:0] cnt_1hz;
    reg [31:0] cnt_refresh;

    // 1 Hz Clock Enable Generator
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            cnt_1hz    <= 32'd0;
            clk_1hz_en <= 1'b0;
        end else begin
            if (cnt_1hz >= LIMIT_1HZ) begin
                cnt_1hz    <= 32'd0;
                clk_1hz_en <= 1'b1;
            end else begin
                cnt_1hz    <= cnt_1hz + 1'b1;
                clk_1hz_en <= 1'b0;
            end
        end
    end

    // Refresh Clock Enable Generator (e.g. 400 Hz for multiplexing)
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            cnt_refresh    <= 32'd0;
            clk_refresh_en <= 1'b0;
        end else begin
            if (cnt_refresh >= LIMIT_REFRESH) begin
                cnt_refresh    <= 32'd0;
                clk_refresh_en <= 1'b1;
            end else begin
                cnt_refresh    <= cnt_refresh + 1'b1;
                clk_refresh_en <= 1'b0;
            end
        end
    end

endmodule
