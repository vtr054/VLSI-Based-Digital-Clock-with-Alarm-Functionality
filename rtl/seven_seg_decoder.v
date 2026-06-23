// =============================================================================
// Module: seven_seg_decoder
// Description: Pure combinational decoder that converts a 4-bit input (0-9)
//              into active-low 7-segment display segment signals {a, b, c, d, e, f, g}.
//              0 = Segment ON, 1 = Segment OFF.
// =============================================================================

module seven_seg_decoder (
    input  wire [3:0] bin_digit, // 4-bit binary value (0-9)
    output reg  [6:0] seg        // Active-low segments {a, b, c, d, e, f, g}
);

    always @(*) begin
        case (bin_digit)
            4'h0:    seg = 7'b0000001; // "0"
            4'h1:    seg = 7'b1001111; // "1"
            4'h2:    seg = 7'b0010010; // "2"
            4'h3:    seg = 7'b0000110; // "3"
            4'h4:    seg = 7'b1001100; // "4"
            4'h5:    seg = 7'b0100100; // "5"
            4'h6:    seg = 7'b0100000; // "6"
            4'h7:    seg = 7'b0001111; // "7"
            4'h8:    seg = 7'b0000000; // "8"
            4'h9:    seg = 7'b0000100; // "9"
            default: seg = 7'b1111111; // All segments OFF for invalid input
        endcase
    end

endmodule
