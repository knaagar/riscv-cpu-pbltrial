module cpu (
    input wire clk,
    input wire rst
);

// Instruction Fetch Stage
reg [31:0] pc;
wire [31:0] pcplus4;
wire [31:0] pcnext;
wire [31:0] ifinstr;

// IF/ID Pipeline regs
reg [31:0] idpc;
reg [31:0] idinstr;

// Instruction Decode Stage
wire [4:0] idrs1;
wire [4:0] idrs2;
wire [4:0] idrd;
wire [31:0] idrdata1;
wire [31:0] idrdata2;
wire [31:0] idimm;
wire idregwrite;
wire idmemread;
wire idmemwrite;
wire idmemtoreg;
wire idalusrc;
wire idbranch;
wire [2:0] idaluctrl;

// ID/EX Pipeline
reg [31:0] expc;
reg [31:0] exrdata1;
reg [31:0] exrdata2;
reg [31:0] eximm;
reg [4:0] exrs1;
reg [4:0] exrs2;
reg [4:0] exrd;
reg exregwrite;
reg exmemread;
reg exmemwrite;
reg exmemtoreg;
reg exalusrc;
reg exbranch;
reg [2:0] exaluctrl;
reg [31:0] exinstr;

// Execute Stage
wire [31:0] exalub;
wire [31:0] exalures;
wire exzero;
wire [31:0] exbranchtarget;
wire exbranchtaken;
wire [1:0] forwarda;
wire [1:0] forwardb;
reg [31:0] exalua;
reg [31:0] exalubpre;

// EX/MEM Pipeline
reg [31:0] memalures;
reg [31:0] memwdata;
reg [4:0] memrd;
reg memregwrite;
reg memmemread;
reg memmemwrite;
reg memmemtoreg;
reg [31:0] meminstr;

// Memory Access Stage
wire [31:0] memrdata;

// MEM/WB Pipeline
reg [31:0] wbmemdata;
reg [31:0] wbalures;
reg [4:0] wbrd;
reg wbregwrite;
reg wbmemtoreg;
reg [31:0] wbinstr;

// Write Back Stage
wire [31:0] wbdata;

// Stage 1 IF
assign pcplus4 = pc + 32'd4;
assign pcnext = exbranchtaken ? exbranchtarget : pcplus4;

always @(posedge clk) begin
    if (rst) begin
        pc <= 32'd0;
    end else begin
        pc <= pcnext;
    end
end

imem uimem (
    .addr(pc),
    .instr(ifinstr)
);

// IF/ID pipeline register
always @(posedge clk) begin
    if (rst) begin
        idpc <= 32'd0;
        idinstr <= 32'h00000013;
    end else begin
        idpc <= pc;
        idinstr <= ifinstr;
    end
end

// Stage 2 ID
assign idrs1 = idinstr[19:15];
assign idrs2 = idinstr[24:20];
assign idrd = idinstr[11:7];

cu ucu (
    .opcode(idinstr[6:0]),
    .funct3(idinstr[14:12]),
    .funct7_5(idinstr[30]),
    .regwrite(idregwrite),
    .memread(idmemread),
    .memwrite(idmemwrite),
    .memtoreg(idmemtoreg),
    .alusrc(idalusrc),
    .branch(idbranch),
    .aluctrl(idaluctrl)
);

immgen uimm (
    .instr(idinstr),
    .immout(idimm)
);

regfile urf (
    .clk(clk),
    .rst(rst),
    .regwrite(wbregwrite),
    .rs1(idrs1),
    .rs2(idrs2),
    .rd(wbrd),
    .writedata(wbdata),
    .readdata1(idrdata1),
    .readdata2(idrdata2)
);

// ID/EX pipeline register
always @(posedge clk) begin
    if (rst) begin
        expc <= 32'd0;
        exrdata1 <= 32'd0;
        exrdata2 <= 32'd0;
        eximm <= 32'd0;
        exrs1 <= 5'd0;
        exrs2 <= 5'd0;
        exrd <= 5'd0;
        exregwrite <= 1'b0;
        exmemread <= 1'b0;
        exmemwrite <= 1'b0;
        exmemtoreg <= 1'b0;
        exalusrc <= 1'b0;
        exbranch <= 1'b0;
        exaluctrl <= 3'b000;
        exinstr <= 32'h00000013;
    end else begin
        expc <= idpc;
        exrdata1 <= idrdata1;
        exrdata2 <= idrdata2;
        eximm <= idimm;
        exrs1 <= idrs1;
        exrs2 <= idrs2;
        exrd <= idrd;
        exregwrite <= idregwrite;
        exmemread <= idmemread;
        exmemwrite <= idmemwrite;
        exmemtoreg <= idmemtoreg;
        exalusrc <= idalusrc;
        exbranch <= idbranch;
        exaluctrl <= idaluctrl;
        exinstr <= idinstr;
    end
end

// Stage 3 EX
forward ufwd (
    .exrs1(exrs1),
    .exrs2(exrs2),
    .memrd(memrd),
    .memregwrite(memregwrite),
    .wbrd(wbrd),
    .wbregwrite(wbregwrite),
    .forwarda(forwarda),
    .forwardb(forwardb)
);

always @(*) begin
    case (forwarda)
        2'b10: exalua = memalures;
        2'b01: exalua = wbdata;
        default: exalua = exrdata1;
    endcase

    case (forwardb)
        2'b10: exalubpre = memalures;
        2'b01: exalubpre = wbdata;
        default: exalubpre = exrdata2;
    endcase
end

assign exalub = exalusrc ? eximm : exalubpre;
assign exbranchtarget = expc + eximm;
assign exbranchtaken = exbranch & exzero;

alu ualu (
    .a(exalua),
    .b(exalub),
    .aluctrl(exaluctrl),
    .result(exalures),
    .zero(exzero)
);

// EX/MEM pipeline register
always @(posedge clk) begin
    if (rst) begin
        memalures <= 32'd0;
        memwdata <= 32'd0;
        memrd <= 5'd0;
        memregwrite <= 1'b0;
        memmemread <= 1'b0;
        memmemwrite <= 1'b0;
        memmemtoreg <= 1'b0;
        meminstr <= 32'h00000013;
    end 
    else begin
        memalures <= exalures;
        memwdata <= exalubpre;
        memrd <= exrd;
        memregwrite <= exregwrite;
        memmemread <= exmemread;
        memmemwrite <= exmemwrite;
        memmemtoreg <= exmemtoreg;
        meminstr <= exinstr;
    end
end

// Stage 4 MEM
dmem udmem (
    .clk(clk),
    .memread(memmemread),
    .memwrite(memmemwrite),
    .addr(memalures),
    .writedata(memwdata),
    .readdata(memrdata)
);

// MEM/WB pipeline register
always @(posedge clk) begin
    if (rst) begin
        wbmemdata <= 32'd0;
        wbalures <= 32'd0;
        wbrd <= 5'd0;
        wbregwrite <= 1'b0;
        wbmemtoreg <= 1'b0;
        wbinstr <= 32'h00000013;
    end else begin
        wbmemdata <= memrdata;
        wbalures <= memalures;
        wbrd <= memrd;
        wbregwrite <= memregwrite;
        wbmemtoreg <= memmemtoreg;
        wbinstr <= meminstr;
    end
end

// Stage 5 WB
assign wbdata = wbmemtoreg ? wbmemdata : wbalures;

endmodule
