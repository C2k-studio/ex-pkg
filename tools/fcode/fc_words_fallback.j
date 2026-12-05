// fc_words_fallback.j -- the words fc_conf.j and fc_ext.j use when fc_words.j came back empty (the compiler that built fcode had no
// -words yet, before jexcmp 1.2.41.15). Kept as a plain fixed copy so fcode still colours and completes normally either way.
String fc_words_kw_fallback() { return "if else while for in return break continue switch case default struct enum class itf using module import defer try catch throw new delete true false null sizeof export operator loop local fn fnv fnf fnd move view xor shl shr self test naked frame interrupt align abi device register clobber raw asm reg goto"; }
String fc_words_ty_fallback() { return "int i64 i32 i16 i8 u8 u16 u32 u64 double float flt f32 f64 bool char void str String f32x4 f64x2 i32x4 i64x2 i8x16 vec2 vec3 vec4 mat3 mat4"; }
String fc_words_fn_fallback() { return "jout jin jerr nl stg arr Mem Fs Dir Env Sys Reg Syscall Bit Cpu Atomic Cache"; }

// the words of Jex, loaded once: from fc_words.j (written by gen_words.sh from `jexcmp -words`) when it has anything, else the
// fixed copy in fc_words_fallback.j (an older compiler built this fcode, before jexcmp 1.2.41.15 had -words).
bool g_words_loaded;
String g_kw_words;
String g_ty_words;
String g_fn_words;
void load_words() {
    if g_words_loaded { return; }
    g_words_loaded = true;
    g_kw_words = fc_words_kw();
    g_ty_words = fc_words_ty();
    g_fn_words = fc_words_fn();
    if g_kw_words.len == 0 { g_kw_words = fc_words_kw_fallback(); }
    if g_ty_words.len == 0 { g_ty_words = fc_words_ty_fallback(); }
    if g_fn_words.len == 0 { g_fn_words = fc_words_fn_fallback(); }
}
