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
endpackage
