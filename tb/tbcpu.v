`timescale 1ns/1ps

module tbcpu;

reg clk;
reg rst;
integer cycle;
integer fwdcount;
integer i;

cpu ucpu (.clk(clk), .rst(rst));

function [31:0] opname;
input [31:0] instr;
begin
    if (instr == 32'h00000013) begin
        opname = "NOP";
    end else begin
        case (instr[6:0])
            7'b0110011: begin
                case (instr[14:12])
                    3'b000: opname = instr[30] ? "SUB" : "ADD";
                    3'b111: opname = "AND";
                    3'b110: opname = "OR";
                    default: opname = "R?";
                endcase
            end
            7'b0010011: opname = "ADDI";
            7'b0000011: opname = "LW";
            7'b0100011: opname = "SW";
            7'b1100011: opname = "BEQ";
            default: opname = "???";
        endcase
    end
end
endfunction

always #5 clk = ~clk;

initial begin
    $dumpfile("cpu.vcd");
    $dumpvars(0, tbcpu);

    clk = 0;
    rst = 1;
    cycle = 0;
    fwdcount = 0;

    @(posedge clk);
    #1;
    rst = 0;

    $display("cyc | pc | IF | ID | EX | MEM | WB | fwdA | fwdB | br");
    while (cycle < 120 && ucpu.pc != 32'h00000050) begin
        cycle = cycle + 1;
        if (ucpu.forwarda != 2'b00 || ucpu.forwardb != 2'b00) begin
            fwdcount = fwdcount + 1;
        end
        $display("%0d | %02h | %s | %s | %s | %s | %s | %b | %b | %b", cycle, ucpu.pc[7:0], opname(ucpu.ifinstr), opname(ucpu.idinstr), opname(ucpu.exinstr), opname(ucpu.meminstr), opname(ucpu.wbinstr), ucpu.forwarda, ucpu.forwardb, ucpu.exbranchtaken);
        @(posedge clk);
        #1;
    end

    $display("total cycles=%0d", cycle);
    $display("forwarding events=%0d", fwdcount);
    $display("RAM Fibonacci Values:");
    for (i = 0; i < 6; i = i + 1) begin
        $display("RAM[%0d]=%0d", i * 4, ucpu.udmem.ram[i]);
    end

    $finish;
end

endmodule
