module debouncer (
    input  wire clk,
    input  wire pbin,
    output wire pbout
);

    reg [19:0] counter = 0;
    reg        state   = 0;

    always @(posedge clk) begin
        if (pbin !== state) begin
            counter <= counter + 1'b1;
            if (counter == 20'hFFFFF) begin
                state   <= pbin;
                counter <= 0;
            end
        end
        else
            counter <= 0;
    end

    assign pbout = state;

endmodule