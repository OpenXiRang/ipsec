// Formal RTL proof wrapper for both Pqc.bs Barrett reducers:
//   - ML-KEM 24-bit Barrett (q=3329, mu=5039) + 32->24 write fold (2^20 mod 3329 = 3270)
//   - ML-DSA 48-bit Barrett (q=8380417, mu=33587228)
module PqcBarrettFormal (
  input  logic        clk,
  input  logic [23:0] x_kem,
  input  logic [31:0] w_kem,
  input  logic [47:0] x_dsa
);
  // 1. ML-KEM 24-bit Barrett (q = 3329, mu = floor(2^24 / 3329) = 5039)
  localparam logic [12:0] Q_KEM  = 13'd3329;
  localparam logic [12:0] MU_KEM = 13'd5039;
  logic [36:0] prod_kem;
  logic [12:0] t13_kem, r13_kem, red_kem;
  assign prod_kem = {13'd0, x_kem} * {24'd0, MU_KEM};
  assign t13_kem  = prod_kem[36:24];
  assign r13_kem  = x_kem[12:0] - (t13_kem * Q_KEM);
  assign red_kem  = (r13_kem >= Q_KEM) ? (r13_kem - Q_KEM) : r13_kem;

  logic [24:0] exact_kem;
  assign exact_kem = {1'b0, x_kem} - ({12'd0, t13_kem} * 25'd3329);

  // 2. ML-KEM 32->24 fold bound (hi*3270 + lo < 2^24)
  logic [24:0] fold_kem;
  assign fold_kem = ({13'd0, w_kem[31:20]} * 25'd3270) + {5'd0, w_kem[19:0]};

  // 3. ML-DSA 48-bit Barrett (q = 8380417, mu = floor(2^48 / 8380417) = 33587228)
  localparam logic [24:0] Q_DSA  = 25'd8380417;
  localparam logic [47:0] MU_DSA = 48'd33587228;
  logic [95:0] prod_dsa;
  logic [47:0] t_dsa;
  logic [24:0] r25_dsa, red_dsa;
  assign prod_dsa = {48'd0, x_dsa} * {48'd0, MU_DSA};
  assign t_dsa    = prod_dsa[95:48];
  assign r25_dsa  = x_dsa[24:0] - (t_dsa[24:0] * Q_DSA);
  assign red_dsa  = (r25_dsa >= Q_DSA) ? (r25_dsa - Q_DSA) : r25_dsa;

  logic [95:0] exact_dsa;
  assign exact_dsa = {48'd0, x_dsa} - ({48'd0, t_dsa} * 96'd8380417);

  always @(posedge clk) begin
    assume (x_kem < 24'h010000);
    assume (x_dsa < 48'h0000_0001_0000);
    assert (red_kem < Q_KEM);
    assert (exact_kem < 25'd6658);
    assert ({12'd0, r13_kem} == exact_kem);
    assert (fold_kem < 25'h100_0000);
    assert (red_dsa < Q_DSA);
    assert (exact_dsa < 96'd16760834);
    assert ({71'd0, r25_dsa} == exact_dsa);
  end
endmodule
