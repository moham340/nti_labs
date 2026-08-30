`timescale 1ns/1ps 

module system_design_tb;
    int errors = 0;
    int checks = 0;

    task automatic check(input logic cond, input string msg);
        checks++;
        if (!cond) begin
            errors++;
            $display("[%0t] FAIL: %s", $time, msg);
        end else begin
            $display("[%0t] PASS: %s", $time, msg);
        end
    endtask

    // -------------------------------------------------------------------------
    // 1. Clock Divider Unit Test
    // -------------------------------------------------------------------------
    logic clkdiv_clk_in   = 0;
    logic clkdiv_reset_n  = 1; 
    logic clkdiv_clk_out;

    clk_div #(
        .CLK_IN_HZ  (1000),
        .CLK_OUT_HZ (4)
    ) u_clk_div_dut (
        .clk_in  (clkdiv_clk_in),
        .reset_n (clkdiv_reset_n),
        .clk_out (clkdiv_clk_out)
    );

    always #500 clkdiv_clk_in = ~clkdiv_clk_in;

    task automatic test_clk_div();
        $display("\n--- clk_div: unit test ---");
        clkdiv_reset_n = 0;
        repeat (4) @(posedge clkdiv_clk_in); #1;
        check(clkdiv_clk_out == 1'b0, "clk_div: clk_out held low during reset");
        
        clkdiv_reset_n = 1;
        repeat (125) @(posedge clkdiv_clk_in); #1;
        check(clkdiv_clk_out == 1'b1, "clk_div: clk_out toggled high after first half period");
        
        repeat (125) @(posedge clkdiv_clk_in); #1;
        check(clkdiv_clk_out == 1'b0, "clk_div: clk_out toggled low after second half period");
    endtask

    // -------------------------------------------------------------------------
    // 2. Up/Down Counter Unit Test
    // -------------------------------------------------------------------------
    logic udc_clk = 0;
    logic udc_reset_n = 1;  
    logic udc_enable = 0;
    logic udc_enable_up = 1;
    logic [3:0] udc_count;

    up_down_counter #(.WIDTH(4)) u_counter_dut (
        .clk       (udc_clk),
        .reset_n   (udc_reset_n),
        .enable    (udc_enable),
        .enable_up (udc_enable_up),
        .count     (udc_count)
    );

    always #5 udc_clk = ~udc_clk;

    task automatic test_up_down_counter();
        $display("\n--- up_down_counter: unit test ---");
        udc_reset_n = 0; udc_enable = 0;
        @(posedge udc_clk); #1;
        check(udc_count == 4'd0, "counter: reset drives count to 0");
        
        udc_reset_n = 1; udc_enable = 1; udc_enable_up = 1;
        repeat (3) @(posedge udc_clk); #1;
        check(udc_count == 4'd3, "counter: counts up correctly (0->3)");
        
        udc_enable_up = 0;
        repeat (2) @(posedge udc_clk); #1;
        check(udc_count == 4'd1, "counter: counts down correctly (3->1)");
        
        udc_enable = 0;
        repeat (2) @(posedge udc_clk); #1;
        check(udc_count == 4'd1, "counter: holds value when enable is low");
        
        udc_enable = 1; udc_enable_up = 1;
        @(posedge udc_clk); #1;
        udc_reset_n = 0; #1;
        check(udc_count == 4'd0, "counter: async reset clears count immediately");
        udc_reset_n = 1;
    endtask

    // -------------------------------------------------------------------------
    // 3. 7-Segment Decoder Unit Test
    // -------------------------------------------------------------------------
    logic [3:0] dec_bin;
    logic [6:0] dec_seg_n;

    bin_to_7seg_decoder u_decoder_dut (
        .bin   (dec_bin),
        .seg_n (dec_seg_n)
    );
 
    task automatic test_decoder();
        $display("\n--- bin_to_7seg_decoder: unit test ---");
        dec_bin = 4'h0; #1;
        check(dec_seg_n == 7'b1000000, "decoder: 0 maps to expected pattern");
        
        dec_bin = 4'h1; #1;
        check(dec_seg_n == 7'b1111001, "decoder: 1 maps to expected pattern");
        
        dec_bin = 4'h8; #1;
        check(dec_seg_n == 7'b0000000, "decoder: 8 lights all segments (active low = all 0)");
        
        dec_bin = 4'hF; #1;
        check(dec_seg_n == 7'b0001110, "decoder: F maps to expected pattern");
    endtask

    // -------------------------------------------------------------------------
    // 4. Shift Register Unit Test
    // -------------------------------------------------------------------------
    logic sr_clk = 0;
    logic sr_reset_n = 1;   
    logic sr_hold = 0;
    logic sr_serial_in = 0;
    logic [3:0] sr_shift_out;
 
    shift_register #(.WIDTH(4)) u_shift_reg_dut (
        .clk       (sr_clk),
        .reset_n   (sr_reset_n),
        .hold      (sr_hold),
        .serial_in (sr_serial_in),
        .shift_out (sr_shift_out)
    );

    always #5 sr_clk = ~sr_clk;

    task automatic test_shift_register();
        $display("\n--- shift_register: unit test ---");
        sr_reset_n = 0; sr_hold = 0; sr_serial_in = 0;
        @(posedge sr_clk); #1;
        check(sr_shift_out == 4'b0010, "shift_reg: async reset loads expected pattern (0010)");
        
        sr_reset_n = 1;
        sr_serial_in = 1;
        @(posedge sr_clk); #1;
        check(sr_shift_out == 4'b0101, "shift_reg: shifts in 1 correctly");
        
        sr_serial_in = 0;
        @(posedge sr_clk); #1;
        check(sr_shift_out == 4'b1010, "shift_reg: shifts in 0 correctly");
        
        sr_hold = 1;
        @(posedge sr_clk); #1;
        check(sr_shift_out == 4'b1010, "shift_reg: hold keeps value unchanged");
        
        sr_hold = 0;
        @(posedge sr_clk); #1;
        check(sr_shift_out == 4'b0100, "shift_reg: resumes shifting after hold released");
    endtask

    // -------------------------------------------------------------------------
    // 5. Top Integration Test
    // -------------------------------------------------------------------------
    logic top_clk_in = 0;
    logic top_reset_n = 1;   
    logic top_enable_up = 1;
    logic top_hold = 0;
    logic top_serial_in = 0;
    logic [6:0] top_seg_n;
    logic [3:0] top_leds_n;

    top #(
        .CLK_IN_HZ  (1000),
        .CLK_OUT_HZ (4)
    ) u_top_dut (
        .clk_in    (top_clk_in),
        .reset_n   (top_reset_n),
        .enable_up (top_enable_up),
        .hold      (top_hold),
        .serial_in (top_serial_in),
        .seg_n     (top_seg_n),
        .leds_n    (top_leds_n)
    );
 
    always #500 top_clk_in = ~top_clk_in; 

    task automatic test_top();
        $display("\n--- top: integration test ---");
        top_reset_n = 0; 
        repeat (4) @(posedge top_clk_in); #1;
        check(top_leds_n == ~4'b0010, "top: LEDs reflect shift register reset pattern (inverted)");
        check(top_leds_n !== 4'bxxxx, "top: LED output is fully known during reset");
        check(top_seg_n  !== 7'bxxxxxxx, "top: 7-seg output is fully known during reset");
        
        top_reset_n = 1;
        top_enable_up = 1;

        repeat (260) @(posedge top_clk_in); #1;
        check(top_leds_n !== 4'bxxxx, "top: LED output is driven (not X) after reset release");
        check(top_seg_n  !== 7'bxxxxxxx, "top: 7-seg output is driven (not X) after reset release");
        $display("[%0t] INFO: top count-driven seg_n = %b, leds_n = %b", $time, top_seg_n, top_leds_n);
    endtask

    initial begin
        $dumpfile("system_design_tb.vcd");
        $dumpvars(0, system_design_tb);
        
        test_clk_div();
        test_up_down_counter();
        test_decoder();
        test_shift_register();
        test_top();
        
        $display("\n=====================================================");
        if (errors == 0)
            $display("ALL TESTS PASSED (%0d checks)", checks);
        else
            $display("TESTS FAILED: %0d/%0d checks failed", errors, checks);
        $display("=====================================================\n");
 
        $finish;
    end
endmodule