// ambrosia-input: the session's input method.
//
//   ambrosia-input              what KWin starts: waits to be handed text
//   ambrosia-input type TEXT    hands it TEXT; ends 0 once it is typed, 1 if
//                               nothing in front takes text, 2 if it isn't
//                               running
//
// KWin tells its input method whenever a text field has the keyboard
// (`activate`, with a context to write through) and when it loses it
// (`deactivate`). We keep the context and do nothing with it until text
// arrives over our socket ($XDG_RUNTIME_DIR/ambrosia-input); then it is
// committed, which puts it in at the insertion point of whatever app is in
// front, by the same road a Japanese or Chinese input method's text takes.
//
// The shell's picker has the keyboard while it is up, so the app's field is
// inactive at the moment a choice is made, and comes back after the picker
// closes, in two steps: KWin hands it the text focus at once (the app sends
// its state: `commit_state`), and the keyboard a little later (50 to 100 ms,
// seen on KWin 6.8), at which the app sends its state again. Qt drops text
// that arrives between the two, having no focused object to give it to, and
// nothing tells us. So a request waits for a field that has gone quiet: one
// that has sent its state twice since it became active and nothing for a
// moment, or nothing at all for a longer while (a field that was active all
// along, or an app that sends once). It gives up after a second and a half.
#define _GNU_SOURCE
#include <errno.h>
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

#include "input-method-v1.h"

// How long a field must have been quiet before we write to it: after its
// second round of state, or with no second round; what tells two rounds
// apart; and how long a request waits for a field at all.
enum { QUIET_MS = 40, LONG_QUIET_MS = 250, ROUND_MS = 25, GIVE_UP_MS = 1500 };

static struct zwp_input_method_v1 *method;
static uint32_t method_name;
static struct zwp_input_method_context_v1 *context;
static uint32_t serial;
static volatile sig_atomic_t stop_requested;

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

static void answer(const char *word)
{
    if (asker < 0)
        return;
    LOG("answer %.2s", word);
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

static void on_surrounding_text(void *data, struct zwp_input_method_context_v1 *c, const char *t, uint32_t cursor, uint32_t anchor)
{
    (void)data, (void)c, (void)cursor, (void)anchor;
    LOG("surrounding_text %zu bytes", t ? strlen(t) : 0);
}
static void on_reset(void *data, struct zwp_input_method_context_v1 *c)
{
    (void)data, (void)c;
    LOG("reset");
}
static void on_content_type(void *data, struct zwp_input_method_context_v1 *c, uint32_t hint, uint32_t purpose)
{
    (void)data, (void)c, (void)hint, (void)purpose;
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
    if (context && context != c)
        zwp_input_method_context_v1_destroy(context);
    context = c;
    serial = 0;
    rounds = 0;
    touched_at = now();
    LOG("activate %p", (void *)c);
    zwp_input_method_context_v1_add_listener(context, &context_listener, NULL);
}
static void on_deactivate(void *data, struct zwp_input_method_v1 *m, struct zwp_input_method_context_v1 *c)
{
    (void)data, (void)m;
    if (!c)
        return;
    LOG("deactivate %p", (void *)c);
    if (c == context)
        context = NULL;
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

static int type(int count, char **words)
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
    char reply[8] = "";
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

int main(int argc, char **argv)
{
    signal(SIGPIPE, SIG_IGN);
    if (argc >= 3 && strcmp(argv[1], "type") == 0)
        return type(argc - 2, argv + 2);
    if (argc > 1) {
        fputs("usage: ambrosia-input | ambrosia-input type TEXT\n", stderr);
        return 2;
    }

    debug = getenv("AMBROSIA_INPUT_DEBUG") != NULL;
    // WAYLAND_SOCKET, from KWin, is the connection that may be the input method.
    struct wl_display *display = wl_display_connect(NULL);
    if (!display) {
        fputs("ambrosia-input: no Wayland display\n", stderr);
        return 1;
    }
    struct wl_registry *registry = wl_display_get_registry(display);
    if (!registry) {
        fputs("ambrosia-input: no Wayland registry\n", stderr);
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
    if (listener < 0 || bound < 0 || listen(listener, 4) < 0) {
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

        if (asker >= 0) {
            const long long at = now();
            if (complete && context && at >= ready_at()) {
                LOG("commit to %p, serial %u, after %d rounds", (void *)context, serial, rounds);
                zwp_input_method_context_v1_commit_string(context, serial, text);
                if (wl_display_flush(display) < 0 && errno == EAGAIN)
                    need_flush = true;
                answer("ok\n");
            } else if (at >= deadline) {
                answer("no\n");
            }
        }

        int timeout = -1;
        if (asker >= 0) {
            long long until = deadline;
            if (complete && context && ready_at() < until)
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
                // One at a time: the picker makes one choice.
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
