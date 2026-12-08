module debounce(
    input clk,
    input btn,
    output reg btn_pulse
);
reg [19:0] count = 0;
reg btn_d0 = 0, btn_d1 = 0;
reg btn_prev = 0;
always @(posedge clk) begin
    btn_d0 <= btn;
    btn_d1 <= btn_d0;
end
always @(posedge clk) begin
    if(btn_d1 != btn_prev) begin
        count <= 0;
        btn_pulse <= 0;
    end
    else if(count < 20'd999999) begin
        count <= count + 1;
        btn_pulse <= 0;
    end
    else begin
        btn_pulse <= btn_d1 & ~btn_prev;
        btn_prev <= btn_d1;
    end
end
endmodule