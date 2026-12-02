// disasm_a64: turns one 32 bit ARM64 (AArch64) instruction into readable text, the integer core only (step A1 of jx86: the usual
// instructions of a compiler). This mirrors the decode of jx86_a64.j exactly (same bit fields, same dispatch), so a program that jx86
// can run, drago can also show the asm of; SIMD and floating point instructions are not decoded yet (jx86 cannot run them either) and
// print as a plain word. An instruction this file does not know is never guessed at: it prints ".word 0xXXXXXXXX".
#import <stdlib>
using stdlib;

// a logical right shift (>> in jex is arithmetic on a signed i64; this one brings no sign bit back), the same helper jx86 uses
i64 shr(i64 x, i64 n) {
    if n <= 0 { return x; }
    if n >= 64 { return 0; }
    return (x >> n) & ((1 << (64 - n)) - 1);
}

String da_hex(i64 v, i64 width) {
    String digits = "0123456789abcdef";
    String s = "";
    i64 x = v;
    for i in 0..width { s = digits[x & 15] + s; x = shr(x, 4); }
    return s;
}

String da_hex8(i64 v) { return "0x" + da_hex(v, 8); }

String da_signed(i64 v) {
    if v < 0 { return "-0x" + da_hex(0 - v, 1); }
    return "0x" + da_hex(v, 1);
}

i64 da_sx(i64 v, i64 bits) {
    if bits >= 64 { return v; }
    i64 s = 1 << (bits - 1);
    v = v & ((1 << bits) - 1);
    if (v & s) != 0 { return v - (1 << bits); }
    return v;
}

// a general register, in the size (0: 32 bit w, 1: 64 bit x); 31 is the zero register unless `sp_form` says this field means the
// stack pointer here (as jx86's a_getsp/a_setsp decide, instruction by instruction)
String da_reg(i64 n, i64 wd, bool sp_form) {
    if n == 31 { if sp_form { return "sp"; } if wd == 1 { return "xzr"; } return "wzr"; }
    if wd == 1 { return "x" + stg(n); }
    return "w" + stg(n);
}

String da_cond_name(i64 c) {
    String[] names = "eq,ne,cs,cc,mi,pl,vs,vc,hi,ls,ge,lt,gt,le,al,nv".split(",");
    if c < 0 || c >= names.len { return "?"; }
    return names[c] + "";
}

String da_shift_name(i64 kind) {
    if kind == 0 { return "lsl"; }
    if kind == 1 { return "lsr"; }
    if kind == 2 { return "asr"; }
    return "ror";
}

String da_extend_name(i64 option) {
    String[] names = "uxtb,uxth,uxtw,uxtx,sxtb,sxth,sxtw,sxtx".split(",");
    if option < 0 || option >= names.len { return "?"; }
    return names[option] + "";
}

// ---------------------------------------------------------------- data processing, immediate (groups 8, 9)
String da_dp_imm(i64 insn, i64 addr) {
    i64 wd = shr(insn, 31) & 1;
    i64 rd = insn & 31;
    i64 rn = shr(insn, 5) & 31;
    i64 sub = shr(insn, 23) & 7;
    if sub < 2 {
        i64 imm = da_sx(((shr(insn, 5) & 0x7ffff) << 2) | (shr(insn, 29) & 3), 21);
        if wd == 1 { return "adrp " + da_reg(rd, 1, false) + ", " + da_hex8((addr & ~4095) + (imm << 12)); }
        return "adr " + da_reg(rd, 1, false) + ", " + da_hex8(addr + imm);
    }
    if sub < 4 {
        i64 imm = shr(insn, 10) & 4095;
        if (shr(insn, 22) & 1) == 1 { imm = imm << 12; }
        i64 op = shr(insn, 30) & 1;
        bool s = (shr(insn, 29) & 1) == 1;
        String mn = "add";
        if op == 1 { mn = "sub"; }
        if s { mn = mn + "s"; }
        if op == 1 && s && rd == 31 { mn = "cmp"; return mn + " " + da_reg(rn, wd, true) + ", " + da_hex8(imm); }
        return mn + " " + da_reg(rd, wd, !s) + ", " + da_reg(rn, wd, true) + ", " + da_hex8(imm);
    }
    if sub == 4 {
        i64 opc = shr(insn, 29) & 3;
        String mn = "and";
        if opc == 1 { mn = "orr"; } else if opc == 2 { mn = "eor"; } else if opc == 3 { mn = "ands"; }
        bool sp = opc != 3;
        return mn + " " + da_reg(rd, wd, sp) + ", " + da_reg(rn, wd, true) + ", #<mask>";
    }
    if sub == 5 {
        i64 opc = shr(insn, 29) & 3;
        i64 pos = (shr(insn, 21) & 3) * 16;
        i64 imm = shr(insn, 5) & 0xffff;
        String mn = "movz";
        if opc == 0 { mn = "movn"; } else if opc == 3 { mn = "movk"; }
        if pos == 0 { return mn + " " + da_reg(rd, wd, false) + ", " + da_hex8(imm); }
        return mn + " " + da_reg(rd, wd, false) + ", " + da_hex8(imm) + ", lsl #" + stg(pos);
    }
    if sub == 6 {
        i64 opc = shr(insn, 29) & 3;
        i64 immr = shr(insn, 16) & 63;
        i64 imms = shr(insn, 10) & 63;
        String mn = "sbfm";
        if opc == 1 { mn = "bfm"; } else if opc == 2 { mn = "ubfm"; }
        return mn + " " + da_reg(rd, wd, false) + ", " + da_reg(rn, wd, false) + ", #" + stg(immr) + ", #" + stg(imms);
    }
    i64 rm = shr(insn, 16) & 31;
    i64 imms = shr(insn, 10) & 63;
    return "extr " + da_reg(rd, wd, false) + ", " + da_reg(rn, wd, false) + ", " + da_reg(rm, wd, false) + ", #" + stg(imms);
}

// ---------------------------------------------------------------- data processing, register (groups 5, 13)
String da_dp_reg(i64 insn) {
    i64 wd = shr(insn, 31) & 1;
    i64 rd = insn & 31;
    i64 rn = shr(insn, 5) & 31;
    i64 rm = shr(insn, 16) & 31;
    i64 top = insn & 0x1f000000;
    if top == 0x0a000000 {
        i64 opc = shr(insn, 29) & 3;
        i64 kind = shr(insn, 22) & 3;
        i64 amt = shr(insn, 10) & 63;
        bool inv = (shr(insn, 21) & 1) == 1;
        String mn = "and";
        if opc == 1 { mn = "orr"; if inv { mn = "orn"; } } else if opc == 2 { mn = "eor"; if inv { mn = "eon"; } } else if opc == 3 { mn = "ands"; if inv { mn = "bics"; } }
        if opc == 0 && inv { mn = "bic"; }
        if opc == 1 && !inv && rn == 31 && amt == 0 { return "mov " + da_reg(rd, wd, false) + ", " + da_reg(rm, wd, false); }
        String tail = da_reg(rd, wd, false) + ", " + da_reg(rn, wd, false) + ", " + da_reg(rm, wd, false);
        if amt != 0 { tail = tail + ", " + da_shift_name(kind) + " #" + stg(amt); }
        return mn + " " + tail;
    }
    if top == 0x0b000000 {
        i64 op = shr(insn, 30) & 1;
        bool s = (shr(insn, 29) & 1) == 1;
        String mn = "add"; if op == 1 { mn = "sub"; }
        if s { mn = mn + "s"; }
        String rhs;
        if (shr(insn, 21) & 1) == 1 { rhs = da_reg(rm, wd, false) + ", " + da_extend_name(shr(insn, 13) & 7); i64 sh = shr(insn, 10) & 7; if sh != 0 { rhs = rhs + " #" + stg(sh); } }
        else {
            i64 amt = shr(insn, 10) & 63;
            rhs = da_reg(rm, wd, false);
            if amt != 0 { rhs = rhs + ", " + da_shift_name(shr(insn, 22) & 3) + " #" + stg(amt); }
        }
        if op == 1 && s && rd == 31 { return "cmp " + da_reg(rn, wd, true) + ", " + rhs; }
        return mn + " " + da_reg(rd, wd, !s) + ", " + da_reg(rn, wd, true) + ", " + rhs;
    }
    if (insn & 0x1fe00000) == 0x1a000000 {
        i64 op = shr(insn, 30) & 1;
        bool s = (shr(insn, 29) & 1) == 1;
        String mn = "adc"; if op == 1 { mn = "sbc"; }
        if s { mn = mn + "s"; }
        return mn + " " + da_reg(rd, wd, false) + ", " + da_reg(rn, wd, false) + ", " + da_reg(rm, wd, false);
    }
    if (insn & 0x1fe00400) == 0x1a400000 {
        i64 cond = shr(insn, 12) & 15;
        i64 nzcv = insn & 15;
        String mn = "ccmp"; if (shr(insn, 30) & 1) == 0 { mn = "ccmn"; }
        String rhs = da_reg(rm, wd, false);
        if (shr(insn, 11) & 1) == 1 { rhs = "#" + stg(rm); }
        return mn + " " + da_reg(rn, wd, false) + ", " + rhs + ", #" + stg(nzcv) + ", " + da_cond_name(cond);
    }
    if (insn & 0x1fe00000) == 0x1a800000 {
        i64 cond = shr(insn, 12) & 15;
        i64 op = shr(insn, 30) & 1;
        i64 o2 = shr(insn, 10) & 1;
        String mn = "csel";
        if op == 0 && o2 == 1 { mn = "csinc"; } else if op == 1 && o2 == 0 { mn = "csinv"; } else if op == 1 && o2 == 1 { mn = "csneg"; }
        return mn + " " + da_reg(rd, wd, false) + ", " + da_reg(rn, wd, false) + ", " + da_reg(rm, wd, false) + ", " + da_cond_name(cond);
    }
    if top == 0x1b000000 {
        i64 ra = shr(insn, 10) & 31;
        i64 op31 = shr(insn, 21) & 7;
        i64 o0 = shr(insn, 15) & 1;
        if op31 == 0 {
            String mn = "madd"; if o0 == 1 { mn = "msub"; }
            if ra == 31 { String m2 = "mul"; if o0 == 1 { m2 = "mneg"; } return m2 + " " + da_reg(rd, wd, false) + ", " + da_reg(rd, wd, false) + ", " + da_reg(rm, wd, false); }
            return mn + " " + da_reg(rd, wd, false) + ", " + da_reg(rn, wd, false) + ", " + da_reg(rm, wd, false) + ", " + da_reg(ra, wd, false);
        }
        if op31 == 1 { String mn = "smaddl"; if o0 == 1 { mn = "smsubl"; } return mn + " " + da_reg(rd, 1, false) + ", " + da_reg(rn, 0, false) + ", " + da_reg(rm, 0, false) + ", " + da_reg(ra, 1, false); }
        if op31 == 5 { String mn = "umaddl"; if o0 == 1 { mn = "umsubl"; } return mn + " " + da_reg(rd, 1, false) + ", " + da_reg(rn, 0, false) + ", " + da_reg(rm, 0, false) + ", " + da_reg(ra, 1, false); }
        if op31 == 2 { return "smulh " + da_reg(rd, 1, false) + ", " + da_reg(rn, 1, false) + ", " + da_reg(rm, 1, false); }
        if op31 == 6 { return "umulh " + da_reg(rd, 1, false) + ", " + da_reg(rn, 1, false) + ", " + da_reg(rm, 1, false); }
        return ".word " + da_hex8(insn) + "  ; undefined multiply";
    }
    if (insn & 0x5fe00000) == 0x1ac00000 {
        i64 opc = shr(insn, 10) & 63;
        if opc == 2 { return "udiv " + da_reg(rd, wd, false) + ", " + da_reg(rn, wd, false) + ", " + da_reg(rm, wd, false); }
        if opc == 3 { return "sdiv " + da_reg(rd, wd, false) + ", " + da_reg(rn, wd, false) + ", " + da_reg(rm, wd, false); }
        if opc >= 8 && opc <= 11 {
            String[] names = "lslv,lsrv,asrv,rorv".split(",");
            return (names[opc - 8] + "") + " " + da_reg(rd, wd, false) + ", " + da_reg(rn, wd, false) + ", " + da_reg(rm, wd, false);
        }
        return ".word " + da_hex8(insn) + "  ; undefined (two source)";
    }
    if (insn & 0x5fe00000) == 0x5ac00000 {
        i64 opc = shr(insn, 10) & 63;
        if opc == 0 { return "rbit " + da_reg(rd, wd, false) + ", " + da_reg(rn, wd, false); }
        if opc == 1 { return "rev16 " + da_reg(rd, wd, false) + ", " + da_reg(rn, wd, false); }
        if opc == 2 { String mn = "rev32"; if wd == 0 { mn = "rev"; } return mn + " " + da_reg(rd, wd, false) + ", " + da_reg(rn, wd, false); }
        if opc == 3 { return "rev " + da_reg(rd, wd, false) + ", " + da_reg(rn, wd, false); }
        if opc == 4 { return "clz " + da_reg(rd, wd, false) + ", " + da_reg(rn, wd, false); }
        if opc == 5 { return "cls " + da_reg(rd, wd, false) + ", " + da_reg(rn, wd, false); }
        return ".word " + da_hex8(insn) + "  ; undefined (one source)";
    }
    return ".word " + da_hex8(insn) + "  ; unknown (data processing, register)";
}

// ---------------------------------------------------------------- loads and stores
String da_size_suffix(i64 size, i64 opc) {
    if size == 0 { if opc == 2 { return "b sx->w"; } if opc == 3 { return "b sx->x"; } return "b"; }
    if size == 1 { if opc == 2 { return "h sx->w"; } if opc == 3 { return "h sx->x"; } return "h"; }
    if size == 2 { if opc == 2 { return "sw"; } return ""; }
    return "";
}

String da_ldst_reg(i64 insn) {
    i64 size = shr(insn, 30) & 3;
    i64 opc = shr(insn, 22) & 3;
    i64 rt = insn & 31;
    i64 rn = shr(insn, 5) & 31;
    bool is_load = opc != 0;
    String mn = "str";
    if is_load { mn = "ldr"; }
    String suf = "";
    if size == 0 { if opc == 2 { suf = "sb"; } else if opc == 3 { suf = "sb"; } else { suf = "b"; } }
    else if size == 1 { if opc == 2 || opc == 3 { suf = "sh"; } else { suf = "h"; } }
    else if size == 2 && opc == 2 { suf = "sw"; }
    i64 wd = 1; if size < 3 && suf.len > 0 && opc == 3 { wd = 0; }
    String rtxt = da_reg(rt, 0, false);
    if size == 3 { rtxt = da_reg(rt, 1, false); }
    else if opc == 2 && size == 2 { rtxt = da_reg(rt, 0, false); }       // LDRSW destination is w or x depending on opc bit0; opc==2 -> x, opc==3 -> w (handled below)
    else if opc == 3 { rtxt = da_reg(rt, 0, false); }
    if (size == 0 || size == 1) && opc == 2 { rtxt = da_reg(rt, 1, false); }    // LDRSB/LDRSH into x (opc 2) vs w (opc 3)
    if size == 2 && opc == 2 { rtxt = da_reg(rt, 1, false); }                    // LDRSW always into x
    String addr;
    if (shr(insn, 24) & 1) == 1 { i64 off = (shr(insn, 10) & 4095) << size; if off == 0 { addr = "[" + da_reg(rn, 1, true) + "]"; } else { addr = "[" + da_reg(rn, 1, true) + ", #" + stg(off) + "]"; } }
    else if (shr(insn, 21) & 1) == 1 {
        i64 rm = shr(insn, 16) & 31;
        i64 option = shr(insn, 13) & 7;
        addr = "[" + da_reg(rn, 1, true) + ", " + da_reg(rm, 1, false) + ", " + da_extend_name(option) + "]";
    } else {
        i64 imm = da_sx(shr(insn, 12) & 511, 9);
        i64 kind = shr(insn, 10) & 3;
        if kind == 0 { addr = "[" + da_reg(rn, 1, true) + ", #" + da_signed(imm) + "]  ; unscaled"; }
        else if kind == 1 { addr = "[" + da_reg(rn, 1, true) + "], #" + da_signed(imm) + "  ; post-index"; }
        else { addr = "[" + da_reg(rn, 1, true) + ", #" + da_signed(imm) + "]!  ; pre-index"; }
    }
    return mn + suf + " " + rtxt + ", " + addr;
}

String da_ldst_pair(i64 insn) {
    i64 opc = shr(insn, 30) & 3;
    i64 kind = shr(insn, 23) & 3;
    i64 l = shr(insn, 22) & 1;
    i64 imm = da_sx(shr(insn, 15) & 127, 7);
    i64 rt2 = shr(insn, 10) & 31;
    i64 rn = shr(insn, 5) & 31;
    i64 rt = insn & 31;
    i64 wd = 0; if opc == 2 { wd = 1; }
    i64 bytes = 4; if opc == 2 { bytes = 8; }
    i64 off = imm * bytes;
    String mn = "stp"; if l == 1 { mn = "ldp"; if opc == 1 { mn = "ldpsw"; } }
    String addr;
    if kind == 1 { addr = "[" + da_reg(rn, 1, true) + "], #" + da_signed(off) + "  ; post-index"; }
    else if kind == 2 { if off == 0 { addr = "[" + da_reg(rn, 1, true) + "]"; } else { addr = "[" + da_reg(rn, 1, true) + ", #" + da_signed(off) + "]"; } }
    else { addr = "[" + da_reg(rn, 1, true) + ", #" + da_signed(off) + "]!  ; pre-index"; }
    i64 rwd = wd; if opc == 1 { rwd = 1; }
    return mn + " " + da_reg(rt, rwd, false) + ", " + da_reg(rt2, rwd, false) + ", " + addr;
}

String da_ldst_excl(i64 insn) {
    i64 size = shr(insn, 30) & 3;
    i64 o2 = shr(insn, 23) & 1;
    i64 l = shr(insn, 22) & 1;
    i64 o1 = shr(insn, 21) & 1;
    i64 rs = shr(insn, 16) & 31;
    i64 rt2 = shr(insn, 10) & 31;
    i64 rn = shr(insn, 5) & 31;
    i64 rt = insn & 31;
    i64 wd = 0; if size == 3 { wd = 1; }
    String base = "[" + da_reg(rn, 1, true) + "]";
    if o1 == 1 && o2 == 0 {
        if l == 1 { return "ldxp " + da_reg(rt, wd, false) + ", " + da_reg(rt2, wd, false) + ", " + base; }
        return "stxp " + da_reg(rs, 0, false) + ", " + da_reg(rt, wd, false) + ", " + da_reg(rt2, wd, false) + ", " + base;
    }
    if o1 == 1 && o2 == 1 { return "cas " + da_reg(rs, wd, false) + ", " + da_reg(rt, wd, false) + ", " + base; }
    if l == 1 { return "ldxr " + da_reg(rt, wd, false) + ", " + base; }
    return "stxr " + da_reg(rs, 0, false) + ", " + da_reg(rt, wd, false) + ", " + base;
}

String da_ldst_lit(i64 insn, i64 addr) {
    i64 opc = shr(insn, 30) & 3;
    i64 rt = insn & 31;
    i64 target = addr + (da_sx(shr(insn, 5) & 0x7ffff, 19) << 2);
    String mn = "ldr";
    i64 wd = 1; if opc == 0 { wd = 0; } if opc == 2 { mn = "ldrsw"; wd = 1; }
    return mn + " " + da_reg(rt, wd, false) + ", " + da_hex8(target);
}

String da_atomic(i64 insn) {
    i64 o3 = shr(insn, 15) & 1;
    i64 opc = shr(insn, 12) & 7;
    i64 size = shr(insn, 30) & 3;
    i64 wd = 0; if size == 3 { wd = 1; }
    i64 rs = shr(insn, 16) & 31;
    i64 rn = shr(insn, 5) & 31;
    i64 rt = insn & 31;
    String mn = "ldadd";
    if o3 == 1 { mn = "swp"; }
    else if opc == 1 { mn = "ldclr"; } else if opc == 2 { mn = "ldeor"; } else if opc == 3 { mn = "ldset"; }
    else if opc == 4 { mn = "ldsmax"; } else if opc == 5 { mn = "ldsmin"; } else if opc == 6 { mn = "ldumax"; } else if opc == 7 { mn = "ldumin"; }
    return mn + " " + da_reg(rs, wd, false) + ", " + da_reg(rt, wd, false) + ", [" + da_reg(rn, 1, true) + "]";
}

// ---------------------------------------------------------------- branches and system
String da_branch_sys(i64 insn, i64 addr) {
    if (insn & 0x7c000000) == 0x14000000 {
        i64 imm = da_sx(insn & 0x3ffffff, 26) << 2;
        String mn = "b"; if shr(insn, 31) == 1 { mn = "bl"; }
        return mn + " " + da_hex8(addr + imm);
    }
    if (insn & 0x7e000000) == 0x34000000 {
        i64 sfb = shr(insn, 31) & 1;
        String mn = "cbz"; if (shr(insn, 24) & 1) == 1 { mn = "cbnz"; }
        return mn + " " + da_reg(insn & 31, sfb, false) + ", " + da_hex8(addr + (da_sx(shr(insn, 5) & 0x7ffff, 19) << 2));
    }
    if (insn & 0x7e000000) == 0x36000000 {
        i64 bit = ((shr(insn, 31) & 1) << 5) | (shr(insn, 19) & 31);
        String mn = "tbz"; if (shr(insn, 24) & 1) == 1 { mn = "tbnz"; }
        return mn + " " + da_reg(insn & 31, 1, false) + ", #" + stg(bit) + ", " + da_hex8(addr + (da_sx(shr(insn, 5) & 0x3fff, 14) << 2));
    }
    if (insn & 0xff000010) == 0x54000000 {
        return "b." + da_cond_name(insn & 15) + " " + da_hex8(addr + (da_sx(shr(insn, 5) & 0x7ffff, 19) << 2));
    }
    if (insn & 0xfe000000) == 0xd6000000 {
        i64 opc = shr(insn, 21) & 15;
        i64 rn = shr(insn, 5) & 31;
        if opc == 2 && rn == 30 { return "ret"; }
        String mn = "br"; if opc == 1 { mn = "blr"; } else if opc == 2 { mn = "ret"; }
        return mn + " " + da_reg(rn, 1, false);
    }
    if (insn & 0xffe0001f) == 0xd4000001 { return "svc #" + stg(shr(insn, 5) & 0xffff); }
    if (insn & 0xffe0001f) == 0xd4200000 { return "brk #" + stg(shr(insn, 5) & 0xffff); }
    if (insn & 0xfffff01f) == 0xd503201f {
        i64 crm = shr(insn, 8) & 15;
        i64 op2 = shr(insn, 5) & 7;
        if crm == 0 && op2 == 0 { return "nop"; }
        if op2 == 1 { return "yield"; }
        if op2 == 2 { return "wfe"; }
        if op2 == 3 { return "wfi"; }
        if op2 == 4 { return "sev"; }
        return "hint #" + stg((crm << 3) | op2);
    }
    if (insn & 0xfffff0ff) == 0xd503309f { return "dsb"; }
    if (insn & 0xfffff0ff) == 0xd50330bf { return "dmb"; }
    if (insn & 0xfffff0ff) == 0xd503305f { return "isb"; }
    if (insn & 0xfff00000) == 0xd5300000 { return "mrs " + da_reg(insn & 31, 1, false) + ", s<sysreg>"; }
    if (insn & 0xfff00000) == 0xd5100000 { return "msr s<sysreg>, " + da_reg(insn & 31, 1, false); }
    if (insn & 0xfff8f01f) == 0xd500401f { return "msr <imm>"; }
    if (insn & 0xfffff000) == 0xd5087000 { return "dc <op>, " + da_reg(insn & 31, 1, false); }
    if (insn & 0xfffff000) == 0xd50b7000 { return "ic <op>, " + da_reg(insn & 31, 1, false); }
    return ".word " + da_hex8(insn) + "  ; unknown (branch/system)";
}

// one instruction, decoded the way jx86 would run it; addr is where it sits (used by adr/adrp, branches, ldr literal)
String disasm_a64_one(i64 insn, i64 addr) {
    i64 g = shr(insn, 25) & 15;
    if g == 8 || g == 9 { return da_dp_imm(insn, addr); }
    if g == 10 || g == 11 { return da_branch_sys(insn, addr); }
    if g == 5 || g == 13 { return da_dp_reg(insn); }
    if g == 4 || g == 6 || g == 12 || g == 14 {
        if (shr(insn, 26) & 1) == 1 { return ".word " + da_hex8(insn) + "  ; simd/fp (not decoded)"; }
        if (insn & 0x3b000000) == 0x18000000 { return da_ldst_lit(insn, addr); }
        if (insn & 0x3a000000) == 0x28000000 { return da_ldst_pair(insn); }
        if (insn & 0x3f000000) == 0x08000000 { return da_ldst_excl(insn); }
        if (insn & 0x3a000000) == 0x38000000 {
            if ((shr(insn, 24) & 1) == 0) && ((shr(insn, 21) & 1) == 1) && ((shr(insn, 10) & 3) == 0) { return da_atomic(insn); }
            return da_ldst_reg(insn);
        }
        return ".word " + da_hex8(insn) + "  ; unknown (load/store)";
    }
    return ".word " + da_hex8(insn) + "  ; simd/fp (not decoded)";
}
