`timescale 1ns/1ps

module tb1;
    reg  [31:0] a, b, instr;

    wire [31:0] alures, immout;
    wire zero, regwrite, memread, memwrite, memtoreg, alusrc, branch;
    wire [2:0] aluctrl;

    cu uctrl (
        .opcode(instr[6:0]), .funct3(instr[14:12]), .funct7_5(instr[30]),
        .regwrite(regwrite), .memread(memread), .memwrite(memwrite),
        .memtoreg(memtoreg), .alusrc(alusrc), .branch(branch),
        .aluctrl(aluctrl)
    );

    immgen uimm (.instr(instr), .immout(immout));

    alu ualu (.a(a), .b(b), .aluctrl(aluctrl),.result(alures), .zero(zero));

    initial begin
        // ADDI x1, x0, -5
        instr = 32'hFFB00093; a = 32'd10; b = 32'd5; #1;
        $display("imm=%0d, alu src=%b, reg wr=%b, alu res=%0d", $signed(immout), alusrc, regwrite, alures);

        // SW x2, 8(x1)
        instr = 32'h0020A423; #1;
        $display("imm=%0d, mem wr=%b, alu src=%b", $signed(immout), memwrite, alusrc);

        // BEQ x1, x2, -4
        instr = 32'hFE208EE3; a = 32'd7; b = 32'd7; #1;
        $display("imm=%0d, branch=%b, zero=%b", $signed(immout), branch, zero);

        // SUB x3, x1, x2
        instr = 32'h402081B3; a = 32'd20; b = 32'd8; #1;
        $display("reg wr=%b, alu src=%b, alu res=%0d, zero=%b", regwrite, alusrc, alures, zero);

        $finish;
    end
endmodule
