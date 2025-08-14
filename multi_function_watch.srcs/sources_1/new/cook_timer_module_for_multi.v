module cook_timer_module_for_multi (
    input clk, reset_p,
    // buttons: Start/stop, inc_min, inc_sec, alarm-off
    input [3:0] debounced_btn,
    output [7:0] min,   // 현재 분 (binary)
    output [7:0] sec,   // 현재 초 (binary)
    output reg alarm,   // alarm 부저 시그널 출력
    output alarm_led, start_led); // alarm, 타이머 동작 상태 표시용 LED 출력 

    // debounced btn inputs을 wire 변수에 연결 
    wire    btn_start, btn_inc_sec, btn_inc_min, btn_alarm_off;
    assign btn_start = debounced_btn[0];      // start/stop 버튼
    assign btn_inc_sec = debounced_btn[1];    // 초 증가 버튼
    assign btn_inc_min = debounced_btn[2];    // 분 증가 버튼
    assign btn_alarm_off = debounced_btn[3];  // alarm off 버튼
    
    //* Cook Timer's control block: 버튼입력에 따른 동작 모드(상태) 변경 */
    wire [15:0] cur_time;
    reg [15:0] set_time;    // timer값 저장
    reg start_stop;   // 0: stop (initial), 1: start
    assign start_led = start_stop;      // led를 위한 추가 wire (buffer 추가됨)
    assign alarm_led = alarm;           // led를 위한 추가 wire (buffer 추가됨)
    always @(posedge clk, posedge reset_p) begin
        if(reset_p) begin
            start_stop = 0;
            alarm = 0;
            set_time = 0;
        end
        // 정지상태 & 타이머가 0이 아닐때 start버튼누르면 동작 시작
        else if(btn_start && start_stop == 0 && cur_time != 0) begin
            start_stop = 1;
            set_time = cur_time;
        end
        // 동작중이고 start버튼이 눌리면 정지
        else if(btn_start && start_stop == 1) start_stop = 0;
        // 동작중인데 타이머가 0이 되면 정지하면서 alarm on
        else if((cur_time == 0) && (start_stop == 1)) begin
            start_stop = 0;
            alarm = 1;
        end
        else if (btn_alarm_off || btn_inc_sec || btn_inc_min ) alarm = 0;
    end
    
    
    //****************************************************************/
    //* Cook Timer's Timer 블럭 */
    // 기능1. 동작중일 때는 매 1 sec 마다 표시되는 Timer 카운터 감소
    // 기능2. 정지중일 때는 분/시 카운터값 증가하여 타이머 시작값 설정
    // 기능3. alarm off될 때에는 기 저장된 타이머 설정값으로 재설정
    //****************************************************************/  
    reg [26:0]  cnt_sysclk; // 100MHz , 10ns  => 1 sec 분주기 (cnt 100_000_000 * 10ns = 1 sec)
    reg [7:0]   cnt_sec, cnt_min;
        // cnt_sec:0 ~ 60,(6bit필요하지만, fnd출력용으로 8bit로 설정
        // cnt_min:0 ~ 99,(7bit필요하지만, fnd출력용으로 8bit로 설정
    assign cur_time = { cnt_min, cnt_sec };
     
    always @(posedge clk, posedge reset_p) begin
        if(reset_p) begin
            cnt_sysclk = 0;
            cnt_sec = 0;
            cnt_min = 0;
        end        
        else begin
            if (start_stop) begin
                if (cnt_sysclk >= 99_999_999) begin // 0 ~ 100_000_000 - 1 : 1sec
                    cnt_sysclk = 0;    
                    if (cnt_sec == 0) begin
                        if(cnt_min) begin
                            cnt_sec = 59;
                            cnt_min = cnt_min - 1;
                        end 
                    end
                    else begin
                        cnt_sec = cnt_sec - 1;
                    end
                end
                else cnt_sysclk = cnt_sysclk + 1;
            end // start_stop == 1
            else begin
                if(btn_inc_sec) begin   // inc_sec버튼 늘리면
                    if(cnt_sec >= 59) cnt_sec = 0;
                    else cnt_sec = cnt_sec + 1;
                end
                else if(btn_inc_min) begin   // // inc_min버튼 늘리면
                    if(cnt_min >= 99) cnt_min = 0;
                    else cnt_min = cnt_min + 1;
                end
                else if (btn_alarm_off) begin   // alarm off버튼눌릴 때 저장된 타이머값 재설정
                    cnt_min = set_time[15:8];
                    cnt_sec = set_time[7:0];
                end
            end // start_stop != 1
        end
    end // always

    // 표시할 숫자(2진/hex)를 output 포트로 연결
    assign min = cnt_min;
    assign sec = cnt_sec;

endmodule
