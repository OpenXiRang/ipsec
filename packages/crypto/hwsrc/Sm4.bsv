package Sm4;

function Bit#(8) sm4Sbox(Bit#(8) x);
  case (x)
    8'h00: return 8'hd6; 8'h01: return 8'h90; 8'h02: return 8'he9; 8'h03: return 8'hfe;
    8'h04: return 8'hcc; 8'h05: return 8'he1; 8'h06: return 8'h3d; 8'h07: return 8'hb7;
    8'h08: return 8'h16; 8'h09: return 8'hb6; 8'h0a: return 8'h14; 8'h0b: return 8'hc2;
    8'h0c: return 8'h28; 8'h0d: return 8'hfb; 8'h0e: return 8'h2c; 8'h0f: return 8'h05;
    8'h10: return 8'h2b; 8'h11: return 8'h67; 8'h12: return 8'h9a; 8'h13: return 8'h76;
    8'h14: return 8'h2a; 8'h15: return 8'hbe; 8'h16: return 8'h04; 8'h17: return 8'hc3;
    8'h18: return 8'haa; 8'h19: return 8'h44; 8'h1a: return 8'h13; 8'h1b: return 8'h26;
    8'h1c: return 8'h49; 8'h1d: return 8'h86; 8'h1e: return 8'h06; 8'h1f: return 8'h99;
    8'h20: return 8'h9c; 8'h21: return 8'h42; 8'h22: return 8'h50; 8'h23: return 8'hf4;
    8'h24: return 8'h91; 8'h25: return 8'hef; 8'h26: return 8'h98; 8'h27: return 8'h7a;
    8'h28: return 8'h33; 8'h29: return 8'h54; 8'h2a: return 8'h0b; 8'h2b: return 8'h43;
    8'h2c: return 8'hed; 8'h2d: return 8'hcf; 8'h2e: return 8'hac; 8'h2f: return 8'h62;
    8'h30: return 8'he4; 8'h31: return 8'hb3; 8'h32: return 8'h1c; 8'h33: return 8'ha9;
    8'h34: return 8'hc9; 8'h35: return 8'h08; 8'h36: return 8'he8; 8'h37: return 8'h95;
    8'h38: return 8'h80; 8'h39: return 8'hdf; 8'h3a: return 8'h94; 8'h3b: return 8'hfa;
    8'h3c: return 8'h75; 8'h3d: return 8'h8f; 8'h3e: return 8'h3f; 8'h3f: return 8'ha6;
    8'h40: return 8'h47; 8'h41: return 8'h07; 8'h42: return 8'ha7; 8'h43: return 8'hfc;
    8'h44: return 8'hf3; 8'h45: return 8'h73; 8'h46: return 8'h17; 8'h47: return 8'hba;
    8'h48: return 8'h83; 8'h49: return 8'h59; 8'h4a: return 8'h3c; 8'h4b: return 8'h19;
    8'h4c: return 8'he6; 8'h4d: return 8'h85; 8'h4e: return 8'h4f; 8'h4f: return 8'ha8;
    8'h50: return 8'h68; 8'h51: return 8'h6b; 8'h52: return 8'h81; 8'h53: return 8'hb2;
    8'h54: return 8'h71; 8'h55: return 8'h64; 8'h56: return 8'hda; 8'h57: return 8'h8b;
    8'h58: return 8'hf8; 8'h59: return 8'heb; 8'h5a: return 8'h0f; 8'h5b: return 8'h4b;
    8'h5c: return 8'h70; 8'h5d: return 8'h56; 8'h5e: return 8'h9d; 8'h5f: return 8'h35;
    8'h60: return 8'h1e; 8'h61: return 8'h24; 8'h62: return 8'h0e; 8'h63: return 8'h5e;
    8'h64: return 8'h63; 8'h65: return 8'h58; 8'h66: return 8'hd1; 8'h67: return 8'ha2;
    8'h68: return 8'h25; 8'h69: return 8'h22; 8'h6a: return 8'h7c; 8'h6b: return 8'h3b;
    8'h6c: return 8'h01; 8'h6d: return 8'h21; 8'h6e: return 8'h78; 8'h6f: return 8'h87;
    8'h70: return 8'hd4; 8'h71: return 8'h00; 8'h72: return 8'h46; 8'h73: return 8'h57;
    8'h74: return 8'h9f; 8'h75: return 8'hd3; 8'h76: return 8'h27; 8'h77: return 8'h52;
    8'h78: return 8'h4c; 8'h79: return 8'h36; 8'h7a: return 8'h02; 8'h7b: return 8'he7;
    8'h7c: return 8'ha0; 8'h7d: return 8'hc4; 8'h7e: return 8'hc8; 8'h7f: return 8'h9e;
    8'h80: return 8'hea; 8'h81: return 8'hbf; 8'h82: return 8'h8a; 8'h83: return 8'hd2;
    8'h84: return 8'h40; 8'h85: return 8'hc7; 8'h86: return 8'h38; 8'h87: return 8'hb5;
    8'h88: return 8'ha3; 8'h89: return 8'hf7; 8'h8a: return 8'hf2; 8'h8b: return 8'hce;
    8'h8c: return 8'hf9; 8'h8d: return 8'h61; 8'h8e: return 8'h15; 8'h8f: return 8'ha1;
    8'h90: return 8'he0; 8'h91: return 8'hae; 8'h92: return 8'h5d; 8'h93: return 8'ha4;
    8'h94: return 8'h9b; 8'h95: return 8'h34; 8'h96: return 8'h1a; 8'h97: return 8'h55;
    8'h98: return 8'had; 8'h99: return 8'h93; 8'h9a: return 8'h32; 8'h9b: return 8'h30;
    8'h9c: return 8'hf5; 8'h9d: return 8'h8c; 8'h9e: return 8'hb1; 8'h9f: return 8'he3;
    8'ha0: return 8'h1d; 8'ha1: return 8'hf6; 8'ha2: return 8'he2; 8'ha3: return 8'h2e;
    8'ha4: return 8'h82; 8'ha5: return 8'h66; 8'ha6: return 8'hca; 8'ha7: return 8'h60;
    8'ha8: return 8'hc0; 8'ha9: return 8'h29; 8'haa: return 8'h23; 8'hab: return 8'hab;
    8'hac: return 8'h0d; 8'had: return 8'h53; 8'hae: return 8'h4e; 8'haf: return 8'h6f;
    8'hb0: return 8'hd5; 8'hb1: return 8'hdb; 8'hb2: return 8'h37; 8'hb3: return 8'h45;
    8'hb4: return 8'hde; 8'hb5: return 8'hfd; 8'hb6: return 8'h8e; 8'hb7: return 8'h2f;
    8'hb8: return 8'h03; 8'hb9: return 8'hff; 8'hba: return 8'h6a; 8'hbb: return 8'h72;
    8'hbc: return 8'h6d; 8'hbd: return 8'h6c; 8'hbe: return 8'h5b; 8'hbf: return 8'h51;
    8'hc0: return 8'h8d; 8'hc1: return 8'h1b; 8'hc2: return 8'haf; 8'hc3: return 8'h92;
    8'hc4: return 8'hbb; 8'hc5: return 8'hdd; 8'hc6: return 8'hbc; 8'hc7: return 8'h7f;
    8'hc8: return 8'h11; 8'hc9: return 8'hd9; 8'hca: return 8'h5c; 8'hcb: return 8'h41;
    8'hcc: return 8'h1f; 8'hcd: return 8'h10; 8'hce: return 8'h5a; 8'hcf: return 8'hd8;
    8'hd0: return 8'h0a; 8'hd1: return 8'hc1; 8'hd2: return 8'h31; 8'hd3: return 8'h88;
    8'hd4: return 8'ha5; 8'hd5: return 8'hcd; 8'hd6: return 8'h7b; 8'hd7: return 8'hbd;
    8'hd8: return 8'h2d; 8'hd9: return 8'h74; 8'hda: return 8'hd0; 8'hdb: return 8'h12;
    8'hdc: return 8'hb8; 8'hdd: return 8'he5; 8'hde: return 8'hb4; 8'hdf: return 8'hb0;
    8'he0: return 8'h89; 8'he1: return 8'h69; 8'he2: return 8'h97; 8'he3: return 8'h4a;
    8'he4: return 8'h0c; 8'he5: return 8'h96; 8'he6: return 8'h77; 8'he7: return 8'h7e;
    8'he8: return 8'h65; 8'he9: return 8'hb9; 8'hea: return 8'hf1; 8'heb: return 8'h09;
    8'hec: return 8'hc5; 8'hed: return 8'h6e; 8'hee: return 8'hc6; 8'hef: return 8'h84;
    8'hf0: return 8'h18; 8'hf1: return 8'hf0; 8'hf2: return 8'h7d; 8'hf3: return 8'hec;
    8'hf4: return 8'h3a; 8'hf5: return 8'hdc; 8'hf6: return 8'h4d; 8'hf7: return 8'h20;
    8'hf8: return 8'h79; 8'hf9: return 8'hee; 8'hfa: return 8'h5f; 8'hfb: return 8'h3e;
    8'hfc: return 8'hd7; 8'hfd: return 8'hcb; 8'hfe: return 8'h39; 8'hff: return 8'h48;
  endcase
endfunction

function Bit#(32) rotl32(Bit#(32) x, Integer n) = (x << n) | (x >> (32 - n));

function Bit#(32) sm4Tau(Bit#(32) a) =
  {sm4Sbox(a[31:24]), sm4Sbox(a[23:16]), sm4Sbox(a[15:8]), sm4Sbox(a[7:0])};

function Bit#(32) sm4T(Bit#(32) x);
  Bit#(32) b = sm4Tau(x);
  return b ^ rotl32(b, 2) ^ rotl32(b, 10) ^ rotl32(b, 18) ^ rotl32(b, 24);
endfunction

function Bit#(32) sm4Tprime(Bit#(32) x);
  Bit#(32) b = sm4Tau(x);
  return b ^ rotl32(b, 13) ^ rotl32(b, 23);
endfunction

function Bit#(32) sm4Ck(UInt#(5) i);
  case (i)
    0:  return 32'h00070e15; 1:  return 32'h1c232a31; 2:  return 32'h383f464d; 3:  return 32'h545b6269;
    4:  return 32'h70777e85; 5:  return 32'h8c939aa1; 6:  return 32'ha8afb6bd; 7:  return 32'hc4cbd2d9;
    8:  return 32'he0e7eef5; 9:  return 32'hfc030a11; 10: return 32'h181f262d; 11: return 32'h343b4249;
    12: return 32'h50575e65; 13: return 32'h6c737a81; 14: return 32'h888f969d; 15: return 32'ha4abb2b9;
    16: return 32'hc0c7ced5; 17: return 32'hdce3eaf1; 18: return 32'hf8ff060d; 19: return 32'h141b2229;
    20: return 32'h30373e45; 21: return 32'h4c535a61; 22: return 32'h686f767d; 23: return 32'h848b9299;
    24: return 32'ha0a7aeb5; 25: return 32'hbcC3cad1; 26: return 32'hd8dfe6ed; 27: return 32'hf4fb0209;
    28: return 32'h10171e25; 29: return 32'h2c333a41; 30: return 32'h484f565d; default: return 32'h646b7279;
  endcase
endfunction

endpackage
