#!/usr/bin/env python3
"""Capture a real Neovim screen via `nvim --embed` + ext_linegrid (no tmux needed).

Usage: capture_embed.py <workdir> <scene.lua> <file> <cols> <rows> <variant> <done_file> <out.ansi>
"""
import os
import select
import struct
import subprocess
import sys
import time
from pathlib import Path


# --- minimal stdlib msgpack (RFC complete for Neovim RPC) ---

def pack(obj):
    if obj is None:
        return b"\xc0"
    if isinstance(obj, bool):
        return b"\xc3" if obj else b"\xc2"
    if isinstance(obj, int):
        if 0 <= obj <= 0x7F:
            return bytes([obj])
        if -32 <= obj < 0:
            return struct.pack("b", obj)
        if 0 <= obj <= 0xFF:
            return b"\xcc" + struct.pack(">B", obj)
        if 0 <= obj <= 0xFFFF:
            return b"\xcd" + struct.pack(">H", obj)
        if 0 <= obj <= 0xFFFFFFFF:
            return b"\xce" + struct.pack(">I", obj)
        return b"\xd3" + struct.pack(">q", obj)
    if isinstance(obj, str):
        b = obj.encode("utf-8")
        n = len(b)
        if n <= 31:
            return bytes([0xA0 | n]) + b
        if n <= 0xFF:
            return b"\xd9" + struct.pack(">B", n) + b
        return b"\xda" + struct.pack(">H", n) + b
    if isinstance(obj, (list, tuple)):
        n = len(obj)
        head = bytes([0x90 | n]) if n <= 15 else b"\xdc" + struct.pack(">H", n)
        return head + b"".join(pack(x) for x in obj)
    if isinstance(obj, dict):
        n = len(obj)
        head = bytes([0x80 | n]) if n <= 15 else b"\xde" + struct.pack(">H", n)
        return head + b"".join(pack(k) + pack(v) for k, v in obj.items())
    raise TypeError(f"unsupported type: {type(obj)}")


class Unpacker:
    def __init__(self):
        self.buf = bytearray()

    def feed(self, data):
        self.buf.extend(data)

    def _decode(self, pos):
        buf = self.buf
        if pos >= len(buf):
            raise BufferError
        b = buf[pos]
        pos += 1

        if b <= 0x7F:
            return b, pos
        if b >= 0xE0:
            return b - 256, pos
        if 0xA0 <= b <= 0xBF:
            n = b & 0x1F
            if pos + n > len(buf):
                raise BufferError
            return buf[pos:pos + n].decode("utf-8", "replace"), pos + n
        if 0x90 <= b <= 0x9F:
            return self._array(b & 0x0F, pos)
        if 0x80 <= b <= 0x8F:
            return self._map(b & 0x0F, pos)
        if b == 0xC0:
            return None, pos
        if b == 0xC2:
            return False, pos
        if b == 0xC3:
            return True, pos
        if b in (0xC4, 0xC5, 0xC6):
            fmt = {0xC4: ">B", 0xC5: ">H", 0xC6: ">I"}[b]
            sz = struct.calcsize(fmt)
            if pos + sz > len(buf):
                raise BufferError
            n = struct.unpack_from(fmt, buf, pos)[0]
            pos += sz
            if pos + n > len(buf):
                raise BufferError
            return bytes(buf[pos:pos + n]), pos + n
        if b in (0xC7, 0xC8, 0xC9):
            fmt = {0xC7: ">B", 0xC8: ">H", 0xC9: ">I"}[b]
            sz = struct.calcsize(fmt)
            if pos + sz > len(buf):
                raise BufferError
            n = struct.unpack_from(fmt, buf, pos)[0]
            pos += sz
            if pos + 1 + n > len(buf):
                raise BufferError
            return ("ext", buf[pos], bytes(buf[pos + 1:pos + 1 + n])), pos + 1 + n
        if b in (0xCA, 0xCB, 0xCC, 0xCD, 0xCE, 0xCF, 0xD0, 0xD1, 0xD2, 0xD3):
            fmt = {
                0xCA: ">f", 0xCB: ">d",
                0xCC: ">B", 0xCD: ">H", 0xCE: ">I", 0xCF: ">Q",
                0xD0: ">b", 0xD1: ">h", 0xD2: ">i", 0xD3: ">q",
            }[b]
            sz = struct.calcsize(fmt)
            if pos + sz > len(buf):
                raise BufferError
            return struct.unpack_from(fmt, buf, pos)[0], pos + sz
        if b in (0xD4, 0xD5, 0xD6, 0xD7, 0xD8):
            n = {0xD4: 1, 0xD5: 2, 0xD6: 4, 0xD7: 8, 0xD8: 16}[b]
            if pos + 1 + n > len(buf):
                raise BufferError
            return ("ext", buf[pos], bytes(buf[pos + 1:pos + 1 + n])), pos + 1 + n
        if b in (0xD9, 0xDA, 0xDB):
            fmt = {0xD9: ">B", 0xDA: ">H", 0xDB: ">I"}[b]
            sz = struct.calcsize(fmt)
            if pos + sz > len(buf):
                raise BufferError
            n = struct.unpack_from(fmt, buf, pos)[0]
            pos += sz
            if pos + n > len(buf):
                raise BufferError
            return buf[pos:pos + n].decode("utf-8", "replace"), pos + n
        if b in (0xDC, 0xDD):
            fmt = ">H" if b == 0xDC else ">I"
            sz = struct.calcsize(fmt)
            if pos + sz > len(buf):
                raise BufferError
            n = struct.unpack_from(fmt, buf, pos)[0]
            return self._array(n, pos + sz)
        if b in (0xDE, 0xDF):
            fmt = ">H" if b == 0xDE else ">I"
            sz = struct.calcsize(fmt)
            if pos + sz > len(buf):
                raise BufferError
            n = struct.unpack_from(fmt, buf, pos)[0]
            return self._map(n, pos + sz)
        raise ValueError(f"unknown msgpack tag: {b:#x}")

    def _array(self, n, pos):
        out = []
        for _ in range(n):
            v, pos = self._decode(pos)
            out.append(v)
        return out, pos

    def _map(self, n, pos):
        out = {}
        for _ in range(n):
            k, pos = self._decode(pos)
            v, pos = self._decode(pos)
            out[k] = v
        return out, pos

    def read_all(self):
        msgs = []
        pos = 0
        while pos < len(self.buf):
            try:
                val, pos = self._decode(pos)
                msgs.append(val)
            except BufferError:
                break
        if pos:
            del self.buf[:pos]
        return msgs


def rgb_sgr(code, val):
    return f"{code};2;{(val >> 16) & 255};{(val >> 8) & 255};{val & 255}"


def attr_to_sgr(attr, defaults):
    parts = ["0"]
    fg = attr.get("foreground", defaults[0])
    bg = attr.get("background", defaults[1])
    sp = attr.get("special")
    if fg is not None and fg >= 0:
        parts.append(rgb_sgr(38, fg))
    if bg is not None and bg >= 0:
        parts.append(rgb_sgr(48, bg))
    if sp is not None and sp >= 0:
        parts.append(rgb_sgr(58, sp))
    if attr.get("bold"):
        parts.append("1")
    if attr.get("italic"):
        parts.append("3")
    if attr.get("undercurl"):
        parts.append("4:3")
    elif attr.get("underdouble"):
        parts.append("4:2")
    elif attr.get("underdotted"):
        parts.append("4:4")
    elif attr.get("underdashed"):
        parts.append("4:5")
    elif attr.get("underline"):
        parts.append("4")
    if attr.get("reverse"):
        parts.append("7")
    if attr.get("strikethrough"):
        parts.append("9")
    return "\x1b[" + ";".join(parts) + "m"


def main():
    workdir, scene, target, cols, rows, variant, done_file, out_path = sys.argv[1:]
    cols, rows = int(cols), int(rows)

    env = os.environ.copy()
    env.update({
        "COLORTERM": "truecolor",
        "TERM": "xterm-256color",
        "SHOT_VARIANT": variant,
        "SHOT_DONE": done_file,
    })

    proc = subprocess.Popen(
        ["nvim", "--embed", "-i", "NONE", "-c", f"luafile {scene}", target],
        cwd=workdir,
        env=env,
        stdin=subprocess.PIPE,
        stdout=subprocess.PIPE,
        stderr=subprocess.DEVNULL,
    )

    grid = [[(" ", 0) for _ in range(cols)] for _ in range(rows)]
    hl_attrs = {0: {}}
    defaults = [None, None, None]
    cursor = [0, 0]  # (col, row)

    proc.stdin.write(pack([0, 1, "nvim_ui_attach", [cols, rows, {"ext_linegrid": True}]]))
    proc.stdin.flush()

    unpacker = Unpacker()
    deadline = time.monotonic() + 20.0
    done_seen_at = None

    def handle_redraw(events):
        nonlocal grid, cols, rows
        for ev in events:
            name = ev[0]
            for args in ev[1:]:
                if name == "default_colors_set":
                    defaults[0], defaults[1], defaults[2] = args[0], args[1], args[2]
                elif name == "hl_attr_define":
                    hl_attrs[args[0]] = args[1] if isinstance(args[1], dict) else {}
                elif name == "grid_resize":
                    _, w, h = args
                    cols, rows = w, h
                    grid = [[(" ", 0) for _ in range(cols)] for _ in range(rows)]
                elif name == "grid_clear":
                    grid = [[(" ", 0) for _ in range(cols)] for _ in range(rows)]
                elif name == "grid_line":
                    _, row, col, cells, _ = args
                    if 0 <= row < len(grid):
                        c = col
                        cur_hl = 0
                        for cell in cells:
                            text = cell[0]
                            if len(cell) >= 2:
                                cur_hl = cell[1]
                            rep = cell[2] if len(cell) >= 3 else 1
                            for _ in range(rep):
                                if 0 <= c < len(grid[row]):
                                    grid[row][c] = (text, cur_hl)
                                c += 1
                elif name == "grid_scroll":
                    _, top, bot, left, right, rdelta, _ = args
                    if rdelta > 0:
                        for r in range(top, bot - rdelta):
                            grid[r][left:right] = grid[r + rdelta][left:right]
                    elif rdelta < 0:
                        for r in range(bot - 1, top - rdelta - 1, -1):
                            grid[r][left:right] = grid[r + rdelta][left:right]
                elif name == "grid_cursor_goto":
                    _, row, col = args
                    cursor[0], cursor[1] = col, row

    fd = proc.stdout.fileno()
    try:
        while time.monotonic() < deadline:
            ready, _, _ = select.select([fd], [], [], 0.05)
            if ready:
                chunk = os.read(fd, 65536)
                if not chunk:
                    break
                unpacker.feed(chunk)
                for msg in unpacker.read_all():
                    if isinstance(msg, list) and len(msg) >= 3 and msg[0] == 2 and msg[1] == "redraw":
                        handle_redraw(msg[2])
            if os.path.exists(done_file):
                if done_seen_at is None:
                    done_seen_at = time.monotonic()
                elif time.monotonic() - done_seen_at > 0.25:
                    break
    finally:
        try:
            proc.stdin.write(pack([0, 2, "nvim_command", ["qa!"]]))
            proc.stdin.flush()
            proc.wait(timeout=2)
        except Exception:
            proc.kill()

    if done_seen_at is None:
        sys.stderr.write("scene never became ready (no diagnostics from ts_ls?)\n")
        sys.exit(1)

    lines = []
    for row in grid:
        out = []
        last_hl = None
        for ch, hl_id in row:
            if ch == "":
                continue
            if hl_id != last_hl:
                out.append(attr_to_sgr(hl_attrs.get(hl_id, {}), defaults))
                last_hl = hl_id
            out.append(ch)
        out.append("\x1b[0m")
        lines.append("".join(out))

    Path(out_path).write_text("\n".join(lines) + "\n", encoding="utf-8")
    Path(out_path + ".cursor").write_text(f"{cursor[0]} {cursor[1]}\n", encoding="utf-8")


if __name__ == "__main__":
    main()
