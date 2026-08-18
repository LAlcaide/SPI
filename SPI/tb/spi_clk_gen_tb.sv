`timescale 1ns/1ps
`default_nettype none
module spi_clk_gen_tb;
    parameter int DIVIDER = 4;

    logic clk, reset, cpol, enable;
    logic sclk;

    int toggle_count;
    time last_toggle_time;

    spi_clk_gen #(.DIVIDER(DIVIDER)) DUT (
        .clk(clk), .reset(reset),
        .cpol(cpol), .enable(enable),
        .sclk(sclk)
    );

    task check(logic condition, string test_name);
        if(condition)
            $display("PASS %0s", test_name);
        else
            $display("FAIL %0s", test_name);
    endtask

    always #10 clk = ~clk;

    // Track sclk toggles and the gap between them
    always @(sclk) begin
        if(last_toggle_time != 0) begin
            automatic time gap = $time - last_toggle_time;
            check(gap == DIVIDER*20, "sclk toggle gap matches DIVIDER*clk_period");
        end
	if(enable) begin
		last_toggle_time = $time;
        	toggle_count++;
	end
    end

    initial begin
        clk = 0; reset = 1; cpol = 0; enable = 0;
        toggle_count = 0; last_toggle_time = 0;
        repeat(3) @(posedge clk);
        reset = 0;

        // CPOL=0: idle should be low
        @(posedge clk); #1;
	last_toggle_time = 0;
	toggle_count = 0;
        check(sclk == 1'b0, "sclk idles low when cpol=0, enable=0");

        // Enable a transfer, confirm toggling starts and idles correctly after 
        enable = 1;
        repeat(DIVIDER*8) @(posedge clk); 
        enable = 0;
        @(posedge clk); #1;
	last_toggle_time = 0;
        check(sclk == 1'b0, "sclk returns to idle (cpol=0) after enable drops");
	repeat(3) @(posedge clk);

        // CPOL=1: idle should be high
        cpol = 1;
        @(posedge clk); #1;
        check(sclk == 1'b1, "sclk idles high when cpol=1, enable=0");
	repeat(8) @(posedge clk);
        last_toggle_time = 0;
        enable = 1;
        repeat(DIVIDER*8) @(posedge clk);
        enable = 0;
        @(posedge clk); #1;
        check(sclk == 1'b1, "sclk returns to idle (cpol=1) after enable drops");

        $display("Total toggles observed: %0d", toggle_count);
        $stop;
    end
endmodule