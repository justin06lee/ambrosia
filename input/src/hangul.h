// Pure C11 2-beolsik (두벌식) Hangul composition automaton for ambrosia-input.
// Zero external dependencies so both Linux ambrosia-input and cross-platform
// unit tests compile and verify the exact same state machine.
#ifndef AMBROSIA_HANGUL_H
#define AMBROSIA_HANGUL_H

#include <stdbool.h>
#include <stddef.h>
#include <stdint.h>

typedef struct {
    int lead;  // Choseong 0..18, or -1 if none
    int vowel; // Jungseong 0..20, or -1 if none
    int tail;  // Jongseong 1..27, or 0 if none
} HangulState;

static inline void hangul_reset(HangulState *s)
{
    s->lead = -1;
    s->vowel = -1;
    s->tail = 0;
}

static inline bool hangul_has_preedit(const HangulState *s)
{
    return s->lead >= 0 || s->vowel >= 0;
}

static inline size_t hangul_encode_utf8(uint32_t cp, char *out, size_t cap)
{
    if (cp < 0x80) {
        if (cap < 2) return 0;
        out[0] = (char)cp;
        out[1] = '\0';
        return 1;
    }
    if (cp < 0x800) {
        if (cap < 3) return 0;
        out[0] = (char)(0xC0 | (cp >> 6));
        out[1] = (char)(0x80 | (cp & 0x3F));
        out[2] = '\0';
        return 2;
    }
    if (cp < 0x10000) {
        if (cap < 4) return 0;
        out[0] = (char)(0xE0 | (cp >> 12));
        out[1] = (char)(0x80 | ((cp >> 6) & 0x3F));
        out[2] = (char)(0x80 | (cp & 0x3F));
        out[3] = '\0';
        return 3;
    }
    if (cap < 5) return 0;
    out[0] = (char)(0xF0 | (cp >> 18));
    out[1] = (char)(0x80 | ((cp >> 12) & 0x3F));
    out[2] = (char)(0x80 | ((cp >> 6) & 0x3F));
    out[3] = (char)(0x80 | (cp & 0x3F));
    out[4] = '\0';
    return 4;
}

static inline uint32_t hangul_current_codepoint(const HangulState *s)
{
    static const uint32_t compat_lead[19] = {
        0x3131, 0x3132, 0x3134, 0x3137, 0x3138, 0x3139, 0x3141, 0x3142, 0x3143,
        0x3145, 0x3146, 0x3147, 0x3148, 0x3149, 0x314A, 0x314B, 0x314C, 0x314D, 0x314E
    };
    if (s->lead >= 0 && s->vowel >= 0) {
        return 0xAC00u + (uint32_t)((s->lead * 21 + s->vowel) * 28 + s->tail);
    }
    if (s->lead >= 0) {
        return compat_lead[s->lead];
    }
    if (s->vowel >= 0) {
        return 0x314Fu + (uint32_t)s->vowel;
    }
    return 0;
}

static inline size_t hangul_render_preedit(const HangulState *s, char *out, size_t cap)
{
    if (cap == 0) return 0;
    out[0] = '\0';
    const uint32_t cp = hangul_current_codepoint(s);
    if (cp == 0) return 0;
    return hangul_encode_utf8(cp, out, cap);
}

static inline size_t hangul_flush(HangulState *s, char *commit, size_t cap)
{
    const size_t n = hangul_render_preedit(s, commit, cap);
    hangul_reset(s);
    return n;
}

static inline int hangul_lead_to_tail(int lead)
{
    static const int map[19] = {
        1, 2, 4, 7, -1, 8, 16, 17, -1, 19, 20, 21, 22, -1, 23, 24, 25, 26, 27
    };
    return (lead >= 0 && lead < 19) ? map[lead] : -1;
}

static inline int hangul_combine_vowel(int v1, int v2)
{
    if (v1 == 8) { // ㅗ
        if (v2 == 0) return 9;   // ㅘ
        if (v2 == 1) return 10;  // ㅙ
        if (v2 == 20) return 11; // ㅚ
    } else if (v1 == 13) { // ㅜ
        if (v2 == 4) return 14;  // ㅝ
        if (v2 == 5) return 15;  // ㅞ
        if (v2 == 20) return 16; // ㅟ
    } else if (v1 == 18 && v2 == 20) { // ㅡ + ㅣ -> ㅢ
        return 19;
    }
    return -1;
}

static inline int hangul_uncombine_vowel(int v)
{
    if (v == 9 || v == 10 || v == 11) return 8;
    if (v == 14 || v == 15 || v == 16) return 13;
    if (v == 19) return 18;
    return -1;
}

static inline int hangul_combine_tail(int t1, int t2)
{
    if (t1 == 1 && t2 == 19) return 3;  // ㄱ+ㅅ=ㄳ
    if (t1 == 4 && t2 == 22) return 5;  // ㄴ+ㅈ=ㄵ
    if (t1 == 4 && t2 == 27) return 6;  // ㄴ+ㅎ=ㄶ
    if (t1 == 8) { // ㄹ+...
        if (t2 == 1) return 9;   // ㄺ
        if (t2 == 16) return 10; // ㄻ
        if (t2 == 17) return 11; // ㄼ
        if (t2 == 19) return 12; // ㄽ
        if (t2 == 25) return 13; // ㄾ
        if (t2 == 26) return 14; // ㄿ
        if (t2 == 27) return 15; // ㅀ
    }
    if (t1 == 17 && t2 == 19) return 18; // ㅂ+ㅅ=ㅄ
    return -1;
}

static inline void hangul_split_tail(int tail, int *kept_tail, int *moved_lead)
{
    static const struct { int kept; int lead; } table[28] = {
        {0, -1},
        {0, 0},  {0, 1},  {1, 9},  {0, 2},  {4, 12}, {4, 18}, {0, 3},
        {0, 5},  {8, 0},  {8, 6},  {8, 7},  {8, 9},  {8, 16}, {8, 17},
        {8, 18}, {0, 6},  {0, 7},  {17, 9}, {0, 9},  {0, 10}, {0, 11},
        {0, 12}, {0, 14}, {0, 15}, {0, 16}, {0, 17}, {0, 18}
    };
    if (tail >= 1 && tail <= 27) {
        *kept_tail = table[tail].kept;
        *moved_lead = table[tail].lead;
    } else {
        *kept_tail = 0;
        *moved_lead = -1;
    }
}

// Map Linux evdev keycode + shift to a 2-beolsik jamo.
// Returns 1 for consonant (out_idx = 0..18), 2 for vowel (out_idx = 0..20), 0 if not a Hangul key.
static inline int hangul_map_evdev(uint32_t keycode, bool shift, int *out_idx)
{
    switch (keycode) {
    // Consonants
    case 19: *out_idx = shift ? 1 : 0; return 1;   // R: ㄱ / ㄲ
    case 31: *out_idx = 2; return 1;               // S: ㄴ
    case 18: *out_idx = shift ? 4 : 3; return 1;   // E: ㄷ / ㄸ
    case 33: *out_idx = 5; return 1;               // F: ㄹ
    case 30: *out_idx = 6; return 1;               // A: ㅁ
    case 16: *out_idx = shift ? 8 : 7; return 1;   // Q: ㅂ / ㅃ
    case 20: *out_idx = shift ? 10 : 9; return 1;  // T: ㅅ / ㅆ
    case 32: *out_idx = 11; return 1;              // D: ㅇ
    case 17: *out_idx = shift ? 13 : 12; return 1; // W: ㅈ / ㅉ
    case 46: *out_idx = 14; return 1;              // C: ㅊ
    case 44: *out_idx = 15; return 1;              // Z: ㅋ
    case 45: *out_idx = 16; return 1;              // X: ㅌ
    case 47: *out_idx = 17; return 1;              // V: ㅍ
    case 34: *out_idx = 18; return 1;              // G: ㅎ
    // Vowels
    case 37: *out_idx = 0; return 2;               // K: ㅏ
    case 24: *out_idx = shift ? 3 : 1; return 2;   // O: ㅐ / ㅒ
    case 23: *out_idx = 2; return 2;               // I: ㅑ
    case 36: *out_idx = 4; return 2;               // J: ㅓ
    case 25: *out_idx = shift ? 7 : 5; return 2;   // P: ㅔ / ㅖ
    case 22: *out_idx = 6; return 2;               // U: ㅕ
    case 35: *out_idx = 8; return 2;               // H: ㅗ
    case 21: *out_idx = 12; return 2;              // Y: ㅛ
    case 49: *out_idx = 13; return 2;              // N: ㅜ
    case 48: *out_idx = 17; return 2;              // B: ㅠ
    case 50: *out_idx = 18; return 2;              // M: ㅡ
    case 38: *out_idx = 20; return 2;              // L: ㅣ
    default: return 0;
    }
}

// Feed one evdev key press into the 2-beolsik automaton.
// Returns true if the key was a Hangul jamo key and consumed.
// `commit` receives any completed syllable(s) (UTF-8, or "" if none).
// `preedit` receives the updated preedit syllable/jamo (UTF-8, or "" if none).
static inline bool hangul_feed_evdev(HangulState *s, uint32_t keycode, bool shift,
                                     char *commit, size_t commit_cap,
                                     char *preedit, size_t preedit_cap)
{
    if (commit_cap > 0) commit[0] = '\0';
    if (preedit_cap > 0) preedit[0] = '\0';

    int idx = -1;
    const int kind = hangul_map_evdev(keycode, shift, &idx);
    if (kind == 0)
        return false;

    if (kind == 1) { // Consonant
        if (s->lead < 0 && s->vowel < 0) {
            s->lead = idx;
        } else if (s->lead >= 0 && s->vowel < 0) {
            // Two consonants in a row: commit first standalone consonant, start new lead.
            hangul_flush(s, commit, commit_cap);
            s->lead = idx;
        } else if (s->lead < 0 && s->vowel >= 0) {
            // Standalone vowel followed by consonant: commit vowel, start new lead.
            hangul_flush(s, commit, commit_cap);
            s->lead = idx;
        } else if (s->tail == 0) {
            const int t = hangul_lead_to_tail(idx);
            if (t > 0) {
                s->tail = t;
            } else {
                // ㄸ, ㅃ, ㅉ cannot be a jongseong: commit current syllable, start new lead.
                hangul_flush(s, commit, commit_cap);
                s->lead = idx;
            }
        } else {
            const int t2 = hangul_lead_to_tail(idx);
            const int combined = (t2 > 0) ? hangul_combine_tail(s->tail, t2) : -1;
            if (combined > 0) {
                s->tail = combined;
            } else {
                hangul_flush(s, commit, commit_cap);
                s->lead = idx;
            }
        }
    } else { // Vowel (kind == 2)
        if (s->lead < 0 && s->vowel < 0) {
            s->vowel = idx;
        } else if (s->lead < 0 && s->vowel >= 0) {
            const int cv = hangul_combine_vowel(s->vowel, idx);
            if (cv >= 0) {
                s->vowel = cv;
            } else {
                hangul_flush(s, commit, commit_cap);
                s->vowel = idx;
            }
        } else if (s->vowel < 0) {
            s->vowel = idx;
        } else if (s->tail == 0) {
            const int cv = hangul_combine_vowel(s->vowel, idx);
            if (cv >= 0) {
                s->vowel = cv;
            } else {
                hangul_flush(s, commit, commit_cap);
                s->vowel = idx;
            }
        } else {
            // Split tail: keep first half (if compound) on committed syllable, move lead to new syllable.
            int kept = 0, moved = -1;
            hangul_split_tail(s->tail, &kept, &moved);
            s->tail = kept;
            hangul_flush(s, commit, commit_cap);
            s->lead = moved;
            s->vowel = idx;
        }
    }

    hangul_render_preedit(s, preedit, preedit_cap);
    return true;
}

// Decompose one jamo step on Backspace while composing.
// Returns true if Backspace was consumed by preedit decomposition; false if no preedit was active.
static inline bool hangul_backspace(HangulState *s, char *preedit, size_t preedit_cap)
{
    if (preedit_cap > 0) preedit[0] = '\0';
    if (!hangul_has_preedit(s))
        return false;

    if (s->tail > 0) {
        int kept = 0, moved = -1;
        hangul_split_tail(s->tail, &kept, &moved);
        s->tail = kept;
    } else if (s->vowel >= 0) {
        const int base = hangul_uncombine_vowel(s->vowel);
        s->vowel = base;
    } else {
        s->lead = -1;
    }

    hangul_render_preedit(s, preedit, preedit_cap);
    return true;
}

#endif // AMBROSIA_HANGUL_H
