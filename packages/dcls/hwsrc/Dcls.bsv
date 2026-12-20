package Dcls;

import RegIf::*;

interface DclsIfc#(numeric type dw);
  method Action step(Bit#(dw) primaryOut, Bit#(dw) shadowOut, Bool unlockRst);
  method Bool   lockstepFault;
endinterface

interface DclsFullIfc#(numeric type dw);
  method Action   step(Bit#(dw) primaryOut, Bit#(dw) shadowOut, Bool unlockRst);
  method Bool     lockstepFault;
  method Bit#(2)  faultRail;      // dual-rail: 2'b01 healthy, 2'b10 fault
  method Bit#(32) faultCycle;
  method Bit#(dw) xorSyndrome;
  method Bit#(dw) primarySnap;
  method Bit#(dw) shadowSnap;
  method Bool     stallTimeout;
endinterface

// ISO 26262 ASIL-D dual-core lockstep comparator: k=2 stagger, first-fault snapshot,
// stall watchdog, and dual-rail complementary alert encoding.
module mkDclsFull#(Bit#(32) maxIdleCycles)(DclsFullIfc#(dw));
  Reg#(Bit#(dw)) d0     <- mkReg(0);
  Reg#(Bit#(dw)) d1     <- mkReg(0);
  Reg#(Bool)     warm0  <- mkReg(False);
  Reg#(Bool)     warm1  <- mkReg(False);
  Reg#(Bool)     flt    <- mkReg(False);
  Reg#(Bool)     stallF <- mkReg(False);
  Reg#(Bit#(32)) cycR   <- mkReg(0);
  Reg#(Bit#(32)) fCycR  <- mkReg(0);
  Reg#(Bit#(dw)) pSnapR <- mkReg(0);
  Reg#(Bit#(dw)) sSnapR <- mkReg(0);
  Reg#(Bit#(dw)) synR   <- mkReg(0);
  Reg#(Bit#(32)) idleR  <- mkReg(0);

  method Action step(Bit#(dw) primaryOut, Bit#(dw) shadowOut, Bool unlockRst);
    cycR  <= cycR + 32'd1;
    d0    <= primaryOut;
    d1    <= d0;
    warm0 <= True;
    warm1 <= warm0;
    if (unlockRst) begin
      flt    <= False;
      stallF <= False;
      idleR  <= 0;
    end else begin
      if (primaryOut == d0) begin
        if (maxIdleCycles != 0 && idleR >= maxIdleCycles) begin
          stallF <= True;
          flt    <= True;
        end else idleR <= idleR + 32'd1;
      end else idleR <= 0;

      if (warm1 && (d1 != shadowOut) && !flt) begin
        flt    <= True;
        fCycR  <= cycR;
        pSnapR <= d1;
        sSnapR <= shadowOut;
        synR   <= d1 ^ shadowOut;
      end
    end
  endmethod

  method Bool     lockstepFault = flt;
  method Bit#(2)  faultRail     = flt ? 2'b10 : 2'b01;
  method Bit#(32) faultCycle    = fCycR;
  method Bit#(dw) xorSyndrome   = synR;
  method Bit#(dw) primarySnap   = pSnapR;
  method Bit#(dw) shadowSnap    = sSnapR;
  method Bool     stallTimeout  = stallF;
endmodule

module mkDcls(DclsIfc#(dw));
  DclsFullIfc#(dw) core <- mkDclsFull(32'd0);
  method Action step(Bit#(dw) primaryOut, Bit#(dw) shadowOut, Bool unlockRst) = core.step(primaryOut, shadowOut, unlockRst);
  method Bool   lockstepFault = core.lockstepFault;
endmodule

typedef struct { Bit#(0) none; } DclsCfg;

interface DclsNodeIfc#(numeric type aw, numeric type dw);
  interface RegIf#(aw, dw) regs;
endinterface

module mkDclsNode#(DclsCfg cfg)(DclsNodeIfc#(aw, dw))
    provisos (Add#(a__, 8, aw), Add#(b__, 32, dw));
  DclsFullIfc#(32) core <- mkDclsFull(32'd0);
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
          8'h00: rd = {28'd0, pack(core.stallTimeout), core.faultRail, pack(core.lockstepFault)};
          8'h04: rd = shadowR;
          8'h0c: rd = core.faultCycle;
          8'h10: rd = core.xorSyndrome;
          8'h14: rd = core.primarySnap;
          8'h18: rd = core.shadowSnap;
          default: err = True;
        endcase
      end
      return RegRsp { rdata: zeroExtend(rd), err: err };
    endmethod
  endinterface
endmodule

endpackage
