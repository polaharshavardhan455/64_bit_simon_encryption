// -----------------------------------------------------------------------------
// simon_control.v : round counter 0..43, load/step control, done flag (TODO)
// -----------------------------------------------------------------------------
module simon_control (
    input  wire       clk,
    input  wire       rst_n,
    input  wire       start,
    output reg  [5:0] round_cnt,
    output reg        load,    // load plaintext and key into registers
    output reg        step,    // update state registers with round output
    output reg        done     // high when all 44 rounds are complete
);
    // TODO: FSM (IDLE -> LOAD -> RUN x44 -> DONE)
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            round_cnt <= 6'd0;
            load <= 1'b0;
            step <= 1'b0;
            done <= 1'b0;
        end
    end
endmodule
