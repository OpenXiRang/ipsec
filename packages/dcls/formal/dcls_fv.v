module dcls_fv(input wire clk, input wire rst_n, input wire [7:0] p_out, input wire [7:0] s_out);
  reg [7:0] d0, d1;
  reg warm0, warm1, flt;
  always @(posedge clk) begin
    if (!rst_n) begin d0 <= 0; d1 <= 0; warm0 <= 0; warm1 <= 0; flt <= 0; end
    else begin
      d0 <= p_out; d1 <= d0;
      warm0 <= 1'b1; warm1 <= warm0;
      if (warm1 && (d1 != s_out)) flt <= 1'b1;
    end
  end
`ifdef FORMAL
  reg f_init = 0, prev_rst = 0, prev_warm1 = 0, prev_flt = 0;
  reg [7:0] prev_d1 = 0, prev_s = 0;
  always @(*) begin if (!f_init) assume(!rst_n); else assume(rst_n); end
  always @(posedge clk) begin
    f_init <= 1;
    if (!rst_n) begin prev_rst <= 0; prev_warm1 <= 0; prev_flt <= 0; end
    else begin
      prev_rst <= rst_n; prev_warm1 <= warm1; prev_flt <= flt;
      prev_d1 <= d1; prev_s <= s_out;
      if (f_init) begin
        if (prev_flt) assert(flt);
        if (prev_rst && prev_warm1 && (prev_d1 != prev_s)) assert(flt);
      end
    end
  end
`endif
endmodule
