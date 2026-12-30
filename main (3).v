
module toshiba_hdd_model (
    input clk,
    input reset,
    input read_enable,
    input write_enable,
    input [7:0] data_in,
    output reg [7:0] data_out,
    output reg read_status,
    output reg write_status
);

parameter CAPACITY_GB = 320;
parameter RPM = 5400;
parameter BUFFER_SIZE = 8;

reg [7:0] memory [0:15];
integer i;

always @(posedge clk or posedge reset)
begin
    if (reset)
    begin
        data_out <= 8'b0;
        read_status <= 0;
        write_status <= 0;
        for (i = 0; i < 16; i = i + 1)
            memory[i] <= 8'b0;
    end
    else
    begin
        read_status <= 0;
        write_status <= 0;

        if (write_enable)
        begin
            memory[0] <= data_in;
            write_status <= 1;
        end

        if (read_enable)
        begin
            data_out <= memory[0];
            read_status <= 1;
        end
    end
end

endmodule


module testbench;

reg clk, reset;
reg read_enable, write_enable;
reg [7:0] data_in;

wire [7:0] data_out;
wire read_status, write_status;

toshiba_hdd_model uut (
    .clk(clk),
    .reset(reset),
    .read_enable(read_enable),
    .write_enable(write_enable),
    .data_in(data_in),
    .data_out(data_out),
    .read_status(read_status),
    .write_status(write_status)
);

always #5 clk = ~clk;

initial begin
    clk = 0;
    reset = 1;
    read_enable = 0;
    write_enable = 0;
    data_in = 0;

    #10 reset = 0;

    // Write data
    #10 data_in = 8'hA5;
    write_enable = 1;

    #10 write_enable = 0;

    // Read data
    #10 read_enable = 1;

    #10 read_enable = 0;

    #10 $display("Read data = %h", data_out);
    $display("Read status = %b", read_status);

    #10 $finish;
end

endmodule



