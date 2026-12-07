package Sha256;

function Bit#(32) rotr32(Bit#(32) x, Integer n) = (x >> n) | (x << (32 - n));

function Bit#(32) shaK(UInt#(6) i);
  case (i)
    0:  return 32'h428a2f98; 1:  return 32'h71374491; 2:  return 32'hb5c0fbcf; 3:  return 32'he9b5dba5;
    4:  return 32'h3956c25b; 5:  return 32'h59f111f1; 6:  return 32'h923f82a4; 7:  return 32'hab1c5ed5;
    8:  return 32'hd807aa98; 9:  return 32'h12835b01; 10: return 32'h243185be; 11: return 32'h550c7dc3;
    12: return 32'h72be5d74; 13: return 32'h80deb1fe; 14: return 32'h9bdc06a7; 15: return 32'hc19bf174;
    16: return 32'he49b69c1; 17: return 32'hefbe4786; 18: return 32'h0fc19dc6; 19: return 32'h240ca1cc;
    20: return 32'h2de92c6f; 21: return 32'h4a7484aa; 22: return 32'h5cb0a9dc; 23: return 32'h76f988da;
    24: return 32'h983e5152; 25: return 32'ha831c66d; 26: return 32'hb00327c8; 27: return 32'hbf597fc7;
    28: return 32'hc6e00bf3; 29: return 32'hd5a79147; 30: return 32'h06ca6351; 31: return 32'h14292967;
    32: return 32'h27b70a85; 33: return 32'h2e1b2138; 34: return 32'h4d2c6dfc; 35: return 32'h53380d13;
    36: return 32'h650a7354; 37: return 32'h766a0abb; 38: return 32'h81c2c92e; 39: return 32'h92722c85;
    40: return 32'ha2bfe8a1; 41: return 32'ha81a664b; 42: return 32'hc24b8b70; 43: return 32'hc76c51a3;
    44: return 32'hd192e819; 45: return 32'hd6990624; 46: return 32'hf40e3585; 47: return 32'h106aa070;
    48: return 32'h19a4c116; 49: return 32'h1e376c08; 50: return 32'h2748774c; 51: return 32'h34b0bcb5;
    52: return 32'h391c0cb3; 53: return 32'h4ed8aa4a; 54: return 32'h5b9cca4f; 55: return 32'h682e6ff3;
    56: return 32'h748f82ee; 57: return 32'h78a5636f; 58: return 32'h84c87814; 59: return 32'h8cc70208;
    60: return 32'h90befffa; 61: return 32'ha4506ceb; 62: return 32'hbef9a3f7; default: return 32'hc67178f2;
  endcase
endfunction

function Bit#(32) shaH0(UInt#(3) i);
  case (i)
    0: return 32'h6a09e667; 1: return 32'hbb67ae85; 2: return 32'h3c6ef372; 3: return 32'ha54ff53a;
    4: return 32'h510e527f; 5: return 32'h9b05688c; 6: return 32'h1f83d9ab; default: return 32'h5be0cd19;
  endcase
endfunction

function Bit#(32) shaS0(Bit#(32) x) = rotr32(x, 7) ^ rotr32(x, 18) ^ (x >> 3);
function Bit#(32) shaS1(Bit#(32) x) = rotr32(x, 17) ^ rotr32(x, 19) ^ (x >> 10);
function Bit#(32) shaCapS0(Bit#(32) x) = rotr32(x, 2) ^ rotr32(x, 13) ^ rotr32(x, 22);
function Bit#(32) shaCapS1(Bit#(32) x) = rotr32(x, 6) ^ rotr32(x, 11) ^ rotr32(x, 25);
function Bit#(32) shaCh(Bit#(32) x, Bit#(32) y, Bit#(32) z) = (x & y) ^ (~x & z);
function Bit#(32) shaMaj(Bit#(32) x, Bit#(32) y, Bit#(32) z) = (x & y) ^ (x & z) ^ (y & z);

endpackage
