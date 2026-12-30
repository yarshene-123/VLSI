
module toshiba_hdd_model (
    input clk,
    input reset,
    input post_data,
    input get_data,
    input [3:0] address,
    input [7:0] data_in,
    output reg [7:0] data_out,
    output reg post_status,
    output reg get_status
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
        data_out <= 0;
        post_status <= 0;
        get_status <= 0;

        for (i = 0; i < 16; i = i + 1)
            memory[i] <= 0;
    end
    else
    begin
        post_status <= 0;
        get_status <= 0;

        // WRITE operation
        if (post_data)
        begin
            memory[address] <= data_in;
            post_status <= 1;
        end

        // READ operation
        if (get_data)
        begin
            data_out <= memory[address];
            get_status <= 1;
        end
    end
end

endmodule


module testbench;

reg clk, reset;
reg post_data, get_data;
reg [3:0] address;
reg [7:0] data_in;

wire [7:0] data_out;
wire post_status, get_status;

toshiba_hdd_model uut (
    .clk(clk),
    .reset(reset),
    .post_data(post_data),
    .get_data(get_data),
    .address(address),
    .data_in(data_in),
    .data_out(data_out),
    .post_status(post_status),
    .get_status(get_status)
);

always #5 clk = ~clk;

initial
begin
    clk = 0;
    reset = 1;
    post_data = 0;
    get_data = 0;
    address = 0;
    data_in = 0;

    #10 reset = 0;

    // Write data A5 into address 0
    #5;
    address = 0;
    data_in = 8'hA5;
    post_data = 1;
    get_data = 0;

    // Read address 0 and write address 1 together
    #10;
    address = 1;
    data_in = 8'h3C;
    post_data = 1;
    get_data = 1;

    #10;
    post_data = 0;
    get_data = 0;

    // Read address 1
    #10;
    address = 1;
    get_data = 1;

    #10;
    get_data = 0;

    #1;
    $display("READ DATA = %h", data_out);
    $display("POST STATUS = %b", post_status);
    $display("GET STATUS = %b", get_status);

    #10 $finish;
end
endmodule



