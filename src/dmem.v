module dmem (
    input wire clk,
    input wire memread,
    input wire memwrite,
    input wire [31:0] addr,
    input wire [31:0] writedata,
    output wire [31:0] readdata
);

reg [31:0] ram [0:63];
integer i;

initial begin
    for (i = 0; i < 64; i = i+1) begin
        ram[i] = 32'd0;
    end
end

always @(posedge clk) begin
    if (memwrite) begin
        if (addr == 32'h00000100) begin
            $display("[mmio out] %0d (0x%08h)", $signed(writedata), writedata);
        end else begin
            ram[addr[7:2]] <= writedata;
        end
    end
end

assign readdata = memread ? ram[addr[7:2]] : 32'd0;

endmodule
