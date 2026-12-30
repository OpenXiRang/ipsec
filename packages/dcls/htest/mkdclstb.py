"""dcls behavior testbench: 2-cycle lockstep match, fault injection + XOR syndrome, and unlock reset."""
import json, pathlib, sys
out = pathlib.Path(sys.argv[1] if len(sys.argv) > 1 else ".").resolve(); out.mkdir(parents=True, exist_ok=True)
cfg = json.loads(sys.argv[2]) if len(sys.argv) > 2 else {}; label = cfg.get("label", "")
(out / f"Dcls{label}Tb.bsv").write_text(f"""package Dcls{label}Tb;
import ConfigReg::*; import RegIf::*; import Dcls::*;
(* synthesize *)
module mkDcls{label}Tb(Empty);
  DclsNodeIfc#(8, 32) dut <- mkDclsNode(DclsCfg {{ none: 0 }});
  Reg#(Bit#(8)) cyc <- mkConfigReg(0);
  Reg#(Bool) bad <- mkReg(False);
  rule tick; cyc <= cyc + 1; if (cyc > 200) begin $display("TIMEOUT"); $finish(1); end endrule
  rule step (cyc >= 2 && cyc[0] == 0);
    Bool f = False;
    case (cyc >> 1)
      1: begin let _ <- dut.regs.access(RegReq {{ addr: 8'h04, write: True, wdata: 32'hAAAA_5555, wstrb: 4'hF }}); end
      2: begin let _ <- dut.regs.access(RegReq {{ addr: 8'h00, write: True, wdata: 32'hAAAA_5555, wstrb: 4'hF }}); end
      3: begin let _ <- dut.regs.access(RegReq {{ addr: 8'h00, write: True, wdata: 32'hAAAA_5555, wstrb: 4'hF }}); end
      4: begin let _ <- dut.regs.access(RegReq {{ addr: 8'h00, write: True, wdata: 32'hAAAA_5555, wstrb: 4'hF }}); end
      5: begin let s <- dut.regs.access(RegReq {{ addr: 8'h00, write: False, wdata: 0, wstrb: 4'hF }}); if (s.rdata[0] != 0) begin $display("FAIL false_fault=%08h", s.rdata); f = True; end end
      6: begin let _ <- dut.regs.access(RegReq {{ addr: 8'h04, write: True, wdata: 32'hAAAA_5550, wstrb: 4'hF }}); end
      7: begin let _ <- dut.regs.access(RegReq {{ addr: 8'h00, write: True, wdata: 32'hAAAA_5555, wstrb: 4'hF }}); end
      8: begin let s <- dut.regs.access(RegReq {{ addr: 8'h00, write: False, wdata: 0, wstrb: 4'hF }}); if (s.rdata[0] != 1) begin $display("FAIL fault=%08h", s.rdata); f = True; end end
      9: begin let syn <- dut.regs.access(RegReq {{ addr: 8'h10, write: False, wdata: 0, wstrb: 4'hF }}); if (syn.rdata != 32'h5) begin $display("FAIL syn=%08h", syn.rdata); f = True; end end
      10: begin let _ <- dut.regs.access(RegReq {{ addr: 8'h08, write: True, wdata: 32'h1, wstrb: 4'hF }}); end
      11: begin
        let s <- dut.regs.access(RegReq {{ addr: 8'h00, write: False, wdata: 0, wstrb: 4'hF }});
        if (s.rdata[0] != 0) begin $display("FAIL unlock=%08h", s.rdata); f = True; end
        if (bad || f) $finish(1);
        $display("PASS dcls"); $finish(0);
      end
    endcase
    if (f) bad <= True;
  endrule
endmodule
endpackage
""", encoding="utf-8", newline="\n")
