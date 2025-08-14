`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/07/11 09:16:51
// Design Name: 
// Module Name: 0710_multi_function_watch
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


//0710 - personal project: multifunction watch
// 2nd working version
// 1. bcd_to_dec 모듈과 fnd_4digit_cntr 모듈을 top모듈로 일원화하여 중복회로 제거
// 2. btn/switch 입력의 debouncing처리를 top모듈로 일원화하여 중복회로 제거
// 3. 주석 보강
// 4. 서브 module 명 변경
module multi_function_watch_top (
    input clk,          // 100MHz clk
    input reset_p,      // btn_center
    input [3:0] btn,    // btn [0] - up, btn[1] - left, btn[2] - right, btn[3] - down
    input alarm_off,    // alarm_off, basys3 sw[0], V17 pin
    output [7:0] seg_7,
    output [3:0] com,
    output [1:0] mode_led,  // multi-function watch 모드 표시 LED 2개(LD15, LD14)
                            // on-on: Watch 모드: on-off: Cook Timer 모드
                            // off-on: Stop Watch 모드, off-off: not used
    output watch_mode_led,  // watch 모드 표시 LED(LD5), led off_ watch, led on - watch set
    output alarm,           // cook timer alarm, buzzer연결, JA1 pin
    output alarm_led,       // cook timer alarm led(LD1)
    output start_led);      // cook timer start LED(LD2)

    localparam MODE_NUM = 3;
    localparam MODE_WIDTH = 2; // mode저장을 위해 필요한 bit순, $clog2(MODE_NUM) = 2

    // 각 button/swtich입력의 debouncing 처리
    wire [3:0] debounced_btn;
    wire debounced_alarm_off; // alarm_off switch
    button_cntr btn0 (.clk (clk), .reset_p (reset_p), .btn (btn[0]), .btn_nedge(debounced_btn[0]));
    button_cntr btn1 (.clk (clk), .reset_p (reset_p), .btn (btn[1]), .btn_nedge(debounced_btn[1]));
    button_cntr btn2 (.clk (clk), .reset_p (reset_p), .btn (btn[2]), .btn_nedge(debounced_btn[2]));
    button_cntr btn3 (.clk (clk), .reset_p (reset_p), .btn (btn[3]), .btn_nedge(debounced_btn[3]));
    button_cntr alarm_off_cntr (.clk (clk), .reset_p (reset_p), 
                                 .btn (alarm_off), .btn_nedge(debounced_alarm_off));

    //****************************************************************/
    //* 모드 설정 블럭 */
    // up버튼(btn[0])의 매 입력마다 모드순환: watch -> cook-timer -> stop-watch 
    // mode(reg): 00: watch, 01: cook timer, 10: stop watch, 11: not used
    //****************************************************************/
    reg [MODE_WIDTH-1:0] mode;
    assign mode_led = ~mode[1:0];   // mode 표시 LED: 현재 모드 표시 (LD15, LD14 사용)         
    always @(posedge clk, posedge reset_p) begin
        if(reset_p) mode = 0;
        else if(debounced_btn[0]) begin
            if (mode == MODE_NUM-1) mode = 0; // 마지막 모드면 처음으로
            else mode = mode + 1; // 다음 모드로
        end
    end

    //****************************************************************/
    //* 서드 모듈 인스턴스 및 input/output 연결 
    //****************************************************************/
    // 각 module의 fnd출력값 wire 배열
    wire [7:0]  upper_2digits[MODE_NUM-1:0], lower_2digits[MODE_NUM-1:0];

    // watch module
    wire [2:0] debounced_watch_btn;
    assign debounced_watch_btn = (mode == 0) ? debounced_btn[3:1] : 3'b000;
 
    watch_module_for_multi watch (
        .clk (clk), .reset_p (reset_p), .debounced_btn (debounced_watch_btn),
        .min (upper_2digits[0]), .sec (lower_2digits[0]),
        .mode_led (watch_mode_led));


    // cook timer module
    wire [3:0] debounced_cook_timer_btn;
    assign debounced_cook_timer_btn = 
            (mode == 1) ? { debounced_alarm_off, debounced_btn[3:1] } : 4'b0000;

    cook_timer_module_for_multi cook_timer (
        .clk (clk), .reset_p (reset_p), .debounced_btn (debounced_cook_timer_btn),
        .min (upper_2digits[1]), .sec (lower_2digits[1]),
        .alarm (alarm), .alarm_led (alarm_led), .start_led (start_led));


    // stop watch module
    wire [2:0] debounced_stop_watch_btn;  
    assign debounced_stop_watch_btn = (mode == 2) ? debounced_btn[3:1] : 3'b000;

    stop_watch_module_for_multi stop_watch (
        .clk (clk), .reset_p (reset_p), .debounced_btn (debounced_stop_watch_btn),
        .sec (upper_2digits[2]), .csec (lower_2digits[2]));

    //****************************************************************/
    //* 4자리 FND 출력 
    //****************************************************************/
    // mode별로 표시할 숫자(2진/hex)를 선택 => bcd 변환
    wire [7:0] upper_curmode= upper_2digits[mode];
    wire [7:0] lower_curmode = lower_2digits[mode];

    wire [7:0]  upper_bcd, lower_bcd;
    bin_to_dec bcd_upper(.bin(upper_curmode), .bcd(upper_bcd));
    bin_to_dec bcd_lower(.bin(lower_curmode), .bcd(lower_bcd));
    
    // bcd값으로 7-segment fnd 출력
    fnd_4digit_cntr fnd(.clk (clk), .reset_p (reset_p),
                        .value ({upper_bcd, lower_bcd}), .seg_7 (seg_7), .com(com));

endmodule
