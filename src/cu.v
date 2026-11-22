module cu (
    input wire [6:0] opcode,
    input wire [2:0] funct3,
    input wire funct7_5,
    output reg regwrite,
    output reg memread,
    output reg memwrite,
    output reg memtoreg,
    output reg alusrc,
    output reg branch,
    output reg [2:0] aluctrl
);

always @(*) begin
    regwrite = 1'b0;
    memread = 1'b0;
    memwrite = 1'b0;
    memtoreg = 1'b0;
    alusrc = 1'b0;
    branch = 1'b0;
    aluctrl = 3'b000;

    case (opcode)
        7'b0110011: begin
            regwrite = 1'b1;
            case (funct3)
                3'b000: aluctrl = funct7_5 ? 3'b001 : 3'b000;
                3'b111: aluctrl = 3'b010;
                3'b110: aluctrl = 3'b011;
                default: aluctrl = 3'b000;
            endcase
        end

        7'b0010011: begin
            regwrite = 1'b1;
            alusrc = 1'b1;
            case (funct3)
                3'b000: aluctrl = 3'b000;
                3'b111: aluctrl = 3'b010;
                3'b110: aluctrl = 3'b011;
                default: aluctrl = 3'b000;
            endcase
        end

        7'b0000011: begin
            regwrite = 1'b1;
            memread = 1'b1;
            memtoreg = 1'b1;
            alusrc = 1'b1;
            aluctrl = 3'b000;
        end

        7'b0100011: begin
            memwrite = 1'b1;
            alusrc = 1'b1;
            aluctrl = 3'b000;
        end

        7'b1100011: begin
            branch = 1'b1;
            aluctrl = 3'b001;
        end
    endcase
end
endmodule
