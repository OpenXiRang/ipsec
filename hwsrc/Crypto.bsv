package Crypto;

import Vector::*;
import RegIf::*;
import CryptoRegs::*;
import Aes128::*;
import Sm4::*;
import Sha256::*;

typedef struct {
  Bool aes;
  Bool sha256;
  Bool sm4;
} CryptoCfg;

interface CryptoIfc#(numeric type aw, numeric type dw);
  interface RegIf#(aw, dw) regs;
  (* always_ready *) method Bool irq;
endinterface

typedef enum { Idle, AesKexp, AesRun, Sm4Kexp, Sm4Run, ShaRun } EngineSt deriving (Bits, Eq);

module mkCrypto#(CryptoCfg cfg)(CryptoIfc#(aw, dw))
    provisos (Mul#(TDiv#(dw, 8), 8, dw), Add#(_a, 8, aw),
              Add#(_b, 1, dw), Add#(_c, 2, dw), Add#(_d, 32, dw));

  CryptoRegsIfc#(aw, dw) r <- mkCryptoRegs;

  Vector#(4, Reg#(Bit#(32)))  keyR   <- replicateM(mkReg(0));
  Vector#(8, Reg#(Bit#(32)))  doutR  <- replicateM(mkReg(0));
  Reg#(EngineSt)              st     <- mkReg(Idle);
  Reg#(UInt#(6))              rnd    <- mkReg(0);
  Reg#(Bool)                  decLat <- mkReg(False);
  Reg#(Bool)                  zeroedR <- mkReg(False);
  Reg#(Bool)                  doneEv  <- mkReg(False);

  Vector#(11, Reg#(Bit#(128))) aesRk   <- replicateM(mkReg(0));
  Reg#(Bit#(128))              aesCurK <- mkReg(0);
  Reg#(Bit#(128))              aesSt   <- mkReg(0);

  Vector#(32, Reg#(Bit#(32))) sm4Rk <- replicateM(mkReg(0));
  Vector#(4,  Reg#(Bit#(32))) sm4K  <- replicateM(mkReg(0));
  Vector#(4,  Reg#(Bit#(32))) sm4X  <- replicateM(mkReg(0));

  Vector#(16, Reg#(Bit#(32))) shaW    <- replicateM(mkReg(0));
  Vector#(8,  Reg#(Bit#(32))) shaV    <- replicateM(mkReg(0));
  Vector#(8,  Reg#(Bit#(32))) shaBase <- replicateM(mkReg(0));
  Vector#(8,  Reg#(Bit#(32))) shaH    <- replicateM(mkReg(0));

  Vector#(4, Array#(Reg#(Maybe#(Bit#(32))))) kPend <- replicateM(mkCReg(2, tagged Invalid));
  Reg#(Bool) startPend[2] <- mkCReg(2, False);
  Reg#(Bool) zeroPend[2]  <- mkCReg(2, False);
  Reg#(Bool) injPend[2]   <- mkCReg(2, False);

  rule mark;
    if (r.key0_wr) kPend[0][1] <= tagged Valid r.key0_wr_val;
    if (r.key1_wr) kPend[1][1] <= tagged Valid r.key1_wr_val;
    if (r.key2_wr) kPend[2][1] <= tagged Valid r.key2_wr_val;
    if (r.key3_wr) kPend[3][1] <= tagged Valid r.key3_wr_val;
    if (r.ctrl_start_wr   && r.ctrl_start_wr_val   == 1) startPend[1] <= True;
    if (r.ctrl_zeroize_wr && r.ctrl_zeroize_wr_val == 1) zeroPend[1]  <= True;
    if (r.irq_set_wr      && r.irq_set_wr_val      == 1) injPend[1]   <= True;
  endrule

  rule show;
    r.dout_in(readVReg(doutR));
    r.sts_busy_in(pack(st != Idle));
    r.sts_zeroed_in(pack(zeroedR));
    if (doneEv || injPend[0]) r.sts_done_set(1);
    r.arch_id_in(32'h0800_0002);
    r.cap_in({29'b0, pack(cfg.sm4), pack(cfg.sha256), pack(cfg.aes)});
    r.version_in(32'h0001_0000);
  endrule

  rule step;
    Bool nDone = False;

    if (zeroPend[0]) begin
      for (Integer i = 0; i < 4; i = i + 1) keyR[i] <= 0;
      for (Integer i = 0; i < 8; i = i + 1) begin
        doutR[i] <= 0;
        shaH[i]  <= 0;
      end
      aesCurK <= 0;
      aesSt   <= 0;
      st      <= Idle;
      zeroedR <= True;
    end else begin
      Bool anyK = False;
      for (Integer i = 0; i < 4; i = i + 1) begin
        if (kPend[i][0] matches tagged Valid .kv) begin
          keyR[i] <= kv;
          anyK = True;
        end
      end
      if (anyK) zeroedR <= False;

      case (st)
        Idle: begin
          if (startPend[0]) begin
            if (r.ctrl_alg == 2'd0 && cfg.aes) begin
              Bit#(128) k0 = {keyR[0], keyR[1], keyR[2], keyR[3]};
              aesRk[0] <= k0;
              aesCurK  <= k0;
              aesSt    <= {r.din[0], r.din[1], r.din[2], r.din[3]};
              rnd      <= 0;
              decLat   <= (r.ctrl_dec == 1);
              st       <= AesKexp;
            end else if (r.ctrl_alg == 2'd1 && cfg.sm4) begin
              sm4K[0] <= keyR[0] ^ 32'hA3B1BAC6;
              sm4K[1] <= keyR[1] ^ 32'h56AA3350;
              sm4K[2] <= keyR[2] ^ 32'h677D9197;
              sm4K[3] <= keyR[3] ^ 32'hB27022DC;
              sm4X[0] <= r.din[0];
              sm4X[1] <= r.din[1];
              sm4X[2] <= r.din[2];
              sm4X[3] <= r.din[3];
              rnd     <= 0;
              decLat  <= (r.ctrl_dec == 1);
              st      <= Sm4Kexp;
            end else if (r.ctrl_alg == 2'd2 && cfg.sha256) begin
              for (Integer i = 0; i < 16; i = i + 1) shaW[i] <= r.din[i];
              for (Integer i = 0; i < 8; i = i + 1) begin
                Bit#(32) iv = (r.ctrl_sha_init == 1) ? shaH0(fromInteger(i)) : shaH[i];
                shaV[i]    <= iv;
                shaBase[i] <= iv;
              end
              rnd <= 0;
              st  <= ShaRun;
            end
          end
        end

        AesKexp: begin
          Bit#(128) nk = aesKeyNext(aesCurK, truncate(rnd));
          aesRk[rnd + 1] <= nk;
          aesCurK        <= nk;
          if (rnd == 9) begin
            aesSt <= aesSt ^ (decLat ? nk : aesRk[0]);
            rnd   <= 0;
            st    <= AesRun;
          end else begin
            rnd <= rnd + 1;
          end
        end

        AesRun: begin
          Bit#(128) rk = decLat ? aesRk[9 - rnd] : aesRk[rnd + 1];
          Bit#(128) ns = decLat ? aesDecRound(aesSt, rk, rnd == 9)
                                : aesEncRound(aesSt, rk, rnd == 9);
          aesSt <= ns;
          if (rnd == 9) begin
            doutR[0] <= ns[127:96];
            doutR[1] <= ns[95:64];
            doutR[2] <= ns[63:32];
            doutR[3] <= ns[31:0];
            st       <= Idle;
            nDone     = True;
          end else begin
            rnd <= rnd + 1;
          end
        end

        Sm4Kexp: begin
          Bit#(32) nki = sm4K[0] ^ sm4Tprime(sm4K[1] ^ sm4K[2] ^ sm4K[3] ^ sm4Ck(truncate(rnd)));
          sm4K[0]    <= sm4K[1];
          sm4K[1]    <= sm4K[2];
          sm4K[2]    <= sm4K[3];
          sm4K[3]    <= nki;
          sm4Rk[rnd] <= nki;
          if (rnd == 31) begin
            rnd <= 0;
            st  <= Sm4Run;
          end else begin
            rnd <= rnd + 1;
          end
        end

        Sm4Run: begin
          Bit#(32) rki = decLat ? sm4Rk[31 - rnd] : sm4Rk[rnd];
          Bit#(32) nxi = sm4X[0] ^ sm4T(sm4X[1] ^ sm4X[2] ^ sm4X[3] ^ rki);
          sm4X[0] <= sm4X[1];
          sm4X[1] <= sm4X[2];
          sm4X[2] <= sm4X[3];
          sm4X[3] <= nxi;
          if (rnd == 31) begin
            doutR[0] <= nxi;
            doutR[1] <= sm4X[3];
            doutR[2] <= sm4X[2];
            doutR[3] <= sm4X[1];
            st       <= Idle;
            nDone     = True;
          end else begin
            rnd <= rnd + 1;
          end
        end

        ShaRun: begin
          Bit#(32) wcur = 0;
          if (rnd < 16) begin
            UInt#(4) widx = truncate(rnd);
            wcur = shaW[widx];
          end else begin
            wcur = shaS1(shaW[14]) + shaW[9] + shaS0(shaW[1]) + shaW[0];
            for (Integer i = 0; i < 15; i = i + 1) shaW[i] <= shaW[i + 1];
            shaW[15] <= wcur;
          end
          Bit#(32) t1 = shaV[7] + shaCapS1(shaV[4]) + shaCh(shaV[4], shaV[5], shaV[6]) + shaK(rnd) + wcur;
          Bit#(32) t2 = shaCapS0(shaV[0]) + shaMaj(shaV[0], shaV[1], shaV[2]);
          Vector#(8, Bit#(32)) nv;
          nv[0] = t1 + t2;
          nv[1] = shaV[0];
          nv[2] = shaV[1];
          nv[3] = shaV[2];
          nv[4] = shaV[3] + t1;
          nv[5] = shaV[4];
          nv[6] = shaV[5];
          nv[7] = shaV[6];
          for (Integer i = 0; i < 8; i = i + 1) shaV[i] <= nv[i];
          if (rnd == 63) begin
            for (Integer i = 0; i < 8; i = i + 1) begin
              Bit#(32) hn = shaBase[i] + nv[i];
              shaH[i]  <= hn;
              doutR[i] <= hn;
            end
            st    <= Idle;
            nDone  = True;
          end else begin
            rnd <= rnd + 1;
          end
        end
      endcase
    end

    doneEv <= nDone;
    for (Integer i = 0; i < 4; i = i + 1) kPend[i][0] <= tagged Invalid;
    startPend[0] <= False;
    zeroPend[0]  <= False;
    injPend[0]   <= False;
  endrule

  interface regs = r.regs;
  method Bool irq = (r.ctrl_irq_en == 1) && (r.sts_done == 1);
endmodule

endpackage
