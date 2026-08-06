"""生成应用图标 res/mipmap/ic_launcher.png（纯标准库，无第三方依赖）。

图案：蓝色圆形背景 + 白色测量标注符号（斜向连线 + 两端短横线）。
2x 超采样抗锯齿后缩放到 192x192。
"""
import math
import struct
import zlib
import os

SIZE = 192
SS = 2  # 超采样倍数
W = H = SIZE * SS

BG = (0x1E, 0x88, 0xE5, 255)  # 蓝色 #1E88E5
FG = (255, 255, 255, 255)     # 白色


def seg_dist(px, py, x1, y1, x2, y2):
    vx, vy = x2 - x1, y2 - y1
    wx, wy = px - x1, py - y1
    l2 = vx * vx + vy * vy
    t = max(0.0, min(1.0, (wx * vx + wy * vy) / l2))
    return math.hypot(wx - t * vx, wy - t * vy)


def on_mark(px, py, w, h):
    """白色测量标注：主斜线 + 两端短横线。"""
    if seg_dist(px, py, 0.25 * w, 0.25 * h, 0.75 * w, 0.75 * h) < 0.035 * w:
        return True
    for ex, ey in ((0.25, 0.25), (0.75, 0.75)):
        if seg_dist(px, py, ex * w, (ey - 0.10) * h, ex * w, (ey + 0.10) * h) < 0.022 * w:
            return True
    return False


def render_hi():
    rows = []
    cx = cy = W / 2.0
    r_bg = W * 0.465
    for y in range(H):
        row = []
        for x in range(W):
            px, py = x + 0.5, y + 0.5
            if math.hypot(px - cx, py - cy) > r_bg:
                row.append((0, 0, 0, 0))
            elif on_mark(px, py, W, H):
                row.append(FG)
            else:
                row.append(BG)
        rows.append(row)
    return rows


def downsample(rows):
    out = []
    for y in range(0, H, SS):
        row = []
        for x in range(0, W, SS):
            r = g = b = a = 0
            for dy in range(SS):
                for dx in range(SS):
                    pr, pg, pb, pa = rows[y + dy][x + dx]
                    r += pr * pa
                    g += pg * pa
                    b += pb * pa
                    a += pa
            n = SS * SS
            if a == 0:
                row.append((0, 0, 0, 0))
            else:
                row.append((r // a, g // a, b // a, a // n))
        out.append(row)
    return out


def png_encode(rows):
    raw = b"".join(b"\x00" + bytes(px for p in row for px in p) for row in rows)
    ihdr = struct.pack(">IIBBBBB", SIZE, SIZE, 8, 6, 0, 0, 0)

    def chunk(tag, data):
        return struct.pack(">I", len(data)) + tag + data + struct.pack(
            ">I", zlib.crc32(tag + data) & 0xFFFFFFFF)

    return (b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", ihdr)
            + chunk(b"IDAT", zlib.compress(raw, 9)) + chunk(b"IEND", b""))


def main():
    out_path = os.path.join(os.path.dirname(os.path.abspath(__file__)),
                            "..", "res", "mipmap", "ic_launcher.png")
    os.makedirs(os.path.dirname(out_path), exist_ok=True)
    data = png_encode(downsample(render_hi()))
    with open(out_path, "wb") as f:
        f.write(data)
    print("wrote", os.path.normpath(out_path), len(data), "bytes")


if __name__ == "__main__":
    main()
