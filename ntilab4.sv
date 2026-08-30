module div_4 #(
    parameter i = 2
) (
    input wire clk_in,
    input wire rst,
    output wire clk_out
);
    reg [i-1:0] counter;
    always @(negedge clk_in or negedge rst) begin
        if (!rst)
            counter <= 0;
        else
            counter <= counter + 1'b1;
    end
    assign clk_out = counter[i-1];
endmodule

`timescale 1ns / 1ps

module div_4_tb;
    parameter i = 2;
    reg clk_in;
    reg rst;
    wire clk_out;

    div_4 #( .i(i) ) uut ( .clk_in(clk_in), .rst(rst), .clk_out(clk_out)
    );

    always #5 clk_in = ~clk_in;

    initial begin
        clk_in = 0;
        rst = 0;
        #15;
        rst = 1;
        #200;
        rst = 0;
        #12;
        rst = 1;
        #100
        $finish;
    end

endmodule