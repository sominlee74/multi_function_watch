`timescale 1ns / 1ps

module button_cntr (
    input clk, reset_p,
    input btn,
    output btn_pedge, btn_nedge);
    
    reg [16:0] clk_div; // 1_000_00(10)  (1ms = 1000_000 ns = 100_000 * 10ns)카운트 하기 위해 필요한 bit width
    
    // 대강만든 카운터 보드의 power-on reset 사용. simulation시에는 안됨
    always @(posedge clk) clk_div = clk_div + 1;  
    
    wire clk_div_16_pedge;
    // 간이 clock divider: 약 1ms 마다 1clk 동안의 clk_div_16_pedge 신호pulse발생
    edge_detector_p edp(.clk (clk), .reset_p (reset_p), .cp(clk_div[16]), .p_edge (clk_div_16_pedge));
    
    reg debounced_btn;
    always @(posedge clk, posedge reset_p) begin
        if(reset_p) debounced_btn = 0;
        //pulse동안의 btn 신호 입력 => debounced_btn 신호
        else if (clk_div_16_pedge) debounced_btn = btn;
    end
    
    // edge detector...
    edge_detector_p ed_btn(.clk (clk), .reset_p (reset_p), .cp(debounced_btn), .p_edge (btn_pedge), .n_edge(btn_nedge));
    
endmodule
