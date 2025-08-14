`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/07/10
// Design Name: 
// Module Name: watch_module_for_multi
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module watch_module_for_multi (
    input clk, reset_p,
    input [2:0] debounced_btn, // mode 버튼, 분증가, 초증가
    output [7:0] min,   // 현재 분 (binary)
    output [7:0] sec,   // 현재 초 (binary)
    output mode_led);   // mode 표시 LED
    
    wire btn_mode, btn_inc_sec, btn_inc_min;    // 가독성을 위한 변수명 수정
    assign btn_mode = debounced_btn[0];    // mode 버튼
    assign btn_inc_sec = debounced_btn[1]; // 분 증가 버튼
    assign btn_inc_min = debounced_btn[2]; // 초 증가 버튼

    //****************************************************************/
    //* Watch's Control 블럭 */
    // mode버튼 입력마다 시계 모드, 설정 모드가 toggle된다
    //****************************************************************/  
    reg mode;       // 0: watch, 1: set
    assign mode_led = mode;
    always @(posedge clk, posedge reset_p) begin
        if(reset_p) mode = 0;
        else if(btn_mode) mode = ~mode;
    end
    
    //****************************************************************/
    //* Watch's Timer 블럭 */
    // 기능1. 동작중일 때는 매 1 sec 마다 표시되는 시간 카운터 감소
    // 기능2. 정지중일 때는 분/시 카운터값 증가하여 타이머 설정
    // 기능3. alarm off될 때에는 기 저장된 타이머 설정값으로 재설정
    //****************************************************************/  
    reg [26:0]  cnt_sysclk; // 1 clk 주기 = 10 ns. 100 clk = 1us
                            // 1 sec = 1000 ms = 1_000_000 us = 100_000_000 clk (1억 클럭)
                            // 0101 1111 0101 1110 0001 0000 0000 (2) 27bit필요.
    reg [7:0]   cnt_sec, cnt_min;  // sec:0 ~ 60 ,(6bit필요하지만, fnd출력용으로 8bit로 설정 
    always @(posedge clk, posedge reset_p) begin
        if(reset_p) begin
            cnt_sysclk = 0;
            cnt_sec = 0;
            cnt_min = 0;
        end        
        else begin
            if (mode == 0) begin    // 통상 모드(1초마다 초 증가)
                if (cnt_sysclk >= 99_999_999) begin // 100_000_000 - 1
                    cnt_sysclk = 0;    
                    if (cnt_sec >= 59) begin
                        cnt_sec = 0;
                        if (cnt_min >= 59) cnt_min =  0;
                        else cnt_min = cnt_min + 1; 
                    end
                    else cnt_sec = cnt_sec + 1; 
                end
                else cnt_sysclk = cnt_sysclk + 1;
            end
            else begin  // 설정모드 
                if(btn_inc_sec) begin
                    if(cnt_sec >= 59) cnt_sec = 0;
                    else cnt_sec = cnt_sec + 1;
                end
                else if(btn_inc_min) begin
                    if(cnt_min >= 59) cnt_min = 0;
                    else cnt_min = cnt_min + 1;
                end
            end
        end  
    end // always
    
    // 표시할 숫자(2진/hex)를 output 포트로 연결
    assign min = cnt_min;
    assign sec = cnt_sec;
    
endmodule
