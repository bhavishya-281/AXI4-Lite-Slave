`timescale 1ns/1ps
module tb_axi_lite_regs;
    logic aclk=0, aresetn=0;
    logic [7:0] s_axi_awaddr=0,s_axi_araddr=0;
    logic s_axi_awvalid=0,s_axi_wvalid=0,s_axi_arvalid=0,s_axi_bready=0,s_axi_rready=0;
    logic [31:0] s_axi_wdata=0,status=32'h12345678;
    logic [3:0] s_axi_wstrb=0;
    wire s_axi_awready,s_axi_wready,s_axi_arready,s_axi_bvalid,s_axi_rvalid;
    wire [1:0] s_axi_bresp,s_axi_rresp;
    wire [31:0] s_axi_rdata,control,scratch0,scratch1;
    always #5 aclk=~aclk;
    axi_lite_regs dut(.*);
    task automatic aw(input [7:0] addr,input integer delay_cycles);
      repeat(delay_cycles) @(negedge aclk);
      @(negedge aclk); s_axi_awaddr=addr; s_axi_awvalid=1;
      do @(posedge aclk); while(!s_axi_awready);
      @(negedge aclk); s_axi_awvalid=0;
    endtask
    task automatic wd(input [31:0] data,input [3:0] mask,input integer delay_cycles);
      repeat(delay_cycles) @(negedge aclk);
      @(negedge aclk); s_axi_wdata=data; s_axi_wstrb=mask; s_axi_wvalid=1;
      do @(posedge aclk); while(!s_axi_wready);
      @(negedge aclk); s_axi_wvalid=0;
    endtask
    task automatic write_reg(input [7:0] addr,input [31:0] data,input [3:0] mask,input integer ad,dd,input [1:0] resp);
      fork aw(addr,ad); wd(data,mask,dd); join
      wait(s_axi_bvalid); @(negedge aclk);
      repeat(3) begin
          if(!s_axi_bvalid || s_axi_bresp!==resp) $fatal(1,"B channel hold/resp");
          @(negedge aclk);
      end
      s_axi_bready=1; @(negedge aclk); s_axi_bready=0;
    endtask
    task automatic read_reg(input [7:0] addr,input [31:0] data,input [1:0] resp);
      @(negedge aclk); s_axi_araddr=addr; s_axi_arvalid=1;
      do @(posedge aclk); while(!s_axi_arready);
      @(negedge aclk); s_axi_arvalid=0;
      wait(s_axi_rvalid); @(negedge aclk);
      repeat(3) begin
          if(!s_axi_rvalid || s_axi_rresp!==resp || s_axi_rdata!==data) $fatal(1,"R channel mismatch addr %h",addr);
          @(negedge aclk);
      end
      s_axi_rready=1; @(negedge aclk); s_axi_rready=0;
    endtask
    initial begin
      $dumpfile("axi.vcd"); $dumpvars(0,tb_axi_lite_regs);
      repeat(4) @(negedge aclk); aresetn=1;
      write_reg(0,32'hdeadbeef,4'hf,0,4,0);
      write_reg(0,32'h11223344,4'b0101,5,0,0);
      read_reg(0,32'hde22be44,0);
      read_reg(4,32'h12345678,0);
      write_reg(4,0,15,0,0,2);
      write_reg(8,32'hcafe1234,15,0,0,0);
      read_reg(8,32'hcafe1234,0);
      write_reg(12,32'habcdabcd,15,0,0,0);
      read_reg(12,32'habcdabcd,0);
      read_reg(1,0,2);
      $display("PASS: AXI AW/W skew, strobes, address errors and backpressure"); $finish;
    end
    initial #100000 $fatal(1,"timeout");
endmodule
