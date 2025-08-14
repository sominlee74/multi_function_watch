`timescale 1ns / 1ps


// 0707
// clock, reset이외의 신호들의 edge는 어떻게 잡는가?
// D-ff 2개로 잡는다!
module edge_detector_p(
    input   clk, reset_p,
    input   cp,
    output  p_edge, n_edge);
    
    reg ff_cur, ff_old; // 2개의 D-FF
    
    always @(posedge clk, posedge reset_p) begin 
        if(reset_p) begin
            ff_cur = 0;
            ff_old = 0;
        end
        else begin
            ff_cur <= cp;
            ff_old <= ff_cur;
        end
    end
    
    assign p_edge = ({ff_cur, ff_old} == 2'b10) ? 1 : 0;
    assign n_edge = ({ff_cur, ff_old} == 2'b01) ? 1 : 0;
endmodule
