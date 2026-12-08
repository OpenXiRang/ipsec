package Puf;

import Vector::*;
import ConfigReg::*;
import RegIf::*;
import PufRegs::*;

typedef struct {
  Bool tamper;
} PufCfg;

interface PufIfc#(numeric type aw, numeric type dw, numeric type words);
  interface RegIf#(aw, dw) regs;
  (* always_ready *) method Bool irq;
endinterface

function Bit#(32) pufRaw(Bit#(32) chal, Bit#(5) idx);
  Bit#(32) s = 32'h5055_4631 ^ ({ 27'h0, idx } * 32'h0101_0101);
  Bit#(32) m = (chal ^ s) + 32'h7F4A_7C15;
  return { m[15:0], m[31:16] } ^ (m << 3);
endfunction

module mkPuf#(PufCfg cfg)(PufIfc#(aw, dw, words))
    provisos (Mul#(TDiv#(dw, 8), 8, dw), Add#(_a, 8, aw), Add#(_w0, 32, dw));

  PufRegsIfc#(aw, dw) r <- mkPufRegs;

  Integer nWords = valueOf(words);
  Vector#(words, Reg#(Bit#(32))) keyMem  <- replicateM(mkConfigReg(0));
  Vector#(words, Reg#(Bit#(32))) helpMem <- replicateM(mkConfigReg(0));
  Reg#(Bool) enrolledR <- mkConfigReg(False);
  Reg#(Bool) lockedR   <- mkConfigReg(False);
  Reg#(Bool) tamperedR <- mkConfigReg(False);
  Reg#(Bool) doneR     <- mkConfigReg(False);

  Reg#(Bool)     cmdP[2] <- mkCReg(2, False);
  Reg#(Bit#(8))  cmdV[2] <- mkCReg(2, 0);

  Bit#(32) hCur = 0;
  Bit#(32) kCur = 0;
  for (Integer i = 0; i < nWords; i = i + 1) begin
    if (r.word_idx == fromInteger(i)) begin
      hCur = helpMem[i];
      if (!lockedR && !tamperedR) kCur = keyMem[i];
    end
  end

  (* no_implicit_conditions, fire_when_enabled *)
  rule drive_regs;
    Bit#(16) nw16 = fromInteger(nWords);
    r.arch_id_in(32'h0600_0066);
    r.cap_in({ 15'b0, pack(cfg.tamper), nw16 });
    r.version_in(32'h0001_0000);
    r.helper_out_in(hCur);
    r.key_out_in(kCur);
    r.sts_in({ 28'b0, pack(tamperedR), pack(lockedR), pack(enrolledR), pack(doneR) });
  endrule

  rule step_puf;
    if (cmdP[0]) begin
      cmdP[0] <= False;
      Bit#(8) c = cmdV[0];
      if (!tamperedR) begin
        if (c == 8'h1) begin
          for (Integer i = 0; i < nWords; i = i + 1) begin
            Bit#(32) raw = pufRaw(r.challenge, fromInteger(i));
            Bit#(32) h = raw ^ 32'hA5A5_5A5A;
            keyMem[i]  <= raw;
            helpMem[i] <= h;
          end
          enrolledR <= True;
          doneR     <= True;
        end else if (c == 8'h2 && enrolledR) begin
          for (Integer i = 0; i < nWords; i = i + 1) begin
            Bit#(32) hSrc = (r.helper_in != 0) ? r.helper_in : helpMem[i];
            Bit#(32) rec = hSrc ^ 32'hA5A5_5A5A;
            keyMem[i] <= rec;
          end
          doneR <= True;
        end
      end
    end
  endrule

  interface RegIf regs;
    method ActionValue#(RegRsp#(dw)) access(RegReq#(aw, dw) req);
      Bit#(8) a = truncate(req.addr);
      if (req.write) begin
        Bit#(32) v = truncate(req.wdata);
        if (a == 8'h08) begin
          if (v[7:0] == 8'h3) begin
            lockedR <= True;
            doneR   <= True;
          end else if (v[7:0] == 8'h4 && cfg.tamper) begin
            tamperedR <= True;
            doneR     <= True;
          end else if (v[7:0] != 0) begin
            cmdP[1] <= True;
            cmdV[1] <= v[7:0];
          end
        end
      end
      let rsp <- r.regs.access(req);
      return rsp;
    endmethod
  endinterface

  method Bool irq = doneR && (r.irq_en[0] == 1'b1);
endmodule

endpackage
