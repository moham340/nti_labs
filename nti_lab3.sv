module Up_Down_Counter #(
    parameter WIDTH = 4                      
) (
    input  wire clk,
    input  wire Reset_n,          
    input  wire Load_enable,      
    input  wire enable,           
    input  wire up,              
    input  wire [WIDTH-1:0] Load_value,       
    output reg  [WIDTH-1:0] Count             
);
    always @(posedge clk or negedge Reset_n) begin
        if (!Reset_n) begin
            Count <= {WIDTH{1'b0}};           
        end else if (Load_enable) begin
            Count <= Load_value;              
        end else if (enable) begin
            if (up)
                Count <= Count + 1'b1;        
            else
                Count <= Count - 1'b1;        
        end
    end
endmodule

`timescale 1ns / 1ps

module Up_Down_Counter_tb;
    parameter WIDTH = 4;
    reg clk;
    reg Reset_n;
    reg Load_enable;
    reg enable;
    reg up;
    reg [WIDTH-1:0] Load_value;
    wire [WIDTH-1:0] Count;
    // Instantiate Design Under Test (DUT)
    Up_Down_Counter #(
        .WIDTH(WIDTH)
    ) uut ( .clk(clk), .Reset_n(Reset_n), .Load_enable(Load_enable), .enable(enable), .up(up), .Load_value(Load_value),
     .Count(Count)
    );
    always #5 clk = ~clk;
    initial begin
        clk = 0;
        Reset_n = 0;
        Load_enable = 0;
        enable = 0;
        up = 1;
        Load_value = 4'd0;

        repeat (2) @(negedge clk);
        Reset_n = 1;

        @(negedge clk);
        Load_enable = 1;
        Load_value = 4'd10;

        @(negedge clk);
        Load_enable = 0;

        enable = 1;
        up = 1;
        repeat (3) @(posedge clk);

        @(negedge clk);
        up = 0;
        repeat (4) @(posedge clk);

        @(negedge clk);
        enable = 0;
        repeat (2) @(posedge clk);
        #3 Reset_n = 0; 
        #7 Reset_n = 1;

        repeat (2) @(posedge clk);
        $stop;
    end

    // Monitor Output
    initial begin
        $monitor("Time = %0t ns | Reset_n = %b | Load_en = %b | Load_val = %d | Enable = %b | UP = %b | Count = %d",
                 $time, Reset_n, Load_enable, Load_value, enable, up, Count);
    end

endmodule