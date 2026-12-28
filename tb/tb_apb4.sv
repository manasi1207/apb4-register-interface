`timescale 1ns/1ps
module tb_apb4;
    parameter integer WAIT_STATES=2;
    reg clk=0; always #5 clk=~clk;
    reg rst_n=0, sel=0, enable=0, write_en=0;
    reg [7:0] addr=0;
    reg [31:0] wdata=0;
    reg [3:0] strb=0;
    reg [2:0] prot=0;
    wire [31:0] rdata;
    wire ready, err;
    apb4_regs #(.WAIT_STATES(WAIT_STATES)) dut(
       .PCLK(clk),.PRESETn(rst_n),.PSEL(sel),.PENABLE(enable),.PADDR(addr),
       .PWRITE(write_en),.PWDATA(wdata),.PSTRB(strb),.PPROT(prot),
       .PRDATA(rdata),.PREADY(ready),.PSLVERR(err));
    reg [31:0] expected [0:3];
    integer transactions=0, n, j, seed=32'h47ef102a;
    reg [31:0] rand_data;
    reg [7:0] rand_addr;
    reg [3:0] rand_strb;
    reg rand_write;
    task automatic transfer(input [7:0] a, input bit wr, input [31:0] d, input [3:0] s);
        integer stalls,k,idx;
        reg legal;
        begin
            legal=(a[7:4]==0 && a[1:0]==0);
            idx=a[3:2];
            @(negedge clk); sel=1; enable=0; addr=a; write_en=wr; wdata=d; strb=wr?s:0;
            #1; if (ready || err) $fatal(1,"Ready/error asserted during SETUP");
            @(negedge clk); enable=1; stalls=0;
            @(posedge clk);
            while (!ready) begin
                if(err) $fatal(1,"Error asserted before completion");
                stalls=stalls+1;
                if(stalls>WAIT_STATES+2) $fatal(1,"Transfer timed out");
                @(posedge clk);
            end
            if(stalls!=WAIT_STATES) $fatal(1,"Wrong wait count: %0d",stalls);
            if(err !== !legal) $fatal(1,"Wrong PSLVERR addr=%h",a);
            if(legal && !wr && rdata !== expected[idx])
                $fatal(1,"Read mismatch %h actual=%h expected=%h",a,rdata,expected[idx]);
            if(!legal && rdata !== 0) $fatal(1,"Invalid read returned nonzero");
            if(legal && wr) for(k=0;k<4;k=k+1)
                if(s[k]) expected[idx][8*k +: 8]=d[8*k +: 8];
            transactions=transactions+1;
            // Complete transfer; PSEL remains high until next setup (back-to-back).
            #1;
        end
    endtask
    initial begin
        $dumpfile("build/apb4.vcd"); $dumpvars(0,tb_apb4);
        for(n=0;n<4;n=n+1) expected[n]=0;
        repeat(2) @(negedge clk); rst_n=1;
        for(n=0;n<4;n=n+1) transfer(n*4,0,0,0);
        transfer(0,1,32'hAABBCCDD,4'b1111);
        transfer(0,1,32'h11223344,4'b0101);
        transfer(0,0,0,0);
        transfer(0,1,32'hFFFFFFFF,4'b0000);
        transfer(0,0,0,0);
        transfer(8'h0d,1,32'hDEADBEEF,4'hF);
        transfer(8'h10,0,0,0);
        transfer(8'hfc,1,32'hDEADBEEF,4'hF);
        for(n=0;n<4;n=n+1) transfer(n*4,0,0,0);
        for(j=0;j<200;j=j+1) begin
            rand_data=$random(seed); rand_strb=$random(seed); rand_write=$random(seed);
            rand_addr=(j%5==0)?8'h21:((($random(seed)&3)<<2));
            transfer(rand_addr,rand_write,rand_data,rand_strb);
        end
        for(n=0;n<4;n=n+1) transfer(n*4,0,0,0);
        @(negedge clk); sel=0; enable=0; rst_n=0;
        repeat(2) @(negedge clk);rst_n=1;
        for(n=0;n<4;n=n+1) expected[n]=0;
        for(n=0;n<4;n=n+1) transfer(n*4,0,0,0);
        @(negedge clk);sel=0;enable=0;
        #1; if(ready || err) $fatal(1,"Idle outputs incorrect");
        $display("PASS: %0d APB transfers, WAIT_STATES=%0d",transactions,WAIT_STATES);
        $finish;
    end
    initial begin #200000; $fatal(1,"Global timeout"); end
endmodule
