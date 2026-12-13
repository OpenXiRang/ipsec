"""PUF behavioral testbench: enroll, reconstruct stability, read lock, and optional tamper wipe."""
import json
import pathlib
import sys

out = pathlib.Path(sys.argv[1] if len(sys.argv) > 1 else ".").resolve()
out.mkdir(parents=True, exist_ok=True)
cfg = json.loads(sys.argv[2]) if len(sys.argv) > 2 else {}
label = cfg.get("label", "")
k = cfg.get("knobs") or {}
words = int(k.get("words", 8))
tamper = bool(k.get("tamper", True))

(out / f"Puf{label}Tb.bsv").write_text(f'''package Puf{label}Tb;

import ConfigReg::*;
import RegIf::*;
import Puf::*;

(* synthesize *)
module mkPuf{label}Tb(Empty);
  PufIfc#(8, 32, {words}) dut <- mkPuf(PufCfg {{ tamper: {str(tamper).title()} }});
  Reg#(Bit#(8)) step <- mkConfigReg(0);
  Reg#(Bit#(32)) savedKey <- mkReg(0);
  Reg#(Bool) bad <- mkReg(False);
  Reg#(Bool) irqObs <- mkConfigReg(False);

  rule obs_irq;
    irqObs <= dut.irq;
  endrule

  rule run;
    Bool failNow = False;
    case (step)
      0: noAction;
      1: begin
        let _ <- dut.regs.access(RegReq {{ addr: 8'h1C, write: True, wdata: 32'h1, wstrb: 4'hF }});
      end
      2: begin
        let _ <- dut.regs.access(RegReq {{ addr: 8'h00, write: True, wdata: 32'hCAFE_1234, wstrb: 4'hF }});
      end
      3: begin
        let _ <- dut.regs.access(RegReq {{ addr: 8'h08, write: True, wdata: 32'h1, wstrb: 4'hF }}); // enroll
      end
      6: begin
        let ko <- dut.regs.access(RegReq {{ addr: 8'h14, write: False, wdata: 0, wstrb: 4'hF }});
        let st <- dut.regs.access(RegReq {{ addr: 8'h18, write: False, wdata: 0, wstrb: 4'hF }});
        if (!irqObs || ko.rdata == 0 || st.rdata[1:0] != 2'b11) begin
          $display("FAIL enroll k=%08h st=%08h irq=%b", ko.rdata, st.rdata, irqObs);
          failNow = True;
        end
        savedKey <= ko.rdata;
      end
      7: begin
        let _ <- dut.regs.access(RegReq {{ addr: 8'h08, write: True, wdata: 32'h2, wstrb: 4'hF }}); // reconstruct
      end
      10: begin
        let ko <- dut.regs.access(RegReq {{ addr: 8'h14, write: False, wdata: 0, wstrb: 4'hF }});
        if (ko.rdata != savedKey) begin
          $display("FAIL reconstruct k=%08h exp=%08h", ko.rdata, savedKey);
          failNow = True;
        end
      end
      11: begin
        let _ <- dut.regs.access(RegReq {{ addr: 8'h08, write: True, wdata: 32'h{4 if tamper else 3}, wstrb: 4'hF }}); // tamper or lock
      end
      12: begin
        let ko <- dut.regs.access(RegReq {{ addr: 8'h14, write: False, wdata: 0, wstrb: 4'hF }});
        if (ko.rdata != 0) begin
          $display("FAIL mask after lock/tamper k=%08h", ko.rdata);
          failNow = True;
        end
      end
      default: if (step >= 14) begin
        if (bad || failNow) $finish(1);
        else begin $display("PASS PufTb"); $finish(0); end
      end
    endcase
    if (failNow) bad <= True;
    step <= step + 1;
  endrule
endmodule

endpackage
''', encoding="utf-8")
