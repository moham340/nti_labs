module SR (
    input wire clk,
    input wire Reset_n,    
    output reg  [3:0] Shift_out   
);
    always @(posedge clk or negedge Reset_n) begin
        if (!Reset_n) begin
            Shift_out <= 4'b1000;
        end else begin
            Shift_out <= {Shift_out[0], Shift_out[3:1]}; 
        end
    end
endmodule


`timescale 1ns / 1ps

module SR_tb;
    reg clk;
    reg Reset_n;
    wire [3:0] Shift_out;
    SR uut (.clk(clk),  .Reset_n(Reset_n),.Shift_out(Shift_out)
    );
    always #5 clk = ~clk;
    initial begin
        clk = 0;
        Reset_n = 0; // Start with active reset
        repeat (2) @(negedge clk);
        Reset_n = 1;
        repeat (6) @(posedge clk);
        #2 Reset_n = 0; 
        #8 Reset_n = 1;
        repeat (4) @(posedge clk);
        $stop;
    end

    initial begin
        $monitor("Time = %0t ns | clk = %b | Reset_n = %b | Shift_out = %b", $time, clk, Reset_n, Shift_out);
    end

endmodule