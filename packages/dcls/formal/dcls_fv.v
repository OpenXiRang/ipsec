module dcls_fv(input wire clk, input wire rst_n, input wire [7:0] p_out, input wire [7:0] s_out);
  reg [7:0] d0, d1;
  reg warm0, warm1, flt;
  wire [1:0] rail = flt ? 2'b10 : 2'b01;
  always @(posedge clk) begin
    if (!rst_n) begin d0 <= 0; d1 <= 0; warm0 <= 0; warm1 <= 0; flt <= 0; end
    else begin
      d0 <= p_out; d1 <= d0;
      warm0 <= 1'b1; warm1 <= warm0;
      if (warm1 && (d1 != s_out)) flt <= 1'b1;
    end
  end
`ifdef FORMAL
  reg f_init = 0;
  always @(*) begin if (!f_init) assume(!rst_n); else assume(rst_n); end
  reg prev_flt = 0;
  always @(posedge clk) begin
    f_init <= 1;
    if (!rst_n) prev_flt <= 1'b0;
    else prev_flt <= flt;
    if (f_init && rst_n) begin
      // Dual-rail encoding is strictly complementary (never 00 or 11)
      assert(rail[1] == ~rail[0]);
      // Sticky fault latch: once asserted, never self-clears without reset
      if (prev_flt) assert(flt);
      // Any mismatch after k=2 warmup latches fault immediately
      if ($past(rst_n) && $past(warm1) && ($past(d1) != $past(s_out))) assert(flt);
    end
  end
`endif
endmodule
