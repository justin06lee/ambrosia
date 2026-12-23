#!/usr/bin/env python3
"""Colors read off a picture of a Mac's screen, as sRGB. Run on the Mac.

    tools/tosrgb.py 1c1c1c 4691f8        each as sRGB (#1e1e1e, #429cff on the Mac these were read on)
    tools/tosrgb.py --back 808080        an sRGB color as that screen shows it
    tools/tosrgb.py --table              the grays, sixteen steps

`screencapture` writes the display's own values (the picture carries the
display's profile), not sRGB: a mid gray reads up to 11 of 255 darker and a
strong color less pure than what the app asked for. Everything of ours is
drawn as sRGB, so a color read off a capture is converted before it is
written down. A whole picture: sips -m "/System/Library/ColorSync/Profiles/sRGB Profile.icc" in.png --out out.png

The profile is taken from a capture (--capture FILE, or a 4 by 4 corner of
the screen taken now), a small picture of the colors is tagged with it and
ColorSync (sips) matches that to sRGB. Don't convert the glass's numbers:
its arithmetic is on the display's values (glass/MEASURE.md)."""
import os
import struct
import subprocess
import sys
import tempfile
import zlib

SRGB = "/System/Library/ColorSync/Profiles/sRGB Profile.icc"


def chunks(data):
    at = 8
    while at < len(data):
        size, kind = struct.unpack(">I4s", data[at:at + 8])
        yield kind, data[at + 8:at + 8 + size]
        at += 12 + size


def chunk(kind, body):
    return struct.pack(">I", len(body)) + kind + body + struct.pack(">I", zlib.crc32(kind + body) & 0xFFFFFFFF)


def profile(capture, folder):
    """The display's profile, out of a capture's iCCP chunk, as a file."""
    if not capture:
        capture = os.path.join(folder, "corner.png")
        subprocess.run(["screencapture", "-x", "-R", "0,0,4,4", capture], check=True)
    with open(capture, "rb") as fh:
        raw = fh.read()
    for kind, body in chunks(raw):
        if kind == b"iCCP":
            path = os.path.join(folder, "display.icc")
            with open(path, "wb") as out:
                out.write(zlib.decompress(body[body.index(b"\0") + 2:]))
            return path
    raise SystemExit("no profile in " + capture)


def picture(colors, icc):
    """Each color an 8 by 8 square in a row, tagged with a profile."""
    row = b"\0" + b"".join(bytes(c) * 8 for c in colors)
    with open(icc, "rb") as fh:
        icc_bytes = fh.read()
    return (b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", len(colors) * 8, 8, 8, 2, 0, 0, 0))
            + chunk(b"iCCP", b"profile\0\0" + zlib.compress(icc_bytes))
            + chunk(b"IDAT", zlib.compress(row * 8)) + chunk(b"IEND", b""))


def squares(path, count):
    """The colors back out of such a picture's first row."""
    with open(path, "rb") as fh:
        data = fh.read()
    packed = b""
    for kind, body in chunks(data):
        if kind == b"IHDR":
            width, _, _, color_type = struct.unpack(">IIBB", body[:10])
        if kind == b"IDAT":
            packed += body
    each = 3 if color_type == 2 else 4
    raw = zlib.decompress(packed)
    row = bytearray(raw[1:1 + width * each])
    if raw[0] == 1:  # Sub: each byte is over the one a pixel to its left
        for x in range(each, len(row)):
            row[x] = (row[x] + row[x - each]) & 255
    elif raw[0] not in (0, 2):
        raise SystemExit("a filter this doesn't read: %d" % raw[0])
    return [tuple(row[(k * 8 + 4) * each:(k * 8 + 4) * each + 3]) for k in range(count)]


def convert(colors, back=False, capture=None):
    with tempfile.TemporaryDirectory() as folder:
        display = profile(capture, folder)
        before, after = os.path.join(folder, "in.png"), os.path.join(folder, "out.png")
        with open(before, "wb") as fh:
            fh.write(picture(colors, SRGB if back else display))
        subprocess.run(["sips", "-m", display if back else SRGB, before, "--out", after], check=True, capture_output=True)
        return squares(after, len(colors))


def parse(text):
    text = text.lstrip("#")
    if len(text) != 6 or any(c not in "0123456789abcdefABCDEF" for c in text):
        raise SystemExit(f"invalid hex color: {text}")
    return tuple(int(text[i:i + 2], 16) for i in (0, 2, 4))


if __name__ == "__main__":
    args = sys.argv[1:]
    capture = None
    if "--capture" in args:
        at = args.index("--capture")
        if at + 1 >= len(args):
            raise SystemExit("tosrgb.py: --capture requires a file path")
        capture = args[at + 1]
        del args[at:at + 2]
    back = "--back" in args
    args = [a for a in args if a != "--back"]
    if not args:
        raise SystemExit(__doc__)
    if args == ["--table"]:
        grays = [(v, v, v) for v in range(0, 256, 17)]
        print(" ".join("%d>%d" % (a[0], b[0]) for a, b in zip(grays, convert(grays, back, capture))))
    else:
        colors = [parse(a) for a in args]
        for name, a, b in zip(args, colors, convert(colors, back, capture)):
            print("%s  %3d %3d %3d  ->  #%02x%02x%02x  %3d %3d %3d" % (name, *a, *b, *b))
