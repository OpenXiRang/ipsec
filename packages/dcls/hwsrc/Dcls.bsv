package Dcls;

interface DclsIfc#(numeric type dw);
  method Action step(Bit#(dw) primaryOut, Bit#(dw) shadowOut, Bool unlockRst);
  method Bool   lockstepFault;
endinterface

module mkDcls(DclsIfc#(dw));
  Reg#(Bit#(dw)) d0    <- mkReg(0);
  Reg#(Bit#(dw)) d1    <- mkReg(0);
  Reg#(Bool)     warm0 <- mkReg(False);
  Reg#(Bool)     warm1 <- mkReg(False);
  Reg#(Bool)     flt   <- mkReg(False);

  method Action step(Bit#(dw) primaryOut, Bit#(dw) shadowOut, Bool unlockRst);
    d0 <= primaryOut;
    d1 <= d0;
    warm0 <= True;
    warm1 <= warm0;
    if (unlockRst) flt <= False;
    else if (warm1 && (d1 != shadowOut)) flt <= True;
  endmethod
  method Bool lockstepFault = flt;
endmodule
import RegIf::*;

typedef struct { Bit#(0) none; } DclsCfg;

interface DclsNodeIfc#(numeric type aw, numeric type dw);
  interface RegIf#(aw, dw) regs;
endinterface

module mkDclsNode#(DclsCfg cfg)(DclsNodeIfc#(aw, dw))
    provisos (Add#(a__, 8, aw), Add#(b__, 32, dw));
  DclsIfc#(32) core <- mkDcls;
  Reg#(Bit#(32)) shadowR <- mkReg(0);
  interface RegIf regs;
    method ActionValue#(RegRsp#(dw)) access(RegReq#(aw, dw) r);
      Bit#(8) off = truncate(r.addr);
      Bit#(32) wd = truncate(r.wdata);
      Bit#(32) rd = 0;
      Bool err = False;
      if (r.write) begin
        case (off)
          8'h00: core.step(wd, shadowR, False);
          8'h04: shadowR <= wd;
          8'h08: core.step(0, 0, True);
          default: err = True;
        endcase
      end else begin
        case (off)
          8'h00: rd = zeroExtend(pack(core.lockstepFault));
          8'h04: rd = shadowR;
          default: err = True;
        endcase
      end
      return RegRsp { rdata: zeroExtend(rd), err: err };
    endmethod
  endinterface
endmodule
endpackage

