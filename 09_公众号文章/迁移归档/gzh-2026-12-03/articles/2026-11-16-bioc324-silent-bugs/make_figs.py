#!/usr/bin/env python3
"""Figures for the Bioc 3.24 silent-bugs article."""

from pathlib import Path

BG = "#F7F4EE"
TEAL = "#2B6777"
ORANGE = "#E07B39"
DARK = "#1F2A33"
LIGHT = "#6B7A85"
PANEL = "#FFFFFF"
BORDER = "#D8D2C6"
HL = "#FFF3E6"
GREY = "#B8B2A6"

FONT = "Noto Sans CJK SC, Noto Sans CJK SC Regular, sans-serif"
OUT = Path(__file__).parent / "assets" / "bioc324-silent-bugs"


def head(w, h):
    return (
        f'<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}" '
        f'viewBox="0 0 {w} {h}">\n'
        f'<rect width="{w}" height="{h}" fill="{BG}"/>\n'
    )


def text(x, y, s, size=22, fill=DARK, weight="normal", anchor="start", opacity=1):
    return (
        f'<text x="{x}" y="{y}" font-family="{FONT}" font-size="{size}" '
        f'fill="{fill}" font-weight="{weight}" text-anchor="{anchor}" opacity="{opacity}">{s}</text>\n'
    )


def cover():
    w, h = 1600, 681
    s = head(w, h)
    # a table full of small marks, one cell quietly different
    x0, y0, cw, ch = 940, 120, 46, 36
    rows = [["1"] * 12 for _ in range(9)]
    for r, row in enumerate(rows):
        for c, val in enumerate(row):
            x = x0 + c * (cw + 8)
            y = y0 + r * (ch + 8)
            s += (f'<rect x="{x}" y="{y}" width="{cw}" height="{ch}" rx="3" '
                  f'fill="{PANEL}" stroke="{BORDER}" stroke-width="1.5"/>\n')
            op = 0.18 if (r + c) % 3 else 0.30
            s += f'<circle cx="{x + cw/2}" cy="{y + ch/2}" r="4" fill="{TEAL}" opacity="{op}"/>\n'
    # the one wrong number that nobody checks
    bad_r, bad_c = 4, 7
    bx, by = x0 + bad_c * (cw + 8), y0 + bad_r * (ch + 8)
    s += (f'<rect x="{bx}" y="{by}" width="{cw}" height="{ch}" rx="3" '
          f'fill="{HL}" stroke="{ORANGE}" stroke-width="2.5"/>\n')
    s += text(bx + cw / 2, by + ch / 2 + 7, "?", 20, ORANGE, "bold", anchor="middle")

    s += f'<rect x="110" y="205" width="8" height="200" fill="{ORANGE}"/>\n'
    s += text(150, 300, "不报错的 bug", 88, DARK, "bold")
    s += text(152, 372, "Bioc 3.24 发版前，翻了几个包的 NEWS", 32, LIGHT)
    s += text(152, 590, "2026-11 · YGC", 24, LIGHT)
    s += "</svg>\n"
    return s


def permutation():
    w, h = 1600, 900
    s = head(w, h)
    s += text(80, 104, "p 值是怎么少掉一半的", 40, DARK, "bold")
    s += text(80, 150, "示意：1000 次置换，600 次与观测同号，其中 120 次超过观测的 ES。", 23, LIGHT)

    # left: the permutation pool
    s += text(80, 236, "置换池", 24, LIGHT, "bold")
    bx, by, bw = 80, 260, 620
    s += f'<rect x="{bx}" y="{by}" width="{bw * 0.6:.1f}" height="70" fill="{TEAL}" opacity="0.8"/>\n'
    s += f'<rect x="{bx + bw * 0.6:.1f}" y="{by}" width="{bw * 0.4:.1f}" height="70" fill="{GREY}" opacity="0.7"/>\n'
    s += text(bx + bw * 0.3, by + 45, "同号 600", 24, "#FFFFFF", "bold", anchor="middle")
    s += text(bx + bw * 0.8, by + 45, "反号 400", 24, DARK, "bold", anchor="middle")

    s += f'<rect x="{bx}" y="{by + 96}" width="{bw * 0.12:.1f}" height="70" fill="{ORANGE}" opacity="0.9"/>\n'
    s += text(bx + bw * 0.12 + 18, by + 141, "其中超过观测 120", 22, ORANGE, "bold")

    # right: two results
    s += text(800, 232, "两种算出来的 p", 24, LIGHT, "bold")
    bars = [
        ("正确：120 / 600", 0.20, TEAL, "分母只数同号"),
        ("报出：120 / 1000", 0.12, ORANGE, "分母数了全部"),
    ]
    left, right = 800, 1400
    scale = (right - left) / 0.25
    y = 320
    for label, val, col, note in bars:
        s += text(left, y - 14, label, 24, DARK, "bold")
        s += f'<rect x="{left}" y="{y}" width="{val * scale:.1f}" height="64" rx="4" fill="{col}"/>\n'
        s += text(left + val * scale + 20, y + 44, f"{val:.2f}", 34, col, "bold")
        s += text(left + val * scale + 20, y + 76, note, 19, LIGHT)
        y += 150

    s += f'<rect x="80" y="640" width="1440" height="150" rx="8" fill="{PANEL}" stroke="{BORDER}" stroke-width="2"/>\n'
    s += text(110, 670, "后果", 24, ORANGE, "bold")
    s += text(110, 712, "p 值大约减半，并在 0.5 附近封顶；0.05 水平上的零假设假阳性率翻了一倍。", 23, DARK)
    s += text(110, 746, "测试当时全过，因为只验了「显著条目数不为零」。", 21, LIGHT)

    s += text(80, 840, "数字为说明用的示意值，比例取自 enrichit 0.2.6 的 issue #3 与修复说明。", 19, LIGHT)
    s += "</svg>\n"
    return s


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    for name, fn in [("cover", cover), ("permutation", permutation)]:
        (OUT / f"{name}.svg").write_text(fn(), encoding="utf-8")
        print("wrote", OUT / f"{name}.svg")


if __name__ == "__main__":
    main()