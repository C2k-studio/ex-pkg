// This Source Code Form is subject to the terms fv the Mozilla Public License, v. 2.0. If a copy fv the MPL was not
// distributed with this file, You can obtain one at https://mozilla.org/MPL/2.0/.
// jx86: the arm64 (AArch64) part: the integer core fv the 64 bit ARM (step A1). It uses the memory, the flags (wd = N, fz = Z, fc = C, fv = V),
// the system calls and the loader fv jx86.jex; the registers are x0..x30 and sp (index 31).
i64 xr[32];
i64 a_fpcr; i64 a_fpsr; i64 a_tpidr;
i64 fneg; i64 fz; i64 fc; i64 fv;                                           // the flags N Z C V of the arm64 part

i64 a_rz(i64 n) { if n == 31 { return 0; } return xr[n]; }
void a_wz(i64 n, i64 v) { if n != 31 { xr[n] = v; } }
i64 a_msk(i64 wd) { if wd == 1 { return -1; } return 0xffffffff; }
i64 a_get(i64 n, i64 wd) { return a_rz(n) & a_msk(wd); }               // the register or zero, in the size
i64 a_getsp(i64 n, i64 wd) { return xr[n] & a_msk(wd); }               // the register or sp
void a_set(i64 n, i64 wd, i64 v) { if n != 31 { xr[n] = v & a_msk(wd); } }
void a_setsp(i64 n, i64 wd, i64 v) { xr[n] = v & a_msk(wd); }
i64 a_sx(i64 v, i64 bits) { if bits >= 64 { return v; } i64 s = 1 << (bits - 1); v = v & ((1 << bits) - 1); if (v & s) != 0 { return v - (1 << bits); } return v; }

bool a_cond(i64 c) {
    bool res = false;
    i64 b = c >> 1;
    if b == 0 { res = fz == 1; }
    else if b == 1 { res = fc == 1; }
    else if b == 2 { res = fneg == 1; }
    else if b == 3 { res = fv == 1; }
    else if b == 4 { res = fc == 1 && fz == 0; }
    else if b == 5 { res = fneg == fv; }
    else if b == 6 { res = fneg == fv && fz == 0; }
    else { res = true; }
    if (c & 1) == 1 && c != 15 { res = !res; }
    return res;
}

// a + b + carry in the size; the flags N Z C V are set when asked
i64 a_addc(i64 a, i64 b, i64 cin, i64 sz, bool setf) {
    i64 m = a_msk(sz);
    a = a & m; b = b & m;
    i64 res = (a + b + cin) & m;
    if setf {
        i64 signbit = 1 << 31;
        if sz == 1 { signbit = 1 << 63; }
        i64 c = 0;
        if sz == 1 { if cin == 1 { if !ult(a, res) { c = 1; } } else { if ult(res, a) { c = 1; } } }
        else { c = (a + b + cin) >> 32; }
        fc = c & 1;
        fv = 0; if ((a xor res) & (b xor res) & signbit) != 0 { fv = 1; }
        fz = 0; if res == 0 { fz = 1; }
        fneg = 0; if (res & signbit) != 0 { fneg = 1; }
    }
    return res;
}

// a shifted value in the size: kind 0 LSL, 1 LSR, 2 ASR, 3 ROR
i64 a_shift(i64 v, i64 kind, i64 amt, i64 sz) {
    i64 bits = 32;
    if sz == 1 { bits = 64; }
    i64 m = a_msk(sz);
    v = v & m;
    amt = amt % bits;
    if amt == 0 { return v; }
    if kind == 0 { return (v << amt) & m; }
    if kind == 1 { return shr(v, amt); }
    if kind == 2 { return (a_sx(v, bits) >> amt) & m; }
    return (shr(v, amt) | (v << (bits - amt))) & m;
}

// the register extended and shifted (add/sub with an extended register, and the offset fv a load)
i64 a_extend(i64 v, i64 option, i64 shift) {
    i64 rv = v;
    if option == 0 { rv = v & 0xff; } else if option == 1 { rv = v & 0xffff; } else if option == 2 { rv = v & 0xffffffff; }
    else if option == 4 { rv = a_sx(v, 8); } else if option == 5 { rv = a_sx(v, 16); } else if option == 6 { rv = a_sx(v, 32); }
    return rv << shift;
}

i64 a_ones(i64 n) { if n >= 64 { return -1; } return (1 << n) - 1; }
i64 a_ror(i64 x, i64 rot, i64 size) {
    rot = rot % size;
    if rot == 0 { return x; }
    return (shr(x, rot) | (x << (size - rot))) & a_ones(size);
}
// the masks of a bitfield or logical immediate: g_wmask, g_tmask; false when the encoding is not valid
i64 g_wmask; i64 g_tmask;
bool a_masks(i64 n, i64 imms, i64 immr, i64 datasize) {
    i64 v = (n << 6) | ((~imms) & 63);
    if v == 0 { return false; }
    i64 len = 0;
    for k in 0..7 { if ((v >> k) & 1) == 1 { len = k; } }
    i64 esize = 1 << len;
    if esize > datasize { return false; }
    i64 levels = esize - 1;
    i64 s = imms & levels;
    i64 rr = immr & levels;
    i64 d = (s - rr) & levels;
    i64 welem = a_ones(s + 1);
    i64 telem = a_ones(d + 1);
    i64 w = a_ror(welem, rr, esize);
    i64 wm = 0; i64 tm = 0;
    i64 at = 0;
    while at < datasize { wm = wm | (w << at); tm = tm | (telem << at); at += esize; }
    g_wmask = wm & a_ones(datasize);
    g_tmask = tm & a_ones(datasize);
    return true;
}

i64 a_clz(i64 v, i64 bits) {
    i64 n = 0;
    for k in 0..bits { if ((v >> (bits - 1 - k)) & 1) == 0 { n += 1; } else { return n; } }
    return n;
}
i64 a_rbit(i64 v, i64 bits) {
    i64 acc = 0;
    for k in 0..bits { acc = (acc << 1) | ((v >> k) & 1); }
    return acc;
}
i64 a_rev(i64 v, i64 bytes) {                                           // the bytes fv the lowest `bytes` fv v turned round
    i64 acc = 0;
    for k in 0..bytes { acc = (acc << 8) | ((v >> (8 * k)) & 255); }
    return acc;
}

// the system call numbers fv arm64 and what they are in the part that does the work (x86_64 numbers)
i64 a_sysnr(i64 n) {
    if n == 63 { return 0; } if n == 64 { return 1; } if n == 66 { return 20; }
    if n == 93 { return 60; } if n == 94 { return 231; }
    if n == 214 { return 12; } if n == 222 { return 9; } if n == 215 { return 11; } if n == 226 { return 10; } if n == 233 { return 28; }
    if n == 113 { return 228; } if n == 172 { return 39; } if n == 178 { return 186; } if n == 160 { return 63; }
    if n == 29 { return 16; } if n == 278 { return 318; } if n == 98 { return 202; } if n == 96 { return 218; }
    if n == 134 || n == 135 { return 13; }
    if n == 56 { return 257; } if n == 57 { return 3; } if n == 62 { return 8; } if n == 67 { return 17; } if n == 25 { return 72; } if n == 17 { return 79; }
    if n == 78 { return 267; } if n == 80 { return 5; } if n == 79 { return 262; } if n == 169 { return 96; } if n == 101 { return 35; } if n == 115 { return 230; }
    return 100000 + n;
}
void a_svc() {
    i64 nr = a_sysnr(xr[8]);
    if nr == 13 { xr[0] = 0; return; }                                    // sigaction, sigprocmask: nothing
    r[0] = nr; r[7] = xr[0]; r[6] = xr[1]; r[2] = xr[2]; r[10] = xr[3]; r[8] = xr[4]; r[9] = xr[5];
    xr[0] = do_syscall();
}

// ---------- data processing with an immediate
void a_dp_imm(i64 insn, i64 here) {
    i64 wd = (insn >> 31) & 1;
    i64 rd = insn & 31;
    i64 rn = (insn >> 5) & 31;
    i64 sub = (insn >> 23) & 7;
    if sub < 2 {                                                          // ADR, ADRP
        i64 imm = a_sx((((insn >> 5) & 0x7ffff) << 2) | ((insn >> 29) & 3), 21);
        if wd == 1 { a_wz(rd, (here & ~4095) + (imm << 12)); } else { a_wz(rd, here + imm); }
        return;
    }
    if sub < 4 {                                                          // add, sub with a 12 bit immediate
        i64 imm = (insn >> 10) & 4095;
        if ((insn >> 22) & 1) == 1 { imm = imm << 12; }
        i64 op = (insn >> 30) & 1;
        bool s = ((insn >> 29) & 1) == 1;
        i64 a = a_getsp(rn, wd);
        i64 res = 0;
        if op == 0 { res = a_addc(a, imm, 0, wd, s); } else { res = a_addc(a, ~imm, 1, wd, s); }
        if s { a_set(rd, wd, res); } else { a_setsp(rd, wd, res); }
        return;
    }
    if sub == 4 {                                                         // logical immediate
        i64 n = (insn >> 22) & 1;
        if wd == 0 && n == 1 { fault("undefined instruction " + tohex(insn)); return; }
        i64 ds = 32; if wd == 1 { ds = 64; }
        if !a_masks(n, (insn >> 10) & 63, (insn >> 16) & 63, ds) { fault("undefined instruction " + tohex(insn)); return; }
        i64 imm = g_wmask;
        i64 a = a_get(rn, wd);
        i64 opc = (insn >> 29) & 3;
        i64 res = 0;
        if opc == 0 || opc == 3 { res = a & imm; } else if opc == 1 { res = a | imm; } else { res = a xor imm; }
        if opc == 3 { fz = 0; if res == 0 { fz = 1; } fneg = (res >> (ds - 1)) & 1; fc = 0; fv = 0; a_set(rd, wd, res); }
        else { a_setsp(rd, wd, res); }
        return;
    }
    if sub == 5 {                                                         // move wide
        i64 opc = (insn >> 29) & 3;
        i64 pos = ((insn >> 21) & 3) * 16;
        i64 imm = (insn >> 5) & 0xffff;
        if opc == 0 { a_set(rd, wd, ~(imm << pos)); }
        else if opc == 2 { a_set(rd, wd, imm << pos); }
        else if opc == 3 { i64 old = a_get(rd, wd); a_set(rd, wd, (old & ~(0xffff << pos)) | (imm << pos)); }
        else { fault("undefined instruction " + tohex(insn)); }
        return;
    }
    if sub == 6 {                                                         // bitfield: SBFM, BFM, UBFM
        i64 opc = (insn >> 29) & 3;
        i64 n = (insn >> 22) & 1;
        i64 immr = (insn >> 16) & 63;
        i64 imms = (insn >> 10) & 63;
        i64 ds = 32; if wd == 1 { ds = 64; }
        if !a_masks(n, imms, immr, ds) { fault("undefined instruction " + tohex(insn)); return; }
        i64 src = a_get(rn, wd);
        i64 rot = a_ror(src, immr, ds);
        i64 bot = rot & g_wmask;
        i64 res = 0;
        if opc == 1 {
            i64 dst = a_get(rd, wd);
            bot = (dst & ~g_wmask) | (rot & g_wmask);
            res = (dst & ~g_tmask) | (bot & g_tmask);
        } else if opc == 0 {
            i64 top = 0; if ((src >> imms) & 1) == 1 { top = a_msk(wd); }
            res = (top & ~g_tmask) | (bot & g_tmask);
        } else { res = bot & g_tmask; }
        a_set(rd, wd, res);
        return;
    }
    // extract
    i64 rm = (insn >> 16) & 31;
    i64 imms = (insn >> 10) & 63;
    i64 hi = a_get(rn, wd); i64 lo = a_get(rm, wd);
    if wd == 1 { if imms == 0 { a_wz(rd, lo); } else { a_wz(rd, shr(lo, imms) | (hi << (64 - imms))); } }
    else { a_wz(rd, ((hi << 32 | lo) >> imms) & 0xffffffff); }
}

// ---------- data processing with registers
i64 a_logic(i64 opc, i64 a, i64 b, i64 sz, bool inv) {
    if inv { b = (~b) & a_msk(sz); }
    i64 res = 0;
    if opc == 0 || opc == 3 { res = a & b; } else if opc == 1 { res = a | b; } else { res = a xor b; }
    if opc == 3 {
        i64 signbit = 31; if sz == 1 { signbit = 63; }
        fz = 0; if res == 0 { fz = 1; }
        fneg = (res >> signbit) & 1; fc = 0; fv = 0;
    }
    return res;
}

void a_dp_reg(i64 insn) {
    i64 wd = (insn >> 31) & 1;
    i64 rd = insn & 31;
    i64 rn = (insn >> 5) & 31;
    i64 rm = (insn >> 16) & 31;
    i64 top = insn & 0x1f000000;
    if top == 0x0a000000 {                                                // logical, shifted register
        i64 opc = (insn >> 29) & 3;
        i64 kind = (insn >> 22) & 3;
        i64 amt = (insn >> 10) & 63;
        bool inv = ((insn >> 21) & 1) == 1;
        if wd == 0 && amt > 31 { fault("undefined instruction " + tohex(insn)); return; }
        i64 b = a_shift(a_get(rm, wd), kind, amt, wd);
        a_set(rd, wd, a_logic(opc, a_get(rn, wd), b, wd, inv));
        return;
    }
    if top == 0x0b000000 {                                                // add, sub: shifted or extended register
        i64 op = (insn >> 30) & 1;
        bool s = ((insn >> 29) & 1) == 1;
        i64 b = 0;
        i64 a = 0;
        if ((insn >> 21) & 1) == 1 {
            a = a_getsp(rn, wd);
            b = a_extend(a_get(rm, wd), (insn >> 13) & 7, (insn >> 10) & 7) & a_msk(wd);
        } else {
            a = a_get(rn, wd);
            i64 amt = (insn >> 10) & 63;
            b = a_shift(a_get(rm, wd), (insn >> 22) & 3, amt, wd);
        }
        i64 res = 0;
        if op == 0 { res = a_addc(a, b, 0, wd, s); } else { res = a_addc(a, ~b, 1, wd, s); }
        if ((insn >> 21) & 1) == 1 && !s { a_setsp(rd, wd, res); } else { a_set(rd, wd, res); }
        return;
    }
    if (insn & 0x1fe00000) == 0x1a000000 {                                // add, sub with carry
        i64 op = (insn >> 30) & 1;
        bool s = ((insn >> 29) & 1) == 1;
        i64 a = a_get(rn, wd); i64 b = a_get(rm, wd);
        if op == 1 { b = (~b) & a_msk(wd); }
        a_set(rd, wd, a_addc(a, b, fc, wd, s));
        return;
    }
    if (insn & 0x1fe00400) == 0x1a400000 {                                // conditional compare (register, immediate)
        i64 cond = (insn >> 12) & 15;
        i64 nzcv = insn & 15;
        if a_cond(cond) {
            i64 a = a_get(rn, wd);
            i64 b = rm;
            if ((insn >> 11) & 1) == 0 { b = a_get(rm, wd); }
            if ((insn >> 30) & 1) == 1 { a_addc(a, ~b, 1, wd, true); } else { a_addc(a, b, 0, wd, true); }
        } else {
            fneg = (nzcv >> 3) & 1; fz = (nzcv >> 2) & 1; fc = (nzcv >> 1) & 1; fv = nzcv & 1;
        }
        return;
    }
    if (insn & 0x1fe00000) == 0x1a800000 {                                // conditional select
        i64 cond = (insn >> 12) & 15;
        i64 op = (insn >> 30) & 1;
        i64 o2 = (insn >> 10) & 1;
        i64 res = 0;
        if a_cond(cond) { res = a_get(rn, wd); }
        else {
            res = a_get(rm, wd);
            if op == 0 && o2 == 1 { res = res + 1; }                      // CSINC
            else if op == 1 && o2 == 0 { res = ~res; }                    // CSINV
            else if op == 1 && o2 == 1 { res = 0 - res; }                 // CSNEG
        }
        a_set(rd, wd, res);
        return;
    }
    if top == 0x1b000000 {                                                // multiply: MADD, MSUB, SMADDL ...
        i64 ra = (insn >> 10) & 31;
        i64 op31 = (insn >> 21) & 7;
        i64 o0 = (insn >> 15) & 1;
        i64 res = 0;
        if op31 == 0 {
            i64 p = a_get(rn, wd) * a_get(rm, wd);
            if o0 == 0 { res = a_get(ra, wd) + p; } else { res = a_get(ra, wd) - p; }
            a_set(rd, wd, res);
        } else if op31 == 1 {                                             // SMADDL, SMSUBL, SMNEGL
            i64 p = a_sx(a_get(rn, 0), 32) * a_sx(a_get(rm, 0), 32);
            if o0 == 0 { res = a_rz(ra) + p; } else { res = a_rz(ra) - p; }
            a_wz(rd, res);
        } else if op31 == 5 {                                             // UMADDL, UMSUBL, UMNEGL
            i64 p = a_get(rn, 0) * a_get(rm, 0);
            if o0 == 0 { res = a_rz(ra) + p; } else { res = a_rz(ra) - p; }
            a_wz(rd, res);
        } else if op31 == 2 { a_wz(rd, mulhi_s(a_rz(rn), a_rz(rm))); }    // SMULH
        else if op31 == 6 { a_wz(rd, mulhi_u(a_rz(rn), a_rz(rm))); }      // UMULH
        else { fault("undefined instruction " + tohex(insn)); }
        return;
    }
    if (insn & 0x5fe00000) == 0x1ac00000 {                                // two sources: divide, shifts
        i64 opc = (insn >> 10) & 63;
        i64 a = a_get(rn, wd); i64 b = a_get(rm, wd);
        i64 bits = 32; if wd == 1 { bits = 64; }
        if opc == 2 {                                                     // UDIV
            if b == 0 { a_set(rd, wd, 0); } else if wd == 1 { udiv128(0, a, b); a_wz(rd, q128); } else { a_set(rd, wd, a / b); }
        } else if opc == 3 {                                              // SDIV
            if b == 0 { a_set(rd, wd, 0); }
            else {
                i64 sa = a_sx(a, bits); i64 sb = a_sx(b, bits);
                if sb == -1 { a_set(rd, wd, 0 - sa); } else { a_set(rd, wd, sa / sb); }
            }
        } else if opc >= 8 && opc <= 11 { a_set(rd, wd, a_shift(a, opc - 8, b & (bits - 1), wd)); }
        else { fault("undefined instruction " + tohex(insn)); }
        return;
    }
    if (insn & 0x5fe00000) == 0x5ac00000 {                                // one source: RBIT, REV, CLZ, CLS
        i64 opc = (insn >> 10) & 63;
        i64 a = a_get(rn, wd);
        i64 bits = 32; if wd == 1 { bits = 64; }
        if opc == 0 { a_set(rd, wd, a_rbit(a, bits)); }
        else if opc == 1 { i64 h = a_rev(a & 0xffff, 2); i64 h2 = a_rev(shr(a, 16) & 0xffff, 2); i64 h3 = 0; i64 h4 = 0; if wd == 1 { h3 = a_rev(shr(a, 32) & 0xffff, 2); h4 = a_rev(shr(a, 48) & 0xffff, 2); } a_set(rd, wd, h | (h2 << 16) | (h3 << 32) | (h4 << 48)); }   // REV16
        else if opc == 2 && wd == 0 { a_set(rd, 0, a_rev(a, 4)); }
        else if opc == 2 && wd == 1 { a_wz(rd, (a_rev(shr(a, 32), 4) << 32) | a_rev(a & 0xffffffff, 4)); }              // REV32 (64 bit form)
        else if opc == 3 { a_wz(rd, a_rev(a, 8)); }
        else if opc == 4 { a_set(rd, wd, a_clz(a, bits)); }
        else if opc == 5 { i64 sgn = (a >> (bits - 1)) & 1; i64 v = a; if sgn == 1 { v = (~a) & a_msk(wd); } a_set(rd, wd, a_clz(v, bits) - 1); }
        else { fault("undefined instruction " + tohex(insn)); }
        return;
    }
    fault("unknown instruction " + tohex(insn));
}

// ---------- loads and stores
// one load or store fv a general register: size in bytes (1, 2, 4, 8), sign: 0 none, 1 into a 64 bit register, 2 into a 32 bit register
void a_load(i64 rt, i64 addr, i64 bytes, i64 sign) {
    i64 v = rd(addr, bytes);
    if sign == 1 { v = a_sx(v, bytes * 8); a_wz(rt, v); }
    else if sign == 2 { v = a_sx(v, bytes * 8) & 0xffffffff; a_wz(rt, v); }
    else { a_wz(rt, v); }
}
void a_store(i64 rt, i64 addr, i64 bytes) { wr(addr, bytes, a_rz(rt)); }

void a_ldst_reg(i64 insn) {
    i64 size = (insn >> 30) & 3;
    i64 opc = (insn >> 22) & 3;
    i64 rt = insn & 31;
    i64 rn = (insn >> 5) & 31;
    i64 base = xr[rn];
    i64 addr = 0;
    i64 wb = 0;                                                           // 1: the base register gets the new address
    i64 newbase = 0;
    if ((insn >> 24) & 1) == 1 { addr = base + (((insn >> 10) & 4095) << size); }          // unsigned scaled offset
    else if ((insn >> 21) & 1) == 1 {                                     // register offset
        i64 rm = (insn >> 16) & 31;
        i64 option = (insn >> 13) & 7;
        i64 sh = 0; if ((insn >> 12) & 1) == 1 { sh = size; }
        addr = base + a_extend(a_rz(rm), option, sh);
    } else {
        i64 imm = a_sx((insn >> 12) & 511, 9);
        i64 kind = (insn >> 10) & 3;
        if kind == 0 { addr = base + imm; }                               // unscaled (LDUR, STUR)
        else if kind == 1 { addr = base; wb = 1; newbase = base + imm; }  // post index
        else { addr = base + imm; wb = 1; newbase = addr; }               // pre index
    }
    bool prefetch = size == 3 && opc == 2;
    if prefetch { return; }
    if opc == 0 { a_store(rt, addr, 1 << size); }
    else if opc == 1 { a_load(rt, addr, 1 << size, 0); }
    else if size == 2 && opc == 2 { a_load(rt, addr, 4, 1); }             // LDRSW
    else if opc == 2 { a_load(rt, addr, 1 << size, 1); }                  // LDRSB, LDRSH into x
    else { a_load(rt, addr, 1 << size, 2); }                              // LDRSB, LDRSH into w
    if wb == 1 { xr[rn] = newbase; }
}

void a_ldst_pair(i64 insn) {
    i64 opc = (insn >> 30) & 3;
    i64 kind = (insn >> 23) & 3;
    i64 l = (insn >> 22) & 1;
    i64 imm = a_sx((insn >> 15) & 127, 7);
    i64 rt2 = (insn >> 10) & 31;
    i64 rn = (insn >> 5) & 31;
    i64 rt = insn & 31;
    i64 bytes = 4; if opc == 2 { bytes = 8; }
    i64 off = imm * bytes;
    i64 base = xr[rn];
    i64 addr = base;
    if kind == 1 { xr[rn] = base + off; }                                 // post index: the access is at the old address
    else if kind == 2 { addr = base + off; }                              // signed offset
    else { addr = base + off; xr[rn] = addr; }                            // pre index
    if l == 0 { a_store(rt, addr, bytes); a_store(rt2, addr + bytes, bytes); }
    else if opc == 1 { a_load(rt, addr, 4, 1); a_load(rt2, addr + 4, 4, 1); }                    // LDPSW
    else { a_load(rt, addr, bytes, 0); a_load(rt2, addr + bytes, bytes, 0); }
}

void a_ldst_excl(i64 insn) {
    i64 size = (insn >> 30) & 3;
    i64 bytes = 1 << size;
    i64 o2 = (insn >> 23) & 1;
    i64 l = (insn >> 22) & 1;
    i64 o1 = (insn >> 21) & 1;
    i64 rs = (insn >> 16) & 31;
    i64 rt2 = (insn >> 10) & 31;
    i64 rn = (insn >> 5) & 31;
    i64 rt = insn & 31;
    i64 addr = xr[rn];
    if o1 == 1 && o2 == 0 {                                               // pairs: LDXP, STXP, LDAXP, STLXP
        if l == 1 { a_wz(rt, rd(addr, bytes)); a_wz(rt2, rd(addr + bytes, bytes)); }
        else { a_store(rt, addr, bytes); a_store(rt2, addr + bytes, bytes); a_wz(rs, 0); }
        return;
    }
    if o1 == 1 && o2 == 1 {                                               // CAS: compare Rs with the memory, store Rt when equal, Rs gets the old value
        i64 old = rd(addr, bytes);
        i64 want = a_rz(rs) & mask_of(bytes);
        if old == want { wr(addr, bytes, a_rz(rt)); }
        a_wz(rs, old);
        return;
    }
    if l == 1 { a_wz(rt, rd(addr, bytes)); }                              // LDXR, LDAXR, LDAR, LDLAR
    else {
        a_store(rt, addr, bytes);
        if o2 == 0 { a_wz(rs, 0); }                                       // STXR, STLXR: always done (one thread)
    }
}

void a_ldst_lit(i64 insn, i64 here) {
    i64 opc = (insn >> 30) & 3;
    i64 rt = insn & 31;
    i64 addr = here + (a_sx((insn >> 5) & 0x7ffff, 19) << 2);
    if opc == 0 { a_wz(rt, rd(addr, 4)); }
    else if opc == 1 { a_wz(rt, rd(addr, 8)); }
    else if opc == 2 { a_wz(rt, a_sx(rd(addr, 4), 32)); }
}

// the atomic memory operations fv ARMv8.1 (LDADD, LDCLR, LDEOR, LDSET, LDSMAX ... SWP)
void a_atomic(i64 insn) {
    i64 size = (insn >> 30) & 3;
    i64 bytes = 1 << size;
    i64 rs = (insn >> 16) & 31;
    i64 o3 = (insn >> 15) & 1;
    i64 opc = (insn >> 12) & 7;
    i64 rn = (insn >> 5) & 31;
    i64 rt = insn & 31;
    i64 addr = xr[rn];
    i64 old = rd(addr, bytes);
    i64 val = a_rz(rs) & mask_of(bytes);
    i64 nv = 0;
    if o3 == 1 { nv = val; }                                              // SWP
    else if opc == 0 { nv = old + val; }
    else if opc == 1 { nv = old & ~val; }
    else if opc == 2 { nv = old xor val; }
    else if opc == 3 { nv = old | val; }
    else if opc == 4 { if a_sx(old, bytes * 8) > a_sx(val, bytes * 8) { nv = old; } else { nv = val; } }
    else if opc == 5 { if a_sx(old, bytes * 8) < a_sx(val, bytes * 8) { nv = old; } else { nv = val; } }
    else if opc == 6 { if ult(val, old) { nv = old; } else { nv = val; } }
    else { if ult(old, val) { nv = old; } else { nv = val; } }
    wr(addr, bytes, nv);
    a_wz(rt, old);
}

// ---------- branches, system
i64 a_sysreg(i64 enc, i64 write, i64 v) {
    if enc == 0x5E82 { if write == 1 { a_tpidr = v; } return a_tpidr; }                  // tpidr_el0: the thread pointer (TLS)
    if enc == 0x5F02 { return Time::now_ms() * 1000; }                                   // cntvct_el0: a counter
    if enc == 0x5F00 { return 1000000; }                                                 // cntfrq_el0
    if enc == 0x5A10 { if write == 1 { fneg = (v >> 31) & 1; fz = (v >> 30) & 1; fc = (v >> 29) & 1; fv = (v >> 28) & 1; } return (fneg << 31) | (fz << 30) | (fc << 29) | (fv << 28); }
    if enc == 0x5A20 { if write == 1 { a_fpcr = v; } return a_fpcr; }
    if enc == 0x5A21 { if write == 1 { a_fpsr = v; } return a_fpsr; }
    if enc == 0x5807 { return 4; }                                                       // dczid_el0: DC ZVA is not allowed
    return 0;
}

void a_branch_sys(i64 insn, i64 here) {
    if (insn & 0x7c000000) == 0x14000000 {                                // B, BL
        i64 imm = a_sx(insn & 0x3ffffff, 26) << 2;
        if (insn >> 31) == 1 { xr[30] = here + 4; }
        rip = here + imm;
        return;
    }
    if (insn & 0x7e000000) == 0x34000000 {                                // CBZ, CBNZ
        i64 sfb = (insn >> 31) & 1;
        i64 v = a_get(insn & 31, sfb);
        bool take = v == 0;
        if ((insn >> 24) & 1) == 1 { take = v != 0; }
        if take { rip = here + (a_sx((insn >> 5) & 0x7ffff, 19) << 2); }
        return;
    }
    if (insn & 0x7e000000) == 0x36000000 {                                // TBZ, TBNZ
        i64 bit = (((insn >> 31) & 1) << 5) | ((insn >> 19) & 31);
        i64 v = (a_rz(insn & 31) >> bit) & 1;
        bool take = v == 0;
        if ((insn >> 24) & 1) == 1 { take = v != 0; }
        if take { rip = here + (a_sx((insn >> 5) & 0x3fff, 14) << 2); }
        return;
    }
    if (insn & 0xff000010) == 0x54000000 {                                // B.cond
        if a_cond(insn & 15) { rip = here + (a_sx((insn >> 5) & 0x7ffff, 19) << 2); }
        return;
    }
    if (insn & 0xfe000000) == 0xd6000000 {                                // BR, BLR, RET
        i64 opc = (insn >> 21) & 15;
        i64 target = xr[(insn >> 5) & 31];
        if ((insn >> 5) & 31) == 31 { target = 0; }
        if opc == 1 { xr[30] = here + 4; }
        rip = target;
        return;
    }
    if (insn & 0xffe0001f) == 0xd4000001 { a_svc(); return; }             // SVC
    if (insn & 0xffe0001f) == 0xd4200000 { fault("breakpoint (brk)"); return; }
    if (insn & 0xfffff01f) == 0xd503201f { return; }                      // hints: NOP, YIELD ...
    if (insn & 0xfffff0ff) == 0xd503309f || (insn & 0xfffff0ff) == 0xd50330bf || (insn & 0xfffff0ff) == 0xd503305f { return; }   // barriers: dsb, dmb, isb (clrex)
    if (insn & 0xfff00000) == 0xd5300000 { a_wz(insn & 31, a_sysreg((insn >> 5) & 0x7fff, 0, 0)); return; }          // MRS
    if (insn & 0xfff00000) == 0xd5100000 { a_sysreg((insn >> 5) & 0x7fff, 1, a_rz(insn & 31)); return; }             // MSR (register)
    if (insn & 0xfff8f01f) == 0xd500401f { return; }                      // MSR (immediate): not needed
    if (insn & 0xfffff000) == 0xd5087000 || (insn & 0xfffff000) == 0xd50b7000 { return; }       // sys: cache maintenance (dc, ic) is nothing here
    fault("unknown instruction " + tohex(insn));
}

void step_a64() {
    i64 here = rip;
    i64 insn = rd(here, 4) & 0xffffffff;
    if running == 0 { return; }
    rip = here + 4;
    if trace == 1 { jerr << "  " << tohex(here) << "  " << tohex(insn) << "\n"; }
    i64 g = (insn >> 25) & 15;
    if want_count == 1 { ops[(insn >> 24) & 255] += 1; }
    if g == 8 || g == 9 { a_dp_imm(insn, here); return; }
    if g == 10 || g == 11 { a_branch_sys(insn, here); return; }
    if g == 5 || g == 13 { a_dp_reg(insn); return; }
    if g == 4 || g == 6 || g == 12 || g == 14 {
        if ((insn >> 26) & 1) == 1 { a_simd_ldst(insn, here); return; }                    // loads and stores fv the SIMD and floating point registers
        if (insn & 0x3b000000) == 0x18000000 { a_ldst_lit(insn, here); return; }
        if (insn & 0x3a000000) == 0x28000000 { a_ldst_pair(insn); return; }
        if (insn & 0x3f000000) == 0x08000000 { a_ldst_excl(insn); return; }
        if (insn & 0x3a000000) == 0x38000000 {
            if ((insn >> 24) & 1) == 0 && ((insn >> 21) & 1) == 1 && ((insn >> 10) & 3) == 0 { a_atomic(insn); return; }
            a_ldst_reg(insn);
            return;
        }
        fault("unknown instruction " + tohex(insn));
        return;
    }
    a_simd(insn, here);                                                   // the SIMD and floating point instructions
}

// ---------- SIMD and floating point: the next step (A2); until then they stop the program
void a_simd(i64 insn, i64 here) { fault("unknown instruction " + tohex(insn) + " (SIMD and floating point are the next step)"); }
void a_simd_ldst(i64 insn, i64 here) { fault("unknown instruction " + tohex(insn) + " (SIMD and floating point are the next step)"); }
