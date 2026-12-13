package Otbn;

import Vector::*;
import ConfigReg::*;
import RegIf::*;
import OtbnAlu::*;
import OtbnRegs::*;

typedef struct {
  Bool secWipe;
} OtbnCfg deriving (Bits, Eq);

interface OtbnIfc#(numeric type aw, numeric type dw, numeric type wdrRegs);
  interface RegIf#(aw, dw) regs;
  (* always_ready *) method Bool irq;
endinterface

module mkOtbn#(OtbnCfg cfg)(OtbnIfc#(aw, dw, wdrRegs))
    provisos (Mul#(TDiv#(dw, 8), 8, dw), Add#(_a, 8, aw), Add#(_w0, 32, dw));

  OtbnRegsIfc#(aw, dw) r <- mkOtbnRegs;
  Integer nWdr = valueOf(wdrRegs);
  Bit#(16) nw16 = fromInteger(nWdr);

  Vector#(8, Reg#(Bit#(32))) opA <- replicateM(mkConfigReg(0));
  Vector#(8, Reg#(Bit#(32))) opB <- replicateM(mkConfigReg(0));
  Vector#(8, Reg#(Bit#(32))) res <- replicateM(mkConfigReg(0));

  Reg#(Bool) doneR   <- mkConfigReg(False);
  Reg#(Bool) busyR   <- mkConfigReg(False);
  Reg#(Bool) lockedR <- mkConfigReg(False);
  Reg#(Bool) wipedR  <- mkConfigReg(False);

  Reg#(Bool)     cmdP[2] <- mkCReg(2, False);
  Reg#(Bit#(8))  cmdV[2] <- mkCReg(2, 0);

  function Bit#(32) readVec(Vector#(8, Reg#(Bit#(32))) v, Bit#(3) i);
    return v[i];
  endfunction

  (* no_implicit_conditions, fire_when_enabled *)
  rule drive_regs;
    Bit#(3) idx = r.limb_idx[2:0];
    r.arch_id_in(32'h0600_0086);
    r.cap_in({ 15'b0, pack(cfg.secWipe), nw16 });
    r.version_in(32'h0001_0000);
    r.res_rd_in(lockedR ? 32'd0 : readVec(res, idx));
    r.sts_in({ 28'b0, pack(wipedR), pack(lockedR), pack(busyR && !lockedR), pack(doneR) });
  endrule

  rule step_otbn (cmdP[0]);
    cmdP[0] <= False;
    Bit#(8) c = cmdV[0];
    if (lockedR || c == 8'h04) begin
      lockedR <= True;
      busyR   <= False;
      doneR   <= False;
      for (Integer i = 0; i < 8; i = i + 1) begin
        opA[i] <= 0;
        opB[i] <= 0;
        res[i] <= 0;
      end
    end else if (c == 8'h03) begin
      if (cfg.secWipe) begin
        for (Integer i = 0; i < 8; i = i + 1) begin
          opA[i] <= 0;
          opB[i] <= 0;
          res[i] <= 0;
        end
        wipedR <= True;
      end
      busyR <= False;
      doneR <= True;
    end else if (c == 8'h01 || c == 8'h02) begin
      Vector#(8, Bit#(32)) av = readVReg(opA);
      Vector#(8, Bit#(32)) bv = readVReg(opB);
      Vector#(8, Bit#(32)) outv = (c == 8'h01) ? bnAdd256(av, bv) : bnSub256(av, bv);
      for (Integer i = 0; i < 8; i = i + 1) res[i] <= outv[i];
      wipedR <= False;
      busyR  <= False;
      doneR  <= True;
    end
  endrule

  interface RegIf regs;
    method ActionValue#(RegRsp#(dw)) access(RegReq#(aw, dw) req);
      Bit#(8) a = truncate(req.addr);
      if (req.write && r.ctrl[0] == 1'b1) begin
        Bit#(32) v = truncate(req.wdata);
        Bit#(3) idx = r.limb_idx[2:0];
        if (a == 8'h08 && !lockedR) opA[idx] <= v;
        else if (a == 8'h0C && !lockedR) opB[idx] <= v;
        else if (a == 8'h10 && v[7:0] != 0) begin
          if (v[7:0] == 8'h04) lockedR <= True;
          cmdP[1] <= True;
          cmdV[1] <= v[7:0];
        end
      end
      let rsp <- r.regs.access(req);
      return rsp;
    endmethod
  endinterface

  method Bool irq = (doneR || lockedR) && (r.ctrl[1] == 1'b1);
endmodule

endpackage
