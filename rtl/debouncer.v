// =============================================================================
// Module: debouncer
// Description: Debounces a physical button input and generates a single-cycle
//              pulse on its rising edge.
//              Uses the refresh enable (~400 Hz) to sample the input,
//              requiring 4 consecutive stable samples (~10ms) to update.
// =============================================================================

module debouncer (
    input  wire clk,        // System clock (fast clock)
    input  wire clk_en,     // Sample enable (slow clock enable, e.g., 400 Hz)
    input  wire rst,        // Active-high asynchronous reset
    input  wire btn_in,     // Raw noisy button input
    output reg  pulse_out   // Single-cycle output pulse on rising edge
);

    reg [3:0] shift_reg;
    reg       debounced_state;
    reg       prev_debounced_state;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            shift_reg            <= 4'b0000;
            debounced_state      <= 1'b0;
            prev_debounced_state <= 1'b0;
            pulse_out            <= 1'b0;
        end else begin
            // Shift register for debouncing
            if (clk_en) begin
                shift_reg <= {shift_reg[2:0], btn_in};
            end

            // Update debounced state based on stable shift register
            if (shift_reg == 4'b1111) begin
                debounced_state <= 1'b1;
            end else if (shift_reg == 4'b0000) begin
                debounced_state <= 1'b0;
            end

            // Detect rising edge of debounced state
            prev_debounced_state <= debounced_state;
            
            if (debounced_state && !prev_debounced_state) begin
                pulse_out <= 1'b1;
            end else begin
                pulse_out <= 1'b0;
            end
        end
    end

endmodule
