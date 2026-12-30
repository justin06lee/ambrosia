import { describe, expect, test } from "bun:test";
import { mkdtempSync, readFileSync, rmSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { spawnSync } from "node:child_process";
import { join, resolve } from "node:path";

const ROOT = resolve(import.meta.dir, "../..");

describe("Round AEX: Korean 2-beolsik Hangul IME (ambrosia-input)", () => {
    test("compiled hangul.h composes words, Shift jamo, compound vowels/codas, coda splits, and Backspace decomposition", () => {
        const tmp = mkdtempSync(join(tmpdir(), "ambrosia-aex-"));
        try {
            const harness = join(tmp, "test_hangul.c");
            const bin = join(tmp, "test_hangul");
            writeFileSync(
                harness,
                `
#include <assert.h>
#include <stdio.h>
#include <string.h>
#include "hangul.h"

static uint32_t ascii_to_evdev(char c, bool *shift) {
    *shift = false;
    switch (c) {
    case 'q': return 16; case 'Q': *shift = true; return 16;
    case 'w': return 17; case 'W': *shift = true; return 17;
    case 'e': return 18; case 'E': *shift = true; return 18;
    case 'r': return 19; case 'R': *shift = true; return 19;
    case 't': return 20; case 'T': *shift = true; return 20;
    case 'y': return 21; case 'Y': *shift = true; return 21;
    case 'u': return 22; case 'U': *shift = true; return 22;
    case 'i': return 23; case 'I': *shift = true; return 23;
    case 'o': return 24; case 'O': *shift = true; return 24;
    case 'p': return 25; case 'P': *shift = true; return 25;
    case 'a': return 30; case 'A': *shift = true; return 30;
    case 's': return 31; case 'S': *shift = true; return 31;
    case 'd': return 32; case 'D': *shift = true; return 32;
    case 'f': return 33; case 'F': *shift = true; return 33;
    case 'g': return 34; case 'G': *shift = true; return 34;
    case 'h': return 35; case 'H': *shift = true; return 35;
    case 'j': return 36; case 'J': *shift = true; return 36;
    case 'k': return 37; case 'K': *shift = true; return 37;
    case 'l': return 38; case 'L': *shift = true; return 38;
    case 'z': return 44; case 'Z': *shift = true; return 44;
    case 'x': return 45; case 'X': *shift = true; return 45;
    case 'c': return 46; case 'C': *shift = true; return 46;
    case 'v': return 47; case 'V': *shift = true; return 47;
    case 'b': return 48; case 'B': *shift = true; return 48;
    case 'n': return 49; case 'N': *shift = true; return 49;
    case 'm': return 50; case 'M': *shift = true; return 50;
    default: return 0;
    }
}

static void type_seq(const char *seq, char *out, size_t cap) {
    HangulState st;
    hangul_reset(&st);
    out[0] = '\\0';
    for (const char *p = seq; *p; p++) {
        if (*p == '\\b') {
            char pre[16];
            hangul_backspace(&st, pre, sizeof pre);
            continue;
        }
        bool sh = false;
        uint32_t kc = ascii_to_evdev(*p, &sh);
        if (kc == 0) {
            char fl[16];
            if (hangul_flush(&st, fl, sizeof fl) > 0)
                strncat(out, fl, cap - strlen(out) - 1);
            char ch[2] = { *p, '\\0' };
            strncat(out, ch, cap - strlen(out) - 1);
            continue;
        }
        char cm[16], pre[16];
        bool ok = hangul_feed_evdev(&st, kc, sh, cm, sizeof cm, pre, sizeof pre);
        assert(ok);
        if (cm[0]) strncat(out, cm, cap - strlen(out) - 1);
    }
    char fl[16];
    if (hangul_flush(&st, fl, sizeof fl) > 0)
        strncat(out, fl, cap - strlen(out) - 1);
}

int main(void) {
    char buf[256];

    // 1. Standard Korean phrases
    type_seq("gksrmf", buf, sizeof buf);
    assert(strcmp(buf, "한글") == 0);
    type_seq("dkssudgktpdy", buf, sizeof buf);
    assert(strcmp(buf, "안녕하세요") == 0);
    type_seq("gksrmf 123!", buf, sizeof buf);
    assert(strcmp(buf, "한글 123!") == 0);

    // 2. Shifted double consonants & vowels
    type_seq("Rkf Qkd Tkd Wkd Ekd rP dO", buf, sizeof buf);
    assert(strcmp(buf, "깔 빵 쌍 짱 땅 계 얘") == 0);

    // 3. Compound vowels
    type_seq("rhk rhks rhl rnjs dml", buf, sizeof buf);
    assert(strcmp(buf, "과 관 괴 권 의") == 0);

    // 4. Compound codas and coda splitting before vowels
    type_seq("rkqtdl", buf, sizeof buf);
    assert(strcmp(buf, "값이") == 0);
    type_seq("rkqtl", buf, sizeof buf);
    assert(strcmp(buf, "갑시") == 0);
    type_seq("dlfrl", buf, sizeof buf);
    assert(strcmp(buf, "일기") == 0);
    type_seq("dkswdk", buf, sizeof buf);
    assert(strcmp(buf, "앉아") == 0);
    type_seq("dkswk", buf, sizeof buf);
    assert(strcmp(buf, "안자") == 0);

    // 5. Non-jongseong double consonants (ㄸ, ㅃ, ㅉ) commit prior syllable cleanly
    type_seq("rkEkd", buf, sizeof buf);
    assert(strcmp(buf, "가땅") == 0);

    // 6. Backspace jamo-by-jamo decomposition (compound coda + compound vowel)
    HangulState st;
    hangul_reset(&st);
    char cm[16], pre[16];
    hangul_feed_evdev(&st, 19, false, cm, sizeof cm, pre, sizeof pre); // ㄱ
    hangul_feed_evdev(&st, 37, false, cm, sizeof cm, pre, sizeof pre); // 가
    hangul_feed_evdev(&st, 16, false, cm, sizeof cm, pre, sizeof pre); // 갑
    hangul_feed_evdev(&st, 20, false, cm, sizeof cm, pre, sizeof pre); // 값
    assert(strcmp(pre, "값") == 0);
    assert(hangul_backspace(&st, pre, sizeof pre) && strcmp(pre, "갑") == 0);
    assert(hangul_backspace(&st, pre, sizeof pre) && strcmp(pre, "가") == 0);
    assert(hangul_backspace(&st, pre, sizeof pre) && strcmp(pre, "ㄱ") == 0);
    assert(hangul_backspace(&st, pre, sizeof pre) && strcmp(pre, "") == 0);
    assert(!hangul_backspace(&st, pre, sizeof pre)); // no preedit left -> pass to app

    // Compound vowel backspace: 과 -> 고 -> ㄱ
    hangul_reset(&st);
    hangul_feed_evdev(&st, 19, false, cm, sizeof cm, pre, sizeof pre);
    hangul_feed_evdev(&st, 35, false, cm, sizeof cm, pre, sizeof pre);
    hangul_feed_evdev(&st, 37, false, cm, sizeof cm, pre, sizeof pre);
    assert(strcmp(pre, "과") == 0);
    assert(hangul_backspace(&st, pre, sizeof pre) && strcmp(pre, "고") == 0);
    assert(hangul_backspace(&st, pre, sizeof pre) && strcmp(pre, "ㄱ") == 0);

    // 7. Non-Hangul keycode returns false
    assert(!hangul_feed_evdev(&st, 57, false, cm, sizeof cm, pre, sizeof pre)); // Space

    puts("HANGUL_C_TESTS_OK");
    return 0;
}
`,
            );
            const cc = spawnSync("cc", ["-std=c11", "-Wall", "-Wextra", "-Werror", `-I${join(ROOT, "input/src")}`, harness, "-o", bin], {
                encoding: "utf8",
            });
            expect(cc.status, cc.stderr).toBe(0);
            const run = spawnSync(bin, [], { encoding: "utf8" });
            expect(run.status, run.stderr).toBe(0);
            expect(run.stdout.trim()).toBe("HANGUL_C_TESTS_OK");
        } finally {
            rmSync(tmp, { recursive: true, force: true });
        }
    });

    test("ambrosia-input bypasses password/PIN fields, refuses invalid modes, and wires shell/InputSources/Spotlight/Ctrl+Space", () => {
        const mainC = readFileSync(join(ROOT, "input/src/main.c"), "utf8");
        expect(mainC).toContain('#include "hangul.h"');
        expect(mainC).toContain("HINT_HIDDEN_TEXT = 0x40u");
        expect(mainC).toContain("HINT_SENSITIVE_DATA = 0x80u");
        expect(mainC).toContain("HINT_LATIN = 0x100u");
        expect(mainC).toContain("PURPOSE_PASSWORD = 8u");
        expect(mainC).toContain("PREEDIT_STYLE_UNDERLINE = 5u");
        expect(mainC).toContain("zwp_input_method_context_v1_grab_keyboard");
        expect(mainC).toContain("zwp_input_method_context_v1_preedit_string");
        expect(mainC).toContain("zwp_input_method_context_v1_commit_string");
        expect(mainC).toContain("unknown mode '%s'");
        expect(mainC).toContain("notify_shell_input_switch");
        expect(mainC).toContain("mods_depressed = mods_latched = mods_locked = mods_group = 0;");
        expect(mainC).toContain("if (key == EV_SPACE)");
        expect(mainC).toContain("wl_display_flush(g_display);");
        expect(mainC).toContain("zwp_input_method_context_v1_preedit_cursor(context, -1);");

        const inputSources = readFileSync(join(ROOT, "shell/InputSources.qml"), "utf8");
        expect(inputSources).toContain("isKoreanLayout");
        expect(inputSources).toContain('["/usr/lib/ambrosia/ambrosia-input", "mode", mode]');
        expect(inputSources).toContain("onIsHangulChanged: syncImeMode()");

        const searchQml = readFileSync(join(ROOT, "shell/Search.qml"), "utf8");
        expect(searchQml).toContain("if (field.inputMethodComposing)");
        expect(searchQml).toContain("Qt.inputMethod.reset();");
        expect(searchQml).toContain("Qt.inputMethod.commit();");
        expect(searchQml).toContain('visible: field.text === "" && !field.inputMethodComposing');

        const renameFieldQml = readFileSync(join(ROOT, "files/qml/RenameField.qml"), "utf8");
        expect(renameFieldQml).toContain("if (input.inputMethodComposing)");
        expect(renameFieldQml).toContain("Qt.inputMethod.commit();");
        expect(renameFieldQml).toContain("input.displayText");
        expect(renameFieldQml).toContain("inputMethodComposing && preeditText !== \"\"");
        expect(renameFieldQml).toContain("onAccepted: if (!inputMethodComposing || preeditText === \"\") field.commit()");

        const shellQml = readFileSync(join(ROOT, "shell/shell.qml"), "utf8");
        expect(shellQml).toContain('else if (cmd === "inputSwitch") shellIpc.inputSwitch();');
        expect(shellQml).toContain("function inputSwitch(): void");

        const desktop = readFileSync(join(ROOT, "session/org.ambrosia.input-switch.desktop"), "utf8");
        expect(desktop).toContain("Exec=/usr/bin/ambrosia input-switch");

        const glassCpp = readFileSync(join(ROOT, "glass/effect/glass.cpp"), "utf8");
        expect(glassCpp).toContain('QStringLiteral("Ambrosia Input Switch")');
        expect(glassCpp).toContain("Qt::CTRL | Qt::Key_Space");
        expect(glassCpp).toContain("Qt::Key_Hangul");
        expect(glassCpp).toContain('sendShellFifo(QByteArrayLiteral("inputSwitch\\n"))');

        const pkgbuild = readFileSync(join(ROOT, "packaging/PKGBUILD"), "utf8");
        expect(pkgbuild).toContain("session/org.ambrosia.input-switch.desktop");
    });
});
