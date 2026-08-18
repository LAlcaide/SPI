`default_nettype none
module spi_clk_gen #(
    parameter int DIVIDER = 4
)(
    input  wire clk, reset,
    input  wire cpol,
    input  wire enable,
    output logic sclk
);
    logic [7:0] tick_counter;
    logic sclk_tick;

    always_ff @(posedge clk) begin
        if(reset || !enable)
         	{tick_counter, sclk_tick} <= 0;
        else begin
            if(tick_counter >= DIVIDER-1) begin
                sclk_tick    <= 1;
                tick_counter <= 0;
            end
            else begin
                sclk_tick    <= 0;
                tick_counter <= tick_counter + 1;
            end
        end
    end

    always_ff @(posedge clk) begin
        if(reset)
            sclk <= cpol;
        else if(!enable)
            sclk <= cpol;
        else if(sclk_tick)
            sclk <= ~sclk;
    end

endmodule

