module gray_to_7seg (
    input  logic [3:0] gray_in,
    output logic [6:0] seg_out
);
    logic [3:0] gray_internal;
    logic [3:0] binary;
    logic [6:0] seg_internal;

    // Input NOT Gate
    assign gray_internal = ~gray_in;

    // G - to - B
    assign binary[3] = gray_internal[3];
    assign binary[2] = gray_internal[3] ^ gray_internal[2];
    assign binary[1] = gray_internal[3] ^ gray_internal[2] ^ gray_internal[1];
    assign binary[0] = gray_internal[3] ^ gray_internal[2] ^
                       gray_internal[1] ^ gray_internal[0];

    // B - to - 7s
    // seg_internal = {a,b,c,d,e,f,g}
    always_comb begin
        case (binary)
            4'h0: seg_internal = 7'b1111110;
            4'h1: seg_internal = 7'b0110000;
            4'h2: seg_internal = 7'b1101101;
            4'h3: seg_internal = 7'b1111001;
            4'h4: seg_internal = 7'b0110011;
            4'h5: seg_internal = 7'b1011011;
            4'h6: seg_internal = 7'b1011111;
            4'h7: seg_internal = 7'b1110000;
            4'h8: seg_internal = 7'b1111111;
            4'h9: seg_internal = 7'b1111011;
            4'hA: seg_internal = 7'b1110111;
            4'hB: seg_internal = 7'b0011111;
            4'hC: seg_internal = 7'b1001110;
            4'hD: seg_internal = 7'b0111101;
            4'hE: seg_internal = 7'b1001111;
            4'hF: seg_internal = 7'b1000111;
            default: seg_internal = 7'b0000000;
        endcase
    end
    // Output NOT Gate
    assign seg_out = ~seg_internal;

endmodule

module tb_gray_to_7seg;
    logic [3:0] gray_in;
    logic [6:0] seg_out;
    logic [3:0] expected_binary;
    logic [6:0] expected_seg;
    // DUT
    gray_to_7seg DUT (
        .gray_in (gray_in),
        .seg_out (seg_out)
    );
    initial begin

        for (int i = 0; i < 16; i++) begin
            expected_binary = i[3:0];

            gray_in = ~((expected_binary) ^
                        (expected_binary >> 1));

            #10;

            $display(
                "Binary = %h | Gray = %b | gray_in = %b | 7-Seg = %b",
                expected_binary,
                (expected_binary ^ (expected_binary >> 1)),
                gray_in,
                seg_out
            );

        end

        $finish;
    end

endmodule