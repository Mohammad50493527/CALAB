// ===== tb_Task1.v =====
`timescale 1ns/1ps
// Testbench for Task 1: ProgramCounter, PCAdder, BranchAdder, Mux2, ImmGen
module tb_Task1;
    reg         clk = 0, reset;
    reg  [31:0] pc_in;
    wire [31:0] pc_out, pc_plus4, br_target, mux_out, imm;
    reg  [31:0] br_pc, br_imm, m_in0, m_in1, instr;
    reg         m_sel;
    integer     errors = 0;

    ProgramCounter uPC  (.clk(clk), .reset(reset), .PC_in(pc_in), .PC_out(pc_out));
    PCAdder        uADD (.PC_in(pc_out), .PC_plus4(pc_plus4));
    BranchAdder    uBR  (.PC_in(br_pc), .Imm(br_imm), .BranchTarget(br_target));
    Mux2          uMUX (.in0(m_in0), .in1(m_in1), .sel(m_sel), .out(mux_out));
    ImmGen         uIMM (.Instruction(instr), .Imm(imm));

    always #5 clk = ~clk;

    task check(input [31:0] got, input [31:0] expected, input [127:0] name);
        begin
            if (got === expected)
                $display("PASS  %-14s got=0x%08h", name, got);
            else begin
                $display("FAIL  %-14s got=0x%08h expected=0x%08h", name, got, expected);
                errors = errors + 1;
            end
        end
    endtask

    initial begin
        $dumpfile("tb_Task1.vcd");
        $dumpvars(0, tb_Task1);

        // ---------- Program Counter + PC Adder ----------
        reset = 1; pc_in = 32'h0;
        #12 reset = 0;                       // release reset between clock edges
        check(pc_out, 32'h0, "PC reset");
        pc_in = 32'h4;      @(posedge clk); #1; check(pc_out, 32'h4,  "PC load 4");
        check(pc_plus4, 32'h8, "PCAdder 4+4");
        pc_in = 32'h100;    @(posedge clk); #1; check(pc_out, 32'h100, "PC load 0x100");
        check(pc_plus4, 32'h104, "PCAdder 0x100");
        reset = 1; #2;                       // async reset
        check(pc_out, 32'h0, "PC async rst");
        reset = 0;

        // ---------- Branch Adder ----------
        br_pc = 32'h40; br_imm = 32'h10;       #1; check(br_target, 32'h50, "Branch +16");
        br_pc = 32'h40; br_imm = 32'hFFFFFFFC; #1; check(br_target, 32'h3C, "Branch -4");

        // ---------- Mux2 ----------
        m_in0 = 32'hAAAA0000; m_in1 = 32'h0000BBBB;
        m_sel = 0; #1; check(mux_out, 32'hAAAA0000, "Mux sel=0");
        m_sel = 1; #1; check(mux_out, 32'h0000BBBB, "Mux sel=1");

        // ---------- ImmGen ----------
        instr = 32'h00402103; #1; check(imm, 32'h00000004, "I lw +4");
        instr = 32'hFFC02083; #1; check(imm, 32'hFFFFFFFC, "I lw -4");
        instr = 32'h00302423; #1; check(imm, 32'h00000008, "S sw 8");
        instr = 32'h00718463; #1; check(imm, 32'h00000008, "B beq +8");
        instr = 32'hFE000EE3; #1; check(imm, 32'hFFFFFFFC, "B beq -4");
        instr = 32'h002081B3; #1; check(imm, 32'h00000000, "R-type -> 0");

        $display("------------------------------------------");
        if (errors == 0) $display("ALL TASK 1 TESTS PASSED");
        else             $display("%0d TEST(S) FAILED", errors);
        #10 $finish;
    end
endmodule
