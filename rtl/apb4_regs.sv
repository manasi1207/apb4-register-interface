`timescale 1ns/1ps
// APB4 register bank: four 32-bit read/write registers with byte strobes.
module apb4_regs #(
    parameter integer WAIT_STATES = 2
)(
    input  wire        PCLK,
    input  wire        PRESETn,
    input  wire        PSEL,
    input  wire        PENABLE,
    input  wire [7:0]  PADDR,
    input  wire        PWRITE,
    input  wire [31:0] PWDATA,
    input  wire [3:0]  PSTRB,
    input  wire [2:0]  PPROT,
    output reg  [31:0] PRDATA,
    output wire        PREADY,
    output wire        PSLVERR
);
    localparam integer COUNT_W = WAIT_STATES < 1 ? 1 : $clog2(WAIT_STATES+1);
    reg [31:0] mem [0:3];
    reg busy;
    reg [COUNT_W-1:0] remaining;
    reg [7:0] addr_q;
    reg write_q;
    reg [31:0] data_q;
    reg [3:0] strb_q;
    wire valid_addr = (addr_q[7:4] == 4'b0) && (addr_q[1:0] == 2'b0);
    wire [1:0] word_index = addr_q[3:2];
    // PPROT is accepted but no privilege/security policy is implemented.
    assign PREADY  = PRESETn && busy && PSEL && PENABLE && (remaining == 0);
    assign PSLVERR = PREADY && !valid_addr;
    always @* begin
        PRDATA = 32'h0;
        if (PREADY && valid_addr && !write_q) PRDATA = mem[word_index];
    end
    integer i;
    always @(posedge PCLK or negedge PRESETn) begin
        if (!PRESETn) begin
            busy <= 0;
            remaining <= 0;
            addr_q <= 0;
            write_q <= 0;
            data_q <= 0;
            strb_q <= 0;
            for (i=0; i<4; i=i+1) mem[i] <= 0;
        end else if (PSEL && !PENABLE) begin
            busy <= 1;
            remaining <= WAIT_STATES;
            addr_q <= PADDR;
            write_q <= PWRITE;
            data_q <= PWDATA;
            strb_q <= PSTRB;
        end else if (busy && PSEL && PENABLE) begin
            if (remaining != 0) remaining <= remaining - 1'b1;
            else begin
                busy <= 0;
                if (valid_addr && write_q)
                    for (i=0; i<4; i=i+1)
                        if (strb_q[i]) mem[word_index][8*i +: 8] <= data_q[8*i +: 8];
            end
        end else begin
            busy <= 0;
            remaining <= 0;
        end
    end
endmodule
