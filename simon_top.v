// -----------------------------------------------------------------------------
// simon_top.v : top-level iterative SIMON 64/128 encryption core (TODO)
//   plaintext[63:32] = x (L), plaintext[31:0] = y (R)
// -----------------------------------------------------------------------------
module simon_top (
    input  wire         clk,
    input  wire         rst_n,
    input  wire         start,
    input  wire [127:0] key,
    input  wire [63:0]  plaintext,
    output wire [63:0]  ciphertext,
    output wire         done
);
    // TODO: instantiate simon_control, simon_key_schedule, simon_round
    //       and the 32-bit L / R state registers
    assign ciphertext = 64'd0;
    assign done       = 1'b0;
endmodule
