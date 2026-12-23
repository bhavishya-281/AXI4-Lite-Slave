`timescale 1ns/1ps
module axi_lite_regs (
    input logic aclk, aresetn,
    input logic [7:0] s_axi_awaddr,
    input logic s_axi_awvalid,
    output logic s_axi_awready,
    input logic [31:0] s_axi_wdata,
    input logic [3:0] s_axi_wstrb,
    input logic s_axi_wvalid,
    output logic s_axi_wready,
    output logic [1:0] s_axi_bresp,
    output logic s_axi_bvalid,
    input logic s_axi_bready,
    input logic [7:0] s_axi_araddr,
    input logic s_axi_arvalid,
    output logic s_axi_arready,
    output logic [31:0] s_axi_rdata,
    output logic [1:0] s_axi_rresp,
    output logic s_axi_rvalid,
    input logic s_axi_rready,
    input logic [31:0] status,
    output logic [31:0] control, scratch0, scratch1
);
    localparam OKAY=2'b00, SLVERR=2'b10;
    logic aw_pending,w_pending;
    logic [7:0] awaddr;
    logic [31:0] wdata;
    logic [3:0] wstrb;
    integer i;
    assign s_axi_awready=aresetn && !aw_pending && !s_axi_bvalid;
    assign s_axi_wready=aresetn && !w_pending && !s_axi_bvalid;
    assign s_axi_arready=aresetn && !s_axi_rvalid;
    always_ff @(posedge aclk) begin
        if (!aresetn) begin
            aw_pending<=0; w_pending<=0; s_axi_bvalid<=0; s_axi_bresp<=0;
            awaddr<=0; wdata<=0; wstrb<=0;
            control<=0; scratch0<=0; scratch1<=0;
        end else begin
            if(s_axi_awready && s_axi_awvalid) begin aw_pending<=1; awaddr<=s_axi_awaddr; end
            if(s_axi_wready && s_axi_wvalid) begin w_pending<=1; wdata<=s_axi_wdata; wstrb<=s_axi_wstrb; end
            if(s_axi_bvalid && s_axi_bready) s_axi_bvalid<=0;
            if(aw_pending && w_pending && !s_axi_bvalid) begin
                aw_pending<=0; w_pending<=0; s_axi_bvalid<=1; s_axi_bresp<=OKAY;
                case(awaddr)
                  8'h00: for(i=0;i<4;i=i+1) if(wstrb[i]) control[i*8+:8]<=wdata[i*8+:8];
                  8'h08: for(i=0;i<4;i=i+1) if(wstrb[i]) scratch0[i*8+:8]<=wdata[i*8+:8];
                  8'h0c: for(i=0;i<4;i=i+1) if(wstrb[i]) scratch1[i*8+:8]<=wdata[i*8+:8];
                  default: s_axi_bresp<=SLVERR;
                endcase
            end
        end
    end
    always_ff @(posedge aclk) begin
        if(!aresetn) begin s_axi_rvalid<=0; s_axi_rdata<=0; s_axi_rresp<=OKAY; end
        else begin
            if(s_axi_rvalid && s_axi_rready) s_axi_rvalid<=0;
            if(s_axi_arvalid && s_axi_arready) begin
                s_axi_rvalid<=1; s_axi_rresp<=OKAY;
                case(s_axi_araddr)
                    8'h00: s_axi_rdata<=control;
                    8'h04: s_axi_rdata<=status;
                    8'h08: s_axi_rdata<=scratch0;
                    8'h0c: s_axi_rdata<=scratch1;
                    default: begin s_axi_rdata<=0; s_axi_rresp<=SLVERR; end
                endcase
            end
        end
    end
endmodule
