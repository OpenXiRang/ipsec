"""OTBN behavioral testbench: 256-bit add with carry across limbs, sec_wipe, and fault_lock."""
import json
import pathlib
import sys

out = pathlib.Path(sys.argv[1] if len(sys.argv) > 1 else ".").resolve()
out.mkdir(parents=True, exist_ok=True)
cfg = json.loads(sys.argv[2]) if len(sys.argv) > 2 else {}
label = cfg.get("label", "")
k = cfg.get("knobs") or {}
wdr = int(k.get("wdrRegs", 16))
wipe = bool(k.get("secWipe", True))

(out / f"Otbn{label}Tb.bsv").write_text(f'''package Otbn{label}Tb;

import ConfigReg::*;
import RegIf::*;
import Otbn::*;

(* synthesize *)
module mkOtbn{label}Tb(Empty);
  OtbnIfc#(8, 32, {wdr}) dut <- mkOtbn(OtbnCfg {{ secWipe: {str(wipe).title()} }});
  Reg#(Bit#(8)) step <- mkConfigReg(0);
  Reg#(Bool) bad <- mkConfigReg(False);
  Reg#(Bool) irqObs <- mkConfigReg(False);
  Reg#(Bit#(16)) wdCyc <- mkConfigReg(0);

  rule watchdog;
    wdCyc <= wdCyc + 1;
    if (wdCyc > 500) begin $display("FAIL TIMEOUT OtbnTb"); $finish(1); end
  endrule

  rule obs_irq;
    irqObs <= dut.irq;
  endrule

  rule run;
    Bool failNow = False;
    case (step)
      0: noAction;
      1: begin
        let _ <- dut.regs.access(RegReq {{ addr: 8'h00, write: True, wdata: 32'h3, wstrb: 4'hF }});
      end
      2: begin
        let _ <- dut.regs.access(RegReq {{ addr: 8'h04, write: True, wdata: 32'd0, wstrb: 4'hF }});
      end
      3: begin
        let _ <- dut.regs.access(RegReq {{ addr: 8'h08, write: True, wdata: 32'hFFFF_FFFF, wstrb: 4'hF }});
      end
      4: begin
        let _ <- dut.regs.access(RegReq {{ addr: 8'h0C, write: True, wdata: 32'h0000_0005, wstrb: 4'hF }});
      end
      5: begin
        let _ <- dut.regs.access(RegReq {{ addr: 8'h10, write: True, wdata: 32'h1, wstrb: 4'hF }}); // 256b add -> limb1 carry
      end
      8: begin
        let _ <- dut.regs.access(RegReq {{ addr: 8'h04, write: True, wdata: 32'd1, wstrb: 4'hF }});
      end
      9: begin
        let rs <- dut.regs.access(RegReq {{ addr: 8'h14, write: False, wdata: 0, wstrb: 4'hF }});
        if (!irqObs || rs.rdata != 32'd1) begin $display("FAIL limb1 carry=%08h irq=%b", rs.rdata, irqObs); failNow = True; end
      end
      10: begin
        let _ <- dut.regs.access(RegReq {{ addr: 8'h10, write: True, wdata: 32'h4, wstrb: 4'hF }}); // FAULT_LOCK
      end
      13: begin
        let rs <- dut.regs.access(RegReq {{ addr: 8'h14, write: False, wdata: 0, wstrb: 4'hF }});
        let st <- dut.regs.access(RegReq {{ addr: 8'h18, write: False, wdata: 0, wstrb: 4'hF }});
        if (rs.rdata != 0 || st.rdata[2] != 1'b1 || st.rdata[1] != 1'b0) begin
          $display("FAIL fault lock res=%08h st=%08h", rs.rdata, st.rdata); failNow = True;
        end
      end
      default: if (step >= 15) begin
        if (bad || failNow) $finish(1);
        else begin $display("PASS OtbnTb"); $finish(0); end
      end
    endcase
    if (failNow) bad <= True;
    step <= step + 1;
  endrule
endmodule

endpackage
''', encoding="utf-8", newline="\n")
