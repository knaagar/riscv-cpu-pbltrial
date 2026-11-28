`timescale 1ns/1ps

module tb2;

reg clk;
reg rst;
reg regwrite;
reg [4:0] rs1;
reg [4:0] rs2;
reg [4:0] rd;
reg [31:0] writedata;
wire [31:0] readdata1;
wire [31:0] readdata2;

reg [31:0] pc;
wire [31:0] instr;

reg memread;
reg memwrite;
reg [31:0] memaddr;
reg [31:0] memwdata;
wire [31:0] memrdata;

regfile urf (
    .clk(clk),
    .rst(rst),
    .regwrite(regwrite),
    .rs1(rs1),
    .rs2(rs2),
    .rd(rd),
    .writedata(writedata),
    .readdata1(readdata1),
    .readdata2(readdata2)
);

imem uimem (.addr(pc), .instr(instr));

dmem udmem (
    .clk(clk),
    .memread(memread),
    .memwrite(memwrite),
    .addr(memaddr),
    .writedata(memwdata),
    .readdata(memrdata)
);

always #5 clk = ~clk;

initial begin
    clk = 0;
    rst = 1;
    regwrite = 0;
    rs1 = 0;
    rs2 = 0;
    rd = 0;
    writedata = 0;
    pc = 0;
    memread = 0;
    memwrite = 0;
    memaddr = 0;
    memwdata = 0;

    @(posedge clk);
    #1;
    rst = 0;

    // Test WB to ID bypass and normal write on x2
    regwrite = 1;
    rd = 5'd2;
    writedata = 32'd99;
    rs1 = 5'd2;
    #1;
    $display("RF bypass x2=%0d (exp 99)", readdata1);
    @(posedge clk);
    #1;
    regwrite = 0;
    $display("RF stored x2=%0d (exp 99)", readdata1);

    // Test x0 hardwired to zero
    regwrite = 1;
    rd = 5'd0;
    writedata = 32'd123;
    rs1 = 5'd0;
    @(posedge clk);
    #1;
    regwrite = 0;
    $display("RF x0=%0d (exp 0)", readdata1);

    // Test imem word addressing (PC = 0, 4, 8)
    pc = 32'd0; #1; $display("imem[0]=%08h (exp 00500093)", instr);
    pc = 32'd4; #1; $display("imem[4]=%08h (exp 00a00113)", instr);
    pc = 32'd8; #1; $display("imem[8]=%08h (exp 002081b3)", instr);

    // Test dmem RAM write/read at address 4
    memwrite = 1;
    memaddr = 32'd4;
    memwdata = 32'd42;
    @(posedge clk);
    #1;
    memwrite = 0;
    memread = 1;
    #1;
    $display("dmem[4]=%0d (exp 42)", memrdata);

    // Test mmio write at address 0x100 (256)
    memread = 0;
    memwrite = 1;
    memaddr = 32'h00000100;
    memwdata = 32'd777;
    @(posedge clk);
    #1;

    $finish;
end

endmodule
