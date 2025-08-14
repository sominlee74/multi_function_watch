module stop_watch_module_for_multi (
    input clk,
    input reset_p,
    input [2:0] debounced_btn,
    output [7:0] sec,   // 현재 초 (binary)
    output [7:0] csec);   // 현재 centi-sec (binary)
    
    // btns => debounced btn inputs
    wire   btn_start, btn_lap, btn_clear;
    assign btn_start = debounced_btn[0];  // start/stop 버튼
    assign btn_lap = debounced_btn[1];    // lap 버튼
    assign btn_clear = debounced_btn[2];  // clear 버튼
    
    //* control block: 버튼입력에 따른 동작 모드(상태) 변경 */ 
    reg         start_stop, lap;
    reg [7:0]   lap_sec, lap_csec;
    always @(posedge clk, posedge reset_p) begin
        if (reset_p) begin
            start_stop = 0;
            lap = 0;
            lap_sec = 0;
            lap_csec = 0;
        end
        else if (btn_start) start_stop = ~start_stop;
        else if (start_stop && btn_lap) begin
            lap_sec = cnt_sec;
            lap_csec = cnt_csec;
            lap = ~lap;
        end
        else if (btn_clear) begin
            start_stop = 0;
            lap = 0;
            lap_sec = 0;
            lap_csec = 0;
        end
    end
    
    //****************************************************************/
    //* Timer 블럭: 1/100 sec(10ms) 마다 카운터증가 */
    //****************************************************************/
    // 100MHz(10ns)  => 1/100 sec(10 ms) 분주기 필요 
    // 1_000_000 * 10ns = 10 ms, 0 ~ (1_000_000-1) 20 bit 필요        
    reg [19:0]  cnt_sysclk;     
    reg [7:0]   cnt_csec, cnt_sec;    // csec 1/100 초, sec 1초
    always @(posedge clk, posedge reset_p) begin
        if (reset_p) begin
            cnt_sysclk = 0;
            cnt_sec = 0;
            cnt_csec = 0;
        end
        else if (btn_clear) begin
            cnt_sysclk = 0;
            cnt_sec = 0;
            cnt_csec = 0;
        end
        else begin
            if (start_stop) begin
                if (cnt_sysclk >= 999_999) begin
                    cnt_sysclk = 0;
                    if (cnt_csec >= 99) begin
                        cnt_csec = 0;
                        if (cnt_sec >= 59) begin
                            cnt_sec = 0;
                        end
                        else begin
                            cnt_sec = cnt_sec + 1;
                        end
                    end // cnt_csec >= 99
                    else begin
                        cnt_csec = cnt_csec + 1;
                    end // of (cnt_csec >= 99)' else
                end 
                else begin
                    cnt_sysclk = cnt_sysclk + 1;
                end // of (cnt_sysclk >= 999_999)' else
            end // of (start_stop)'s if
        end // of (reset_p)'s else
    end // of always 
    
    // lap (상태)값에 따라 lap time 또는 현재 stopwatch time을 출력
    assign sec = (lap) ? lap_sec : cnt_sec;
    assign csec = (lap) ? lap_csec : cnt_csec;

endmodule