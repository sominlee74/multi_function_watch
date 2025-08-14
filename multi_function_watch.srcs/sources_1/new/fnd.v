`timescale 1ns / 1ps

// 0708(2nd) version
module fnd_4digit_cntr(
    input clk, reset_p,
    input [15:0] value,
    output [7:0] seg_7,
    output [3:0] com);
    
    reg [3:0] hex_value;
    
    ring_counter ring_com(.clk(clk), .reset_p (reset_p), .q (com));
    
    always @(posedge clk) begin
        case(com)
            4'b1110: hex_value = value[3:0];
            4'b1101: hex_value = value[7:4];
            4'b1011: hex_value = value[11:8];
            4'b0111: hex_value = value[15:12];
        endcase
    end
    
    decoder_7seg dec(.hex_value (hex_value), .seg_7 (seg_7));

endmodule

// 0708, ring counter 속도 늦춰서
module ring_counter(
    input clk, reset_p,
    output  reg [3:0] q);
    
    reg [16:0] clk_div; // 1_0000_0000_0000_0000(2진수) = 65536(10진수)
    always @(posedge clk) clk_div = clk_div + 1;  
    
    wire clk_div_16_pedge;
    edge_detector_p edp(.clk (clk), .reset_p (reset_p), .cp(clk_div[16]), .p_edge (clk_div_16_pedge));
    // 1 clk이 10ns주기이므로 clk_div_16_pedge는 655360 ns(0.65536 ms)마다 (1.526 kHz 주파수로) pulse발생

    always @(posedge clk, posedge reset_p) begin
        if (reset_p) q = 4'b0111;
        else if(clk_div_16_pedge)  begin 
            q = { q[0], q[3:1] };
        end
    end
endmodule

module decoder_7seg(
    input [3:0] hex_value,
    output reg [7:0] seg_7);

    always @(hex_value) begin
        case(hex_value)
                                 // abcd_efgp in FND
            4'b0000: seg_7 = 8'b0000_0011;  // 0   // same as 8'd3  (d means decimal)
            4'b0001: seg_7 = 8'b1001_1111;  // 1
            4'b0010: seg_7 = 8'b0010_0101;  // 2
            4'b0011: seg_7 = 8'b0000_1101;  // 3
            4'b0100: seg_7 = 8'b1001_1001;  // 4
            4'b0101: seg_7 = 8'b0100_1001;  // 5
            4'b0110: seg_7 = 8'b0100_0001;  // 6
            4'b0111: seg_7 = 8'b0001_1111;  // 7
            4'b1000: seg_7 = 8'b0000_0001;  // 8
            4'b1001: seg_7 = 8'b0000_1001;  // 9
            4'b1010: seg_7 = 8'b0001_0001;  // A
            4'b1011: seg_7 = 8'b1100_0001;  // b
            4'b1100: seg_7 = 8'b0110_0011;  // C
            4'b1101: seg_7 = 8'b1000_0101;  // d
            4'b1110: seg_7 = 8'b0110_0001;  // E
            4'b1111: seg_7 = 8'b0111_0001;  // F
            
        endcase
    end

endmodule