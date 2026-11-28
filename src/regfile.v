module regfile (
    input wire clk,
    input wire rst,
    input wire regwrite,
    input wire [4:0] rs1,
    input wire [4:0] rs2,
    input wire [4:0] rd,
    input wire [31:0] writedata,
    output wire [31:0] readdata1,
    output wire [31:0] readdata2
);

reg [31:0] regs [0:31];
integer i;

always @(posedge clk) begin
    if (rst) begin
        for (i = 0; i < 32; i = i+1) begin
            regs[i] <= 32'd0;
        end
    end else if (regwrite && (rd != 5'd0)) begin
        regs[rd] <= writedata;
    end
end

assign readdata1 = (rs1 == 5'd0) ? 32'd0 : (regwrite && (rd == rs1)) ? writedata : regs[rs1];
assign readdata2 = (rs2 == 5'd0) ? 32'd0 : (regwrite && (rd == rs2)) ? writedata : regs[rs2];

endmodule
