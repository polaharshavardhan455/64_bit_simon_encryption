// -----------------------------------------------------------------------------
// simon_key_schedule.v : round-key generator (TODO)
//   k[i+4] = c ^ z3[i mod 62] ^ k[i] ^ ROR(k[i+3],3) ^ ROR(k[i+3],4) ^ ROR(k[i+1],1)
//   c = 32'hFFFFFFFC, z3 = 62-bit constant sequence
//   Key words: key[31:0]=k0, key[63:32]=k1, key[95:64]=k2, key[127:96]=k3
// -----------------------------------------------------------------------------
module simon_key_schedule (
    input  wire         clk,
    input  wire         rst_n,
    input  wire         load,        // load key words into the key registers
    input  wire         step,        // advance to next round key
    input  wire [5:0]   round_cnt,   // current round index (0..43)
    input  wire [127:0] key,
    output wire [31:0]  round_key
);
    // TODO: key register window (k[i]..k[i+3]), z3 lookup, next-key logic
    assign round_key = 32'd0;
endmodule
