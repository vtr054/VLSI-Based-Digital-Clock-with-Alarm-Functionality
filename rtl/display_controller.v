// =============================================================================
// Module: display_controller
// Description: Multi-digit 7-segment display controller.
//              - Splits binary hours, minutes, and seconds into tens and ones digits.
//              - Supports toggling between HH:MM and MM:SS display modes.
//              - Performs dynamic time-multiplexing across 4 active-low anodes.
//              - Integrates a seven-segment decoder for cathode driver.
// =============================================================================

module display_controller (
    input  wire        clk,            // System clock
    input  wire        rst,            // Active-high asynchronous reset
    input  wire        clk_refresh_en, // Refresh clock enable pulse (~400 Hz)
    input  wire [4:0]  hours,          // Current hours (0-23)
    input  wire [5:0]  minutes,        // Current minutes (0-59)
    input  wire [5:0]  seconds,        // Current seconds (0-59)
    input  wire        disp_mode,      // 0 = Display HH:MM, 1 = Display MM:SS
    output reg  [3:0]  anode,          // Active-low anode signals (4 digits)
    output wire [6:0]  seg,            // Active-low cathode segments {a, b, c, d, e, f, g}
    output reg         dp              // Active-low decimal point signal
);

    // BCD Digit registers
    wire [3:0] hr_tens, hr_ones;
    wire [3:0] min_tens, min_ones;
    wire [3:0] sec_tens, sec_ones;

    // Binary to BCD conversions (synthesizable division/modulo for small constants)
    assign hr_tens  = hours / 5'd10;
    assign hr_ones  = hours % 5'd10;
    assign min_tens = minutes / 6'd10;
    assign min_ones = minutes % 6'd10;
    assign sec_tens = seconds / 6'd10;
    assign sec_ones = seconds % 6'd10;

    // Active digit selection counter
    reg [1:0] digit_select;
    reg [3:0] current_digit;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            digit_select <= 2'b00;
        end else if (clk_refresh_en) begin
            digit_select <= digit_select + 1'b1;
        end
    end

    // Multiplexing logic
    always @(*) begin
        if (disp_mode == 1'b0) begin
            // Display Hours and Minutes (HH:MM)
            case (digit_select)
                2'b00: begin
                    anode         = 4'b1110; // Select Digit 0 (Rightmost - Minute Ones)
                    current_digit = min_ones;
                    dp            = 1'b1;    // Decimal point OFF
                end
                2'b01: begin
                    anode         = 4'b1101; // Select Digit 1 (Minute Tens)
                    current_digit = min_tens;
                    dp            = 1'b1;    // Decimal point OFF
                end
                2'b10: begin
                    anode         = 4'b1011; // Select Digit 2 (Hour Ones)
                    current_digit = hr_ones;
                    dp            = 1'b0;    // Decimal point ON (acts as colon separator)
                end
                2'b11: begin
                    anode         = 4'b0111; // Select Digit 3 (Leftmost - Hour Tens)
                    current_digit = hr_tens;
                    dp            = 1'b1;    // Decimal point OFF
                end
            endcase
        end else begin
            // Display Minutes and Seconds (MM:SS)
            case (digit_select)
                2'b00: begin
                    anode         = 4'b1110; // Select Digit 0 (Rightmost - Second Ones)
                    current_digit = sec_ones;
                    dp            = 1'b1;    // Decimal point OFF
                end
                2'b01: begin
                    anode         = 4'b1101; // Select Digit 1 (Second Tens)
                    current_digit = sec_tens;
                    dp            = 1'b1;    // Decimal point OFF
                end
                2'b10: begin
                    anode         = 4'b1011; // Select Digit 2 (Minute Ones)
                    current_digit = min_ones;
                    dp            = 1'b0;    // Decimal point ON (acts as colon separator)
                end
                2'b11: begin
                    anode         = 4'b0111; // Select Digit 3 (Leftmost - Minute Tens)
                    current_digit = min_tens;
                    dp            = 1'b1;    // Decimal point OFF
                end
            endcase
        end
    end

    // Instantiate the 7-segment decoder to map the current_digit to the segments
    seven_seg_decoder decoder_inst (
        .bin_digit(current_digit),
        .seg(seg)
    );

endmodule
