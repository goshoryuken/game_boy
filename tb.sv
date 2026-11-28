module counter_tb;

    logic clk;
    logic rst;
    logic [7:0] count;
    logic en;
    logic [7:0] expected;
    localparam CLK_PERIOD = 10;

    counter dut (
        .en(en),
        .clk(clk),
        .rst(rst),
        .count(count)
    );

    //clk gen
    initial begin
        clk = 1'b0;
        forever #(CLK_PERIOD / 2) clk = ~clk;

    end

    //scoreboard

    always_ff @(posedge clk) begin
        if (rst)
            expected <= 8'h00;
        else if (en)
            expected <= expected + 8'd1;
    end

    always @(posedge clk) begin
        #1;
        assert (count === expected)
            else $error("[%0t] MISMATCH! expected: %0d (0x%0h), got %0d (0x%0h)",
            $time, expected, expected, count, count);
    end

    initial begin

        $dumpfile("counter_8bit.fst");
        $dumpvars(0, counter_tb);

        //initialize n add reset
        rst = 1'b0;
        en = 1'b0;
        repeat (2) @(posedge clk);

        //releaste reset and test hold (en = 0)
        rst <= 1'b1;
        repeat (3) @(posedge clk);

        //test count = overflow rollover 
        en <= 1'b1;
        repeat (260) @(posedge clk);

        //test mid count reset
        rst <= 1'b0;
        repeat (2) @(posedge clk);

        $display("test passed");
        $finish;

        
    end


endmodule