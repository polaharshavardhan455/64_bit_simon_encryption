// -----------------------------------------------------------------------------
// simon_round.v : single combinational SIMON 64/128 round
//   f(x) = (ROL(x,1) & ROL(x,8)) ^ ROL(x,2)
//   x_out = y_in ^ f(x_in) ^ round_key
//   y_out = x_in            (swap of halves)
// -----------------------------------------------------------------------------
module simon_round (
    input  wire [31:0] x_in,       // left half  (L)
    input  wire [31:0] y_in,       // right half (R)
    input  wire [31:0] round_key,
    output wire [31:0] x_out,
    output wire [31:0] y_out
);
    wire [31:0] rol1 = {x_in[30:0], x_in[31]};
    wire [31:0] rol8 = {x_in[23:0], x_in[31:24]};
    wire [31:0] rol2 = {x_in[29:0], x_in[31:30]};

    assign x_out = y_in ^ ((rol1 & rol8) ^ rol2) ^ round_key;
    assign y_out = x_in;
endmodule
