module fan_rpm(
    input clk, sensor, tick,
    input [7:0] weight,
    output pwm,
    output reg [15:0] target,
    output reg [7:0] capacitance
);

reg [11:0] pulses = 0;
reg [7:0] duty = 0;
reg [7:0] count = 0;
reg old = 0;

always @(*) begin
    if (weight < 50) begin
        target = 900;
        capacitance = 2;
    end
    else if (weight < 100) begin
        target = 1200;
        capacitance = 3;
    end
    else begin
        target = 1500;
        capacitance = 4;
    end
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

 
