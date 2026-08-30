`timescale 1ns/1ps
module clk_div #(
    parameter int CLK_IN_HZ = 50_000_000,
    parameter int CLK_OUT_HZ = 4
) (
    input logic clk_in,     
    input logic reset_n,    
    output logic clk_out    
);
    localparam int unsigned DIV_COUNT = CLK_IN_HZ / (CLK_OUT_HZ * 2);
    localparam int unsigned CNT_WIDTH = $clog2(DIV_COUNT);
    logic [CNT_WIDTH-1:0] count;
    always_ff @(posedge clk_in or negedge reset_n) begin
        if (!reset_n) begin
            count <= '0;
            clk_out <= 1'b0;
        end 
        else if (count == DIV_COUNT - 1)
        begin
            count <= '0;
            clk_out <= ~clk_out;
        end 
        else begin
            count <= count + 1'b1;
        end
    end
endmodule

module up_down_counter #(
    parameter int WIDTH = 4
) (
    input logic clk,        
    input logic reset_n,    
    input logic enable,    
    input logic enable_up, 
    output logic [WIDTH-1:0] count 
);
    always_ff @(posedge clk or negedge reset_n) begin
        if (!reset_n) begin
            count <= '0;
        end else if (enable) begin
            if (enable_up)
                count <= count + 1'b1;
            else
                count <= count - 1'b1;
        end
    end
endmodule

module bin_to_7seg_decoder (
    input logic [3:0] bin,     
    output logic [6:0] seg_n     
);
    always_comb begin
        unique case (bin)
            4'h0: seg_n = 7'b1000000;
            4'h1: seg_n = 7'b1111001;
            4'h2: seg_n = 7'b0100100;
            4'h3: seg_n = 7'b0110000;
            4'h4: seg_n = 7'b0011001;
            4'h5: seg_n = 7'b0010010;
            4'h6: seg_n = 7'b0000010;
            4'h7: seg_n = 7'b1111000;
            4'h8: seg_n = 7'b0000000;
            4'h9: seg_n = 7'b0010000;
            4'hA: seg_n = 7'b0001000;
            4'hB: seg_n = 7'b0000011;
            4'hC: seg_n = 7'b1000110;
            4'hD: seg_n = 7'b0100001;
            4'hE: seg_n = 7'b0000110;
            4'hF: seg_n = 7'b0001110;
            default: seg_n = 7'b1111111; 
        endcase
    end
endmodule
 
module shift_register #(
    parameter int WIDTH = 4
) (
    input logic clk,
    input logic reset_n,   
    input logic hold,      
    input logic serial_in, 
    output logic [WIDTH-1:0] shift_out 
);
    always_ff @(posedge clk or negedge reset_n) begin
        if (!reset_n) begin
            shift_out <= 4'b0010; 
        end 
        else if (!hold) begin
            shift_out <= {shift_out[WIDTH-2:0], serial_in};
        end
    end
endmodule
 
module top #(
    parameter int CLK_IN_HZ = 50_000_000,
    parameter int CLK_OUT_HZ = 4
) (
    input logic clk_in,
    input logic reset_n,
    input logic enable_up,
    input logic hold,
    input logic serial_in,
    output logic [6:0] seg_n,
    output logic [3:0] leds_n
);
    logic clk_4hz;
    logic [3:0] count;
    logic [3:0] shift_out;
    clk_div #( .CLK_IN_HZ  (CLK_IN_HZ), .CLK_OUT_HZ (CLK_OUT_HZ)
    ) u_clk_div ( .clk_in  (clk_in), .reset_n (reset_n), .clk_out (clk_4hz)
    );
    up_down_counter #( .WIDTH(4) ) 
    u_counter (.clk (clk_4hz), .reset_n (reset_n), .enable (1'b1), .enable_up (enable_up), .count (count)
    );
    bin_to_7seg_decoder u_decoder ( .bin (count), .seg_n (seg_n)
    );
    shift_register #( .WIDTH(4) )
    u_shift_reg ( .clk (clk_4hz), .reset_n (reset_n), .hold (hold), .serial_in (serial_in), .shift_out (shift_out)
    );
    assign leds_n = ~shift_out;
endmodule