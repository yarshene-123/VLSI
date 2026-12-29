module fan_rpm(
    input clk,
    input sensor,
    input tick,
    input [1:0] fan_size,
    output pwm,
    output reg [15:0] target,
    output reg [7:0] capacitance
);

reg [11:0] pulses = 0;
reg [7:0] duty = 0;
reg [7:0] count = 0;
reg old = 0;

always @(*)begin
case (fan_size)
    2'b00: begin
        target = 900;
        capacitance = 2;
    end

    2'b01: begin
        target = 1200;
        capacitance = 3;
    end

    2'b10: begin
        target = 1500;
        capacitance = 4;
    end

        default: begin
    target = 0;
    capacitance = 0;
    end

endcase
end


always @(posedge clk) begin

    old <= sensor;
    count <= count + 1;

    if (sensor && !old)
        pulses <= pulses + 1;

    if (tick) begin

        if (pulses * 30 < target && duty <= 250)
            duty <= duty + 5;
        else if (pulses * 30 > target && duty >= 5)
            duty <= duty - 5;

        pulses <= 0;

    end

end

assign pwm = (count < duty);

endmodule

 
