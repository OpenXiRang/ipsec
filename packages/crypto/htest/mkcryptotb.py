"""crypto 的行为测试台：FIPS 197 AES-128 加解密、GB/T 32907-2016 SM4 加解密、FIPS 180-4 SHA-256 官方向量、单拍硬件 zeroize 与 IRQ_SET。"""
import json
import pathlib
import sys

out = pathlib.Path(sys.argv[1] if len(sys.argv) > 1 else ".")
out.mkdir(parents=True, exist_ok=True)
cfg = json.loads(sys.argv[2]) if len(sys.argv) > 2 else {}
label = cfg.get("label", "")
k = cfg.get("knobs", {})
aes = bool(k.get("aes", True))
sha256 = bool(k.get("sha256", True))
sm4 = bool(k.get("sm4", True))
cap_val = (int(sm4) << 2) | (int(sha256) << 1) | int(aes)

aes_seq = ""
if aes:
    aes_seq = '''
    // 1. NIST FIPS 197 AES-128 encrypt & decrypt
    wr(8'h10, 32'h2b7e_1516);
    wr(8'h14, 32'h28ae_d2a6);
    wr(8'h18, 32'habf7_1588);
    wr(8'h1C, 32'h09cf_4f3c);
    wr(8'h20, 32'h3243_f6a8);
    wr(8'h24, 32'h885a_308d);
    wr(8'h28, 32'h3131_98a2);
    wr(8'h2C, 32'he037_0734);
    wr(8'h04, 2); // clear done
    wr(8'h00, 32'h0000_0003); // start=1, irq_en=1, alg=0(AES), dec=0
    rd(8'h04);
    while ((rv & 2) == 0) action
      rd(8'h04);
    endaction
    rd(8'h60); chk("aes_enc0", rv, 32'h3925_841d);
    rd(8'h64); chk("aes_enc1", rv, 32'h02dc_09fb);
    rd(8'h68); chk("aes_enc2", rv, 32'hdc11_8597);
    rd(8'h6C); chk("aes_enc3", rv, 32'h196a_0b32);

    // AES-128 decrypt roundtrip
    wr(8'h20, 32'h3925_841d);
    wr(8'h24, 32'h02dc_09fb);
    wr(8'h28, 32'hdc11_8597);
    wr(8'h2C, 32'h196a_0b32);
    wr(8'h04, 2);
    wr(8'h00, 32'h0000_0013); // dec=1
    rd(8'h04);
    while ((rv & 2) == 0) action
      rd(8'h04);
    endaction
    rd(8'h60); chk("aes_dec0", rv, 32'h3243_f6a8);
    rd(8'h64); chk("aes_dec1", rv, 32'h885a_308d);
    rd(8'h68); chk("aes_dec2", rv, 32'h3131_98a2);
    rd(8'h6C); chk("aes_dec3", rv, 32'he037_0734);
    '''

sm4_seq = ""
if sm4:
    sm4_seq = '''
    // 2. GB/T 32907-2016 SM4 encrypt & decrypt
    wr(8'h10, 32'h0123_4567);
    wr(8'h14, 32'h89ab_cdef);
    wr(8'h18, 32'hfedc_ba98);
    wr(8'h1C, 32'h7654_3210);
    wr(8'h20, 32'h0123_4567);
    wr(8'h24, 32'h89ab_cdef);
    wr(8'h28, 32'hfedc_ba98);
    wr(8'h2C, 32'h7654_3210);
    wr(8'h04, 2);
    wr(8'h00, 32'h0000_0007); // alg=1(SM4), start=1
    rd(8'h04);
    while ((rv & 2) == 0) action
      rd(8'h04);
    endaction
    rd(8'h60); chk("sm4_enc0", rv, 32'h681e_df34);
    rd(8'h64); chk("sm4_enc1", rv, 32'hd206_965e);
    rd(8'h68); chk("sm4_enc2", rv, 32'h86b3_e94f);
    rd(8'h6C); chk("sm4_enc3", rv, 32'h536e_4246);

    wr(8'h20, 32'h681e_df34);
    wr(8'h24, 32'hd206_965e);
    wr(8'h28, 32'h86b3_e94f);
    wr(8'h2C, 32'h536e_4246);
    wr(8'h04, 2);
    wr(8'h00, 32'h0000_0017); // alg=1, dec=1
    rd(8'h04);
    while ((rv & 2) == 0) action
      rd(8'h04);
    endaction
    rd(8'h60); chk("sm4_dec0", rv, 32'h0123_4567);
    rd(8'h64); chk("sm4_dec1", rv, 32'h89ab_cdef);
    rd(8'h68); chk("sm4_dec2", rv, 32'hfedc_ba98);
    rd(8'h6C); chk("sm4_dec3", rv, 32'h7654_3210);
    '''

sha_seq = ""
if sha256:
    sha_seq = '''
    // 3. NIST FIPS 180-4 SHA-256("abc")
    wr(8'h20, 32'h6162_6380);
    for (i <= 1; i < 15; i <= i + 1) seq
      wr(8'h20 + zeroExtend(pack(i)) * 4, 0);
    endseq
    wr(8'h5C, 32'h0000_0018); // 24 bits
    wr(8'h04, 2);
    wr(8'h00, 32'h0000_002B); // sha_init=1, alg=2(SHA-256), irq_en=1, start=1
    rd(8'h04);
    while ((rv & 2) == 0) action
      rd(8'h04);
    endaction
    rd(8'h60); chk("sha0", rv, 32'hba78_16bf);
    rd(8'h64); chk("sha1", rv, 32'h8f01_cfea);
    rd(8'h68); chk("sha2", rv, 32'h4141_40de);
    rd(8'h6C); chk("sha3", rv, 32'h5dae_2223);
    rd(8'h70); chk("sha4", rv, 32'hb003_61a3);
    rd(8'h74); chk("sha5", rv, 32'h9617_7a9c);
    rd(8'h78); chk("sha6", rv, 32'hb410_ff61);
    rd(8'h7C); chk("sha7", rv, 32'hf200_15ad);
    '''

zero_aes_seq = ""
if aes:
    zero_aes_seq = '''
    // Verify key was actually zeroed by encrypting 0 with un-rewritten key -> AES_0(0)
    wr(8'h20, 0); wr(8'h24, 0); wr(8'h28, 0); wr(8'h2C, 0);
    wr(8'h04, 2);
    wr(8'h00, 32'h0000_0003);
    rd(8'h04);
    while ((rv & 2) == 0) action
      rd(8'h04);
    endaction
    rd(8'h60); chk("zero_key_aes0", rv, 32'h66e9_4bd4);
    rd(8'h64); chk("zero_key_aes1", rv, 32'hef8a_2c3b);
    '''

txt = f'''package Crypto{label}Tb;

import StmtFSM::*;
import RegIf::*;
import Crypto::*;

(* synthesize *)
module mkCrypto{label}Tb(Empty);
  CryptoIfc#(8, 32) dut <- mkCrypto(CryptoCfg {{
    aes: {str(aes).title()},
    sha256: {str(sha256).title()},
    sm4: {str(sm4).title()}
  }});

  Reg#(Bit#(32)) rv  <- mkReg(0);
  Reg#(Bool)     bad <- mkReg(False);
  Reg#(UInt#(5)) i   <- mkReg(0);
  Reg#(Bit#(32)) cyc <- mkReg(0);

  function Action wr(Bit#(8) a, Bit#(32) v) = action
    let _ <- dut.regs.access(RegReq {{ addr: a, write: True, wdata: v, wstrb: 4'hF }});
  endaction;
  function Action rd(Bit#(8) a) = action
    let x <- dut.regs.access(RegReq {{ addr: a, write: False, wdata: 0, wstrb: 4'hF }});
    rv <= x.rdata;
  endaction;
  function Action chk(String what, Bit#(32) got, Bit#(32) want) = action
    if (got != want) begin
      $display("FAIL %s: got %08h want %08h", what, got, want);
      bad <= True;
    end
  endaction;

  Stmt test = seq
    rd(8'hF4); chk("arch_id", rv, 32'h0800_0002);
    rd(8'hF8); chk("cap", rv, 32'h{cap_val:08X});
    rd(8'hFC); chk("version", rv, 32'h0001_0000);
{aes_seq}{sm4_seq}{sha_seq}
    // 4. Single-cycle hardware zeroize
    wr(8'h00, 32'h0000_0040); // zeroize=1, irq_en=0
    delay(1);
    rd(8'h04); chk("zeroed_flag", (rv >> 2) & 1, 1);
    rd(8'h60); chk("zeroed_dout0", rv, 0);
{zero_aes_seq}
    // 5. IRQ_SET + irq_en=0 masking
    wr(8'h04, 2);
    wr(8'h00, 32'h0000_0000); // irq_en=0
    chk("irq low", zeroExtend(pack(dut.irq)), 0);
    wr(8'h08, 1);
    delay(1);
    chk("irq masked", zeroExtend(pack(dut.irq)), 0);
    wr(8'h00, 32'h0000_0002); // irq_en=1
    chk("irq high", zeroExtend(pack(dut.irq)), 1);
    wr(8'h04, 2);
    chk("irq cleared", zeroExtend(pack(dut.irq)), 0);
  endseq;

  FSM fsm <- mkFSM(test);
  Reg#(Bool) started <- mkReg(False);

  rule go (!started);
    started <= True;
    fsm.start;
  endrule

  rule tick;
    cyc <= cyc + 1;
    if (cyc > 100000) begin
      $display("TIMEOUT");
      $finish(1);
    end
  endrule

  rule fin (started && fsm.done);
    if (bad) $display("FAILED");
    else $display("PASS crypto aes={aes} sha256={sha256} sm4={sm4}");
    $finish(bad ? 1 : 0);
  endrule
endmodule

endpackage
'''
(out / f"Crypto{label}Tb.bsv").write_text(txt, encoding="utf-8")
print(f"  crypto 行为测试台就位：aes={aes} sha256={sha256} sm4={sm4}")
