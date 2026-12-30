// ambrosia-input: the session's input method.
//
//   ambrosia-input                 what KWin starts: composes Korean 2-beolsik
//                                  (두벌식) Hangul live when Hangul mode is
//                                  active and accepts direct text insertion
//   ambrosia-input type TEXT       hands it TEXT; ends 0 once typed, 1 if
//                                  nothing in front takes text, 2 if not running
//   ambrosia-input mode hangul|latin|toggle
//                                  switches live Hangul composition mode
//   ambrosia-input status          prints current mode ("hangul" or "latin")
//
// KWin tells its input method whenever a text field has the keyboard
// (`activate`, with a context to write through) and when it loses it
// (`deactivate`). When Hangul mode is active and the focused field is NOT a
// password/PIN/sensitive field (`on_content_type`), we grab the Wayland
// keyboard (`zwp_input_method_context_v1_grab_keyboard`) and run our 2-beolsik
// Hangul automaton (`hangul.h`) with live underlined preedit and syllable
// commits, forwarding shortcuts and non-Hangul keys cleanly to the client.
// Password fields never grab the keyboard and always receive Latin input.
#define _GNU_SOURCE
#include <errno.h>
#include <fcntl.h>
#include <poll.h>
#include <signal.h>
#include <stdbool.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/socket.h>
#include <sys/stat.h>
#include <sys/time.h>
#include <sys/un.h>
#include <time.h>
#include <unistd.h>
#include <wayland-client.h>

#include "hangul.h"
#include "input-method-v1.h"

// How long a field must have been quiet before `type` writes to it: after its
// second round of state, or with no second round; what tells two rounds apart;
// and how long a request waits for a field at all.
enum { QUIET_MS = 40, LONG_QUIET_MS = 250, ROUND_MS = 25, GIVE_UP_MS = 1500 };

// text-input-unstable-v1 content hint / purpose values (KWin forwards these
// in zwp_input_method_context_v1::content_type).
enum {
    HINT_HIDDEN_TEXT = 0x40u,
    HINT_SENSITIVE_DATA = 0x80u,
    HINT_LATIN = 0x100u,
    PURPOSE_PASSWORD = 8u,
    PREEDIT_STYLE_UNDERLINE = 5u,
};

// Linux evdev keycodes used for modifier & control tracking.
enum {
    EV_ESC = 1u,
    EV_BACKSPACE = 14u,
    EV_LCTRL = 29u,
    EV_LSHIFT = 42u,
    EV_RSHIFT = 54u,
    EV_LALT = 56u,
    EV_SPACE = 57u,
    EV_RCTRL = 97u,
    EV_RALT = 100u,
    EV_HANGEUL = 122u,
    EV_LMETA = 125u,
    EV_RMETA = 126u,
};

static struct wl_display *g_display;
static struct zwp_input_method_v1 *method;
static uint32_t method_name;
static struct zwp_input_method_context_v1 *context;
static uint32_t serial;
static volatile sig_atomic_t stop_requested;

// Live Korean 2-beolsik IME state.
static bool hangul_mode = false;
static bool sensitive_field = false;
static struct wl_keyboard *grabbed_kb;
static HangulState hangul_state;
static bool consumed_keys[256];
static uint32_t mods_depressed;
static uint32_t mods_latched;
static uint32_t mods_locked;
static uint32_t mods_group;
static bool shift_l, shift_r, ctrl_l, ctrl_r, alt_l, alt_r, meta_l, meta_r;

static void on_stop_signal(int sig)
{
    (void)sig;
    stop_requested = 1;
}

// The one request being served: who asked, what to type, and until when.
static int asker = -1;
static char text[4096];
static size_t length;
static bool complete;
static long long deadline;
// When the field last changed hands or sent its state, and how many rounds
// of state it has sent since it became active.
static long long touched_at;
static int rounds;

static long long now(void)
{
    struct timespec t;
    clock_gettime(CLOCK_MONOTONIC, &t);
    return t.tv_sec * 1000LL + t.tv_nsec / 1000000;
}

// AMBROSIA_INPUT_DEBUG=1 in its environment: each thing that happens, with
// the time in milliseconds, on stderr (which KWin passes on to its own).
static bool debug;
#define LOG(...) do { if (debug) { fprintf(stderr, "ambrosia-input %lld: ", now()); fprintf(stderr, __VA_ARGS__); fputc('\n', stderr); } } while (0)

static bool socket_path(struct sockaddr_un *address)
{
    const char *runtime = getenv("XDG_RUNTIME_DIR");
    if (!runtime || !*runtime)
        return false;
    memset(address, 0, sizeof *address);
    address->sun_family = AF_UNIX;
    const int n = snprintf(address->sun_path, sizeof address->sun_path, "%s/ambrosia-input", runtime);
    return n > 0 && (size_t)n < sizeof address->sun_path;
}

static void notify_shell_input_switch(void)
{
    const char *runtime = getenv("XDG_RUNTIME_DIR");
    if (!runtime || !*runtime)
        return;
    char path[512];
    const int n = snprintf(path, sizeof path, "%s/ambrosia-shell.cmd", runtime);
    if (n <= 0 || (size_t)n >= sizeof path)
        return;
    struct stat st;
    if (lstat(path, &st) != 0 || !S_ISFIFO(st.st_mode) || st.st_uid != getuid())
        return;
    const int fd = open(path, O_WRONLY | O_NONBLOCK | O_CLOEXEC | O_NOFOLLOW);
    if (fd < 0)
        return;
    (void)!write(fd, "inputSwitch\n", 12);
    close(fd);
}

static void answer(const char *word)
{
    if (asker < 0)
        return;
    LOG("answer %s", word);
    (void)!write(asker, word, strlen(word));
    close(asker);
    asker = -1;
    length = 0;
    complete = false;
}

// When the field in front may be written to (see the top), or -1 with none.
static long long ready_at(void)
{
    if (!context)
        return -1;
    return touched_at + (rounds >= 2 ? QUIET_MS : LONG_QUIET_MS);
}

static void send_preedit(const char *preedit)
{
    if (!context)
        return;
    const size_t plen = preedit ? strlen(preedit) : 0;
    if (plen > 0) {
        zwp_input_method_context_v1_preedit_styling(context, 0, (uint32_t)plen, PREEDIT_STYLE_UNDERLINE);
        zwp_input_method_context_v1_preedit_cursor(context, (int32_t)plen);
        zwp_input_method_context_v1_preedit_string(context, serial, preedit, preedit);
    } else {
        // Negative cursor index (-1) hides the preedit cursor so Qt6's
        // QWaylandTextInputv2 emits no QInputMethodEvent::Cursor attribute and
        // clears QQuickTextInput::inputMethodComposing cleanly.
        zwp_input_method_context_v1_preedit_cursor(context, -1);
        zwp_input_method_context_v1_preedit_string(context, serial, "", "");
    }
}

static void flush_preedit(void)
{
    if (!hangul_has_preedit(&hangul_state))
        return;
    char commit[16];
    const size_t n = hangul_flush(&hangul_state, commit, sizeof commit);
    if (context) {
        send_preedit("");
        if (n > 0)
            zwp_input_method_context_v1_commit_string(context, serial, commit);
        if (g_display)
            wl_display_flush(g_display);
    }
}

static void reset_kb_tracking(void)
{
    memset(consumed_keys, 0, sizeof consumed_keys);
    mods_depressed = mods_latched = mods_locked = mods_group = 0;
    shift_l = shift_r = ctrl_l = ctrl_r = alt_l = alt_r = meta_l = meta_r = false;
}

static void release_grab(bool do_flush)
{
    if (do_flush && context && !sensitive_field)
        flush_preedit();
    else
        hangul_reset(&hangul_state);
    if (grabbed_kb) {
        wl_keyboard_destroy(grabbed_kb);
        grabbed_kb = NULL;
    }
    reset_kb_tracking();
}

static void on_kb_keymap(void *data, struct wl_keyboard *kb, uint32_t format, int32_t fd, uint32_t size)
{
    (void)data, (void)kb, (void)format, (void)size;
    if (fd >= 0)
        close(fd);
}

static void on_kb_enter(void *data, struct wl_keyboard *kb, uint32_t s, struct wl_surface *surface, struct wl_array *keys)
{
    (void)data, (void)kb, (void)s, (void)surface, (void)keys;
}

static void on_kb_leave(void *data, struct wl_keyboard *kb, uint32_t s, struct wl_surface *surface)
{
    (void)data, (void)kb, (void)s, (void)surface;
}

static void on_kb_modifiers(void *data, struct wl_keyboard *kb, uint32_t s,
                            uint32_t depressed, uint32_t latched, uint32_t locked, uint32_t group)
{
    (void)data, (void)kb;
    mods_depressed = depressed;
    mods_latched = latched;
    mods_locked = locked;
    mods_group = group;
    if (context)
        zwp_input_method_context_v1_modifiers(context, s, depressed, latched, locked, group);
}

static void on_kb_repeat_info(void *data, struct wl_keyboard *kb, int32_t rate, int32_t delay)
{
    (void)data, (void)kb, (void)rate, (void)delay;
}

static bool is_modifier_keycode(uint32_t key)
{
    return key == EV_LSHIFT || key == EV_RSHIFT || key == EV_LCTRL || key == EV_RCTRL
        || key == EV_LALT || key == EV_RALT || key == EV_LMETA || key == EV_RMETA;
}

static void track_modifier_key(uint32_t key, bool pressed)
{
    switch (key) {
    case EV_LSHIFT: shift_l = pressed; if (!pressed && !shift_r) mods_depressed &= ~1u; break;
    case EV_RSHIFT: shift_r = pressed; if (!pressed && !shift_l) mods_depressed &= ~1u; break;
    case EV_LCTRL:  ctrl_l = pressed;  if (!pressed && !ctrl_r)  mods_depressed &= ~4u; break;
    case EV_RCTRL:  ctrl_r = pressed;  if (!pressed && !ctrl_l)  mods_depressed &= ~4u; break;
    case EV_LALT:   alt_l = pressed;   if (!pressed && !alt_r)   mods_depressed &= ~8u; break;
    case EV_RALT:   alt_r = pressed;   if (!pressed && !alt_l)   mods_depressed &= ~8u; break;
    case EV_LMETA:  meta_l = pressed;  if (!pressed && !meta_r)  mods_depressed &= ~64u; break;
    case EV_RMETA:  meta_r = pressed;  if (!pressed && !meta_l)  mods_depressed &= ~64u; break;
    default: break;
    }
}

static void on_kb_key(void *data, struct wl_keyboard *kb, uint32_t kb_serial,
                      uint32_t time, uint32_t key, uint32_t state)
{
    (void)data, (void)kb;
    if (!context)
        return;

    const bool pressed = (state == WL_KEYBOARD_KEY_STATE_PRESSED);
    if (is_modifier_keycode(key)) {
        track_modifier_key(key, pressed);
        zwp_input_method_context_v1_key(context, kb_serial, time, key, state);
        return;
    }

    if (!pressed) {
        if (key < 256 && consumed_keys[key]) {
            consumed_keys[key] = false;
            return;
        }
        zwp_input_method_context_v1_key(context, kb_serial, time, key, state);
        return;
    }

    const bool shift_now = shift_l || shift_r || ((mods_depressed & 1u) != 0);
    const bool ctrl_now = ctrl_l || ctrl_r || ((mods_depressed & 4u) != 0);
    const bool alt_now = alt_l || alt_r || ((mods_depressed & 8u) != 0);
    const bool meta_now = meta_l || meta_r || ((mods_depressed & 64u) != 0);

    // Hangul key or Ctrl+Space switches input source cleanly even while grabbed.
    if (key == EV_HANGEUL || (key == EV_SPACE && ctrl_now && !alt_now && !meta_now)) {
        if (key < 256) consumed_keys[key] = true;
        hangul_mode = !hangul_mode;
        release_grab(true);
        notify_shell_input_switch();
        LOG("input switch via key %u -> mode=%s", key, hangul_mode ? "hangul" : "latin");
        return;
    }

    // Never intercept chords with Ctrl / Alt / Meta: flush preedit first and pass through.
    if (ctrl_now || alt_now || meta_now) {
        flush_preedit();
        zwp_input_method_context_v1_key(context, kb_serial, time, key, state);
        return;
    }

    // Backspace decomposes composing syllable jamo-by-jamo before deleting committed text.
    if (key == EV_BACKSPACE) {
        char preedit[16];
        if (hangul_backspace(&hangul_state, preedit, sizeof preedit)) {
            send_preedit(preedit);
            consumed_keys[key] = true;
            return;
        }
        zwp_input_method_context_v1_key(context, kb_serial, time, key, state);
        return;
    }

    char commit[16];
    char preedit[16];
    if (hangul_feed_evdev(&hangul_state, key, shift_now, commit, sizeof commit, preedit, sizeof preedit)) {
        if (commit[0] != '\0')
            zwp_input_method_context_v1_commit_string(context, serial, commit);
        send_preedit(preedit);
        if (key < 256)
            consumed_keys[key] = true;
        return;
    }

    // Plain Space: commit pending preedit + " " atomically on the single
    // text-input stream so Space never races out of order with Hangul syllables.
    if (key == EV_SPACE) {
        char out[20] = " ";
        if (hangul_has_preedit(&hangul_state)) {
            char commit[16];
            const size_t n = hangul_flush(&hangul_state, commit, sizeof commit);
            if (n > 0 && n + 2 <= sizeof out) {
                memcpy(out, commit, n);
                out[n] = ' ';
                out[n + 1] = '\0';
            }
        }
        zwp_input_method_context_v1_commit_string(context, serial, out);
        if (key < 256)
            consumed_keys[key] = true;
        return;
    }

    // Non-Hangul key (Return, Tab, Escape, digits, punctuation, arrows):
    // commit any pending preedit first so syllable order is preserved, then pass key through.
    flush_preedit();
    zwp_input_method_context_v1_key(context, kb_serial, time, key, state);
}

static const struct wl_keyboard_listener grab_kb_listener = {
    .keymap = on_kb_keymap,
    .enter = on_kb_enter,
    .leave = on_kb_leave,
    .key = on_kb_key,
    .modifiers = on_kb_modifiers,
    .repeat_info = on_kb_repeat_info,
};

static void update_grab(void)
{
    const bool want_grab = (context != NULL) && hangul_mode && !sensitive_field;
    if (want_grab && !grabbed_kb) {
        grabbed_kb = zwp_input_method_context_v1_grab_keyboard(context);
        if (grabbed_kb) {
            wl_keyboard_add_listener(grabbed_kb, &grab_kb_listener, NULL);
            reset_kb_tracking();
            if (g_display)
                wl_display_flush(g_display);
            LOG("grabbed keyboard for Hangul (context=%p)", (void *)context);
        }
    } else if (!want_grab && grabbed_kb) {
        LOG("releasing keyboard grab (mode=%s sensitive=%d)", hangul_mode ? "hangul" : "latin", sensitive_field ? 1 : 0);
        release_grab(true);
        if (g_display)
            wl_display_flush(g_display);
    }
}

static void on_surrounding_text(void *data, struct zwp_input_method_context_v1 *c, const char *t, uint32_t cursor, uint32_t anchor)
{
    (void)data, (void)c, (void)cursor, (void)anchor;
    LOG("surrounding_text %zu bytes", t ? strlen(t) : 0);
}
static void on_reset(void *data, struct zwp_input_method_context_v1 *c)
{
    (void)data;
    LOG("reset");
    if (c == context)
        hangul_reset(&hangul_state);
}
static void on_content_type(void *data, struct zwp_input_method_context_v1 *c, uint32_t hint, uint32_t purpose)
{
    (void)data;
    if (c != context)
        return;
    const bool sens = (purpose == PURPOSE_PASSWORD)
        || ((hint & (HINT_HIDDEN_TEXT | HINT_SENSITIVE_DATA | HINT_LATIN)) != 0);
    LOG("content_type hint=0x%x purpose=%u sensitive=%d", hint, purpose, sens ? 1 : 0);
    sensitive_field = sens;
    if (sensitive_field && grabbed_kb)
        release_grab(false);
    else
        update_grab();
}
static void on_invoke_action(void *data, struct zwp_input_method_context_v1 *c, uint32_t button, uint32_t index)
{
    (void)data, (void)c, (void)button, (void)index;
}
static void on_commit_state(void *data, struct zwp_input_method_context_v1 *c, uint32_t s)
{
    (void)data;
    LOG("commit_state %u%s", s, c == context ? "" : " (an old field)");
    if (c != context)
        return;
    serial = s;
    const long long at = now();
    if (at - touched_at >= ROUND_MS || rounds == 0)
        rounds++;
    touched_at = at;
    update_grab();
}
static void on_preferred_language(void *data, struct zwp_input_method_context_v1 *c, const char *language)
{
    (void)data, (void)c, (void)language;
}
static const struct zwp_input_method_context_v1_listener context_listener = {
    .surrounding_text = on_surrounding_text,
    .reset = on_reset,
    .content_type = on_content_type,
    .invoke_action = on_invoke_action,
    .commit_state = on_commit_state,
    .preferred_language = on_preferred_language,
};

static void on_activate(void *data, struct zwp_input_method_v1 *m, struct zwp_input_method_context_v1 *c)
{
    (void)data, (void)m;
    if (!c)
        return;
    if (context && context != c) {
        release_grab(false);
        zwp_input_method_context_v1_destroy(context);
    }
    context = c;
    serial = 0;
    rounds = 0;
    sensitive_field = false;
    hangul_reset(&hangul_state);
    touched_at = now();
    LOG("activate %p", (void *)c);
    zwp_input_method_context_v1_add_listener(context, &context_listener, NULL);
    update_grab();
}
static void on_deactivate(void *data, struct zwp_input_method_v1 *m, struct zwp_input_method_context_v1 *c)
{
    (void)data, (void)m;
    if (!c)
        return;
    LOG("deactivate %p", (void *)c);
    if (c == context) {
        release_grab(false);
        context = NULL;
        sensitive_field = false;
    }
    zwp_input_method_context_v1_destroy(c);
    touched_at = now();
}
static const struct zwp_input_method_v1_listener method_listener = {
    .activate = on_activate,
    .deactivate = on_deactivate,
};

static void on_global(void *data, struct wl_registry *registry, uint32_t name, const char *interface, uint32_t version)
{
    (void)data, (void)version;
    if (!method && strcmp(interface, zwp_input_method_v1_interface.name) == 0) {
        method = wl_registry_bind(registry, name, &zwp_input_method_v1_interface, 1);
        if (method) {
            method_name = name;
            zwp_input_method_v1_add_listener(method, &method_listener, NULL);
        }
    }
}
static void on_global_remove(void *data, struct wl_registry *registry, uint32_t name)
{
    (void)data, (void)registry;
    if (method && name == method_name) {
        release_grab(false);
        if (context) {
            zwp_input_method_context_v1_destroy(context);
            context = NULL;
        }
        zwp_input_method_v1_destroy(method);
        method = NULL;
        method_name = 0;
    }
}
static const struct wl_registry_listener registry_listener = {
    .global = on_global,
    .global_remove = on_global_remove,
};

static bool write_all(int fd, const char *buf, size_t len)
{
    size_t sent = 0;
    while (sent < len) {
        const ssize_t n = write(fd, buf + sent, len - sent);
        if (n < 0) {
            if (errno == EINTR)
                continue;
            return false;
        }
        if (n == 0)
            return false;
        sent += (size_t)n;
    }
    return true;
}

// Trim any trailing truncated UTF-8 multibyte sequence when clamping a buffer.
static size_t trim_utf8_tail(const char *buf, size_t len)
{
    if (len == 0)
        return 0;
    size_t i = len;
    while (i > 0 && ((unsigned char)buf[i - 1] & 0xC0) == 0x80)
        i--;
    if (i == 0)
        return 0;
    const unsigned char lead = (unsigned char)buf[i - 1];
    size_t need = 1;
    if ((lead & 0x80) == 0)
        need = 1;
    else if ((lead & 0xE0) == 0xC0)
        need = 2;
    else if ((lead & 0xF0) == 0xE0)
        need = 3;
    else if ((lead & 0xF8) == 0xF0)
        need = 4;
    else
        return i - 1;
    return (len - (i - 1) >= need) ? len : (i - 1);
}

static int send_socket_request(const char *payload, size_t len, char *reply, size_t reply_cap)
{
    struct sockaddr_un address;
    if (!socket_path(&address)) {
        fputs("ambrosia-input: no XDG_RUNTIME_DIR\n", stderr);
        return 2;
    }
    const int fd = socket(AF_UNIX, SOCK_STREAM | SOCK_CLOEXEC, 0);
    if (fd < 0) {
        fputs("ambrosia-input: the input method isn't running (KWin starts it: kwinrc, [Wayland] InputMethod)\n", stderr);
        return 2;
    }
    const struct timeval snd_tv = { .tv_sec = 2, .tv_usec = 0 };
    const struct timeval rcv_tv = { .tv_sec = 5, .tv_usec = 0 };
    (void)setsockopt(fd, SOL_SOCKET, SO_SNDTIMEO, &snd_tv, sizeof snd_tv);
    (void)setsockopt(fd, SOL_SOCKET, SO_RCVTIMEO, &rcv_tv, sizeof rcv_tv);
    if (connect(fd, (struct sockaddr *)&address, sizeof address) < 0) {
        close(fd);
        fputs("ambrosia-input: the input method isn't running (KWin starts it: kwinrc, [Wayland] InputMethod)\n", stderr);
        return 2;
    }
    if (!write_all(fd, payload, len)) {
        close(fd);
        return 1;
    }
    shutdown(fd, SHUT_WR);
    size_t got = 0;
    while (got + 1 < reply_cap) {
        const ssize_t n = read(fd, reply + got, reply_cap - 1 - got);
        if (n < 0) {
            if (errno == EINTR)
                continue;
            break;
        }
        if (n == 0)
            break;
        got += (size_t)n;
        if (memchr(reply, '\n', got))
            break;
    }
    reply[got] = '\0';
    close(fd);
    return 0;
}

static int type_cmd(int count, char **words)
{
    struct sockaddr_un address;
    if (!socket_path(&address)) {
        fputs("ambrosia-input: no XDG_RUNTIME_DIR\n", stderr);
        return 2;
    }
    const int fd = socket(AF_UNIX, SOCK_STREAM | SOCK_CLOEXEC, 0);
    if (fd < 0) {
        fputs("ambrosia-input: the input method isn't running (KWin starts it: kwinrc, [Wayland] InputMethod)\n", stderr);
        return 2;
    }
    const struct timeval snd_tv = { .tv_sec = 2, .tv_usec = 0 };
    const struct timeval rcv_tv = { .tv_sec = 5, .tv_usec = 0 };
    (void)setsockopt(fd, SOL_SOCKET, SO_SNDTIMEO, &snd_tv, sizeof snd_tv);
    (void)setsockopt(fd, SOL_SOCKET, SO_RCVTIMEO, &rcv_tv, sizeof rcv_tv);
    if (connect(fd, (struct sockaddr *)&address, sizeof address) < 0) {
        close(fd);
        fputs("ambrosia-input: the input method isn't running (KWin starts it: kwinrc, [Wayland] InputMethod)\n", stderr);
        return 2;
    }
    for (int i = 0; i < count; i++) {
        if ((i > 0 && !write_all(fd, " ", 1)) || !write_all(fd, words[i], strlen(words[i]))) {
            close(fd);
            return 1;
        }
    }
    shutdown(fd, SHUT_WR);
    char reply[16] = "";
    size_t got = 0;
    while (got < 2 && got < sizeof reply - 1) {
        const ssize_t n = read(fd, reply + got, sizeof reply - 1 - got);
        if (n < 0) {
            if (errno == EINTR)
                continue;
            break;
        }
        if (n == 0)
            break;
        got += (size_t)n;
    }
    close(fd);
    return got >= 2 && strncmp(reply, "ok", 2) == 0 ? 0 : 1;
}

static int mode_cmd(const char *arg)
{
    if (strcmp(arg, "hangul") != 0 && strcmp(arg, "latin") != 0 && strcmp(arg, "toggle") != 0) {
        fprintf(stderr, "ambrosia-input: unknown mode '%s' (expected hangul, latin, or toggle)\n", arg);
        return 2;
    }
    char req[32];
    const int n = snprintf(req, sizeof req, "\x01mode %s", arg);
    if (n <= 0 || (size_t)n >= sizeof req)
        return 2;
    char reply[32] = "";
    const int rc = send_socket_request(req, (size_t)n, reply, sizeof reply);
    if (rc != 0)
        return rc;
    if (strncmp(reply, "hangul", 6) == 0 || strncmp(reply, "latin", 5) == 0) {
        fputs(reply, stdout);
        return 0;
    }
    return 1;
}

static int status_cmd(void)
{
    char reply[32] = "";
    const int rc = send_socket_request("\x01status", 7, reply, sizeof reply);
    if (rc != 0)
        return rc;
    if (reply[0] != '\0') {
        fputs(reply, stdout);
        return 0;
    }
    return 1;
}

static void handle_control_request(void)
{
    if (strcmp(text, "\x01status") == 0) {
        answer(hangul_mode ? "hangul\n" : "latin\n");
        return;
    }
    if (strcmp(text, "\x01mode hangul") == 0) {
        hangul_mode = true;
        update_grab();
        answer("hangul\n");
        return;
    }
    if (strcmp(text, "\x01mode latin") == 0) {
        hangul_mode = false;
        update_grab();
        answer("latin\n");
        return;
    }
    if (strcmp(text, "\x01mode toggle") == 0) {
        hangul_mode = !hangul_mode;
        update_grab();
        answer(hangul_mode ? "hangul\n" : "latin\n");
        return;
    }
    answer("err\n");
}

int main(int argc, char **argv)
{
    signal(SIGPIPE, SIG_IGN);
    if (argc >= 3 && strcmp(argv[1], "type") == 0)
        return type_cmd(argc - 2, argv + 2);
    if (argc == 3 && strcmp(argv[1], "mode") == 0)
        return mode_cmd(argv[2]);
    if (argc == 2 && strcmp(argv[1], "status") == 0)
        return status_cmd();
    if (argc > 1) {
        fputs("usage: ambrosia-input | ambrosia-input type TEXT | ambrosia-input mode hangul|latin|toggle | ambrosia-input status\n", stderr);
        return 2;
    }

    hangul_reset(&hangul_state);
    debug = getenv("AMBROSIA_INPUT_DEBUG") != NULL;
    // WAYLAND_SOCKET, from KWin, is the connection that may be the input method.
    struct wl_display *display = wl_display_connect(NULL);
    if (!display) {
        fputs("ambrosia-input: no Wayland display\n", stderr);
        return 1;
    }
    g_display = display;
    struct wl_registry *registry = wl_display_get_registry(display);
    if (!registry) {
        fputs("ambrosia-input: no Wayland registry\n", stderr);
        wl_display_disconnect(display);
        return 1;
    }
    wl_registry_add_listener(registry, &registry_listener, NULL);
    wl_display_roundtrip(display);
    if (!method) {
        fputs("ambrosia-input: this connection isn't offered the input method (KWin gives it only to the program its own settings start)\n", stderr);
        wl_registry_destroy(registry);
        wl_display_disconnect(display);
        return 1;
    }

    struct sockaddr_un address;
    if (!socket_path(&address)) {
        fputs("ambrosia-input: no XDG_RUNTIME_DIR\n", stderr);
        zwp_input_method_v1_destroy(method);
        wl_registry_destroy(registry);
        wl_display_disconnect(display);
        return 1;
    }
    unlink(address.sun_path);
    const int listener = socket(AF_UNIX, SOCK_STREAM | SOCK_CLOEXEC | SOCK_NONBLOCK, 0);
    const mode_t prev_umask = umask(0077);
    const int bound = listener >= 0 ? bind(listener, (struct sockaddr *)&address, sizeof address) : -1;
    umask(prev_umask);
    if (listener < 0 || bound < 0 || listen(listener, 8) < 0) {
        perror("ambrosia-input: socket");
        if (bound == 0)
            unlink(address.sun_path);
        if (listener >= 0)
            close(listener);
        zwp_input_method_v1_destroy(method);
        wl_registry_destroy(registry);
        wl_display_disconnect(display);
        return 1;
    }
    chmod(address.sun_path, 0600);

    struct sigaction sa;
    memset(&sa, 0, sizeof sa);
    sa.sa_handler = on_stop_signal;
    sigaction(SIGTERM, &sa, NULL);
    sigaction(SIGINT, &sa, NULL);

    for (; !stop_requested;) {
        while (wl_display_dispatch_pending(display) > 0) { }
        bool need_flush = false;
        if (wl_display_flush(display) < 0) {
            if (errno != EAGAIN)
                break;
            need_flush = true;
        }

        if (asker >= 0 && complete) {
            if (length > 0 && text[0] == '\x01') {
                handle_control_request();
                if (wl_display_flush(display) < 0 && errno == EAGAIN)
                    need_flush = true;
            } else {
                const long long at = now();
                if (context && at >= ready_at()) {
                    LOG("commit to %p, serial %u, after %d rounds", (void *)context, serial, rounds);
                    flush_preedit();
                    zwp_input_method_context_v1_commit_string(context, serial, text);
                    if (wl_display_flush(display) < 0 && errno == EAGAIN)
                        need_flush = true;
                    answer("ok\n");
                } else if (at >= deadline) {
                    answer("no\n");
                }
            }
        } else if (asker >= 0 && now() >= deadline) {
            answer("no\n");
        }

        int timeout = -1;
        if (asker >= 0) {
            long long until = deadline;
            if (complete && length > 0 && text[0] == '\x01')
                until = now();
            else if (complete && context && ready_at() < until)
                until = ready_at();
            const long long left = until - now();
            timeout = left < 0 ? 0 : (int)left;
        }
        struct pollfd fds[3] = {
            { .fd = wl_display_get_fd(display), .events = (short)(POLLIN | (need_flush ? POLLOUT : 0)) },
            { .fd = listener, .events = POLLIN },
            { .fd = asker >= 0 && !complete ? asker : -1, .events = POLLIN },
        };
        if (poll(fds, 3, timeout) < 0) {
            if (errno == EINTR)
                continue;
            break;
        }
        if (stop_requested)
            break;

        if (fds[0].revents & (POLLERR | POLLHUP))
            break;
        if ((fds[0].revents & POLLIN) && wl_display_dispatch(display) < 0)
            break;

        if (fds[2].revents) {
            const ssize_t got = read(asker, text + length, sizeof text - 1 - length);
            if (got > 0) {
                length += (size_t)got;
            } else if (got < 0 && (errno == EAGAIN || errno == EWOULDBLOCK || errno == EINTR)) {
                // Wait for more bytes without blocking the Wayland loop.
            } else {
                // All of it has arrived (or the peer closed / errored).
                text[length] = '\0';
                complete = true;
                if (length == 0)
                    answer("no\n");
            }
            if (length >= sizeof text - 1) {
                length = trim_utf8_tail(text, length);
                text[length] = '\0';
                complete = true;
                if (length == 0)
                    answer("no\n");
            }
        }

        if (fds[1].revents & POLLIN) {
            const int fd = accept4(listener, NULL, NULL, SOCK_CLOEXEC | SOCK_NONBLOCK);
            if (fd >= 0 && asker >= 0) {
                (void)!write(fd, "no\n", 3);
                close(fd);
            } else if (fd >= 0) {
                LOG("asked, the field %s", context ? "active" : "not active");
                asker = fd;
                length = 0;
                complete = false;
                deadline = now() + GIVE_UP_MS;
            }
        }
    }
    answer("no\n");
    release_grab(false);
    close(listener);
    unlink(address.sun_path);
    if (context)
        zwp_input_method_context_v1_destroy(context);
    if (method)
        zwp_input_method_v1_destroy(method);
    wl_registry_destroy(registry);
    wl_display_disconnect(display);
    return 0;
}
