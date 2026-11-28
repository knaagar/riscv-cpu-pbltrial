module forward (
    input wire [4:0] exrs1,
    input wire [4:0] exrs2,
    input wire [4:0] memrd,
    input wire memregwrite,
    input wire [4:0] wbrd,
    input wire wbregwrite,
    output reg [1:0] forwarda,
    output reg [1:0] forwardb
);

always @(*) begin
    if (memregwrite && (memrd != 5'd0) && (memrd == exrs1)) begin
        forwarda = 2'b10;
    end 
    else if (wbregwrite && (wbrd != 5'd0) && (wbrd == exrs1)) begin
        forwarda = 2'b01;
    end 
    else begin
        forwarda = 2'b00;
    end

    if (memregwrite && (memrd != 5'd0) && (memrd == exrs2)) begin
        forwardb = 2'b10;
    end 
    else if (wbregwrite && (wbrd != 5'd0) && (wbrd == exrs2)) begin
        forwardb = 2'b01;
    end 
    else begin
        forwardb = 2'b00;
    end
end

endmodule
