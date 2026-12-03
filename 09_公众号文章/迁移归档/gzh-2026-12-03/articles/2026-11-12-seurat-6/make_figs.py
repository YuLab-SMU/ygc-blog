#!/usr/bin/env python3
"""Generate the SVG figures for the Seurat 6.0 article."""

import random
from pathlib import Path

BG = "#F7F4EE"
TEAL = "#2B6777"
ORANGE = "#E07B39"
DARK = "#1F2A33"
LIGHT = "#6B7A85"
PANEL = "#FFFFFF"
BORDER = "#D8D2C6"
HL = "#FFF3E6"

FONT = "Noto Sans CJK SC, Noto Sans CJK SC Regular, sans-serif"
OUT = Path(__file__).parent / "assets" / "seurat-6"


def head(w, h):
    return (
        f'<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}" '
        f'viewBox="0 0 {w} {h}">\n'
        f'<rect width="{w}" height="{h}" fill="{BG}"/>\n'
    )


def text(x, y, s, size=22, fill=DARK, weight="normal", anchor="start", opacity=1.0):
    return (
        f'<text x="{x}" y="{y}" font-family="{FONT}" font-size="{size}" '
        f'fill="{fill}" font-weight="{weight}" text-anchor="{anchor}" '
        f'opacity="{opacity}">{s}</text>\n'
    )


def cover():
    """2.35:1 头图，和公众号封面同比例。"""
    w, h = 1600, 681
    s = head(w, h)
    rnd = random.Random(20261112)

    landmarks = {(2, 3), (6, 1), (4, 6), (8, 5)}
    x0, y0, step = 900, 100, 42
    for col in range(13):
        for row in range(11):
            cx = x0 + col * step + rnd.uniform(-4, 4)
            cy = y0 + row * step + rnd.uniform(-4, 4)
            if (col, row) in landmarks:
                continue
            if rnd.random() < 0.18:
                continue
            r = rnd.choice([3, 3.5, 4, 4.5])
            s += (
                f'<circle cx="{cx:.1f}" cy="{cy:.1f}" r="{r}" fill="{TEAL}" '
                f'opacity="{rnd.uniform(0.12, 0.35):.2f}"/>\n'
            )
    for col, row in landmarks:
        cx = x0 + col * step
        cy = y0 + row * step
        for rr, op in ((36, 0.10), (25, 0.16), (15, 0.24)):
            s += f'<circle cx="{cx}" cy="{cy}" r="{rr}" fill="{ORANGE}" opacity="{op}"/>\n'
        s += f'<rect x="{cx-7}" y="{cy-7}" width="14" height="14" rx="2" fill="{ORANGE}"/>\n'

    s += f'<rect x="110" y="214" width="8" height="168" fill="{TEAL}"/>\n'
    s += text(150, 330, "Seurat 6.0", 104, DARK, "bold")
    s += text(156, 420, "一个新方法，一堆旧账", 42, LIGHT)
    s += text(156, 612, "2026-11 · YGC", 26, LIGHT)
    s += "</svg>\n"
    return s


def timeline():
    """Bar chart: months between consecutive releases."""
    w, h = 1600, 900
    s = head(w, h)
    s += text(80, 110, "两次发布之间隔了多久", 40, DARK, "bold")
    s += text(80, 160, "版本间隔（月）。最后一条只有五周。", 24, LIGHT)

    rows = [
        ("5.0 → 5.3", 18, "18 个月"),
        ("5.3 → 5.4", 8, "8 个月"),
        ("5.4 → 5.5", 4, "4 个月"),
        ("5.5 → 5.6", 6, "6 个月"),
        ("5.6 → 6.0", 1.2, "5 周"),
    ]
    left, right = 340, 1330
    scale = (right - left) / 18.0
    y = 270
    for label, months, note in rows:
        colour = ORANGE if label.startswith("5.6") else TEAL
        s += text(left - 30, y + 44, label, 28, DARK, anchor="end")
        bw = max(months * scale, 12)
        s += (
            f'<rect x="{left}" y="{y}" width="{bw:.1f}" height="64" rx="4" '
            f'fill="{colour}" opacity="{1 if colour == ORANGE else 0.85}"/>\n'
        )
        s += text(left + bw + 20, y + 44, note, 26, colour if colour == ORANGE else LIGHT,
                  "bold" if colour == ORANGE else "normal")
        y += 104

    s += f'<line x1="{left}" y1="240" x2="{left}" y2="{y-40}" stroke="{BORDER}" stroke-width="2"/>\n'
    s += text(80, 800, "对象模型没动：SeuratObject 仍是 5.4.0（2026-04）。", 24, LIGHT)
    s += text(80, 840, "数据来源：CRAN 与 GitHub release 日期。", 20, LIGHT, opacity=0.8)
    s += "</svg>\n"
    return s


def threads():
    w, h = 1600, 900
    s = head(w, h)
    s += text(80, 110, "线程一开，结果就不是同一个了", 40, DARK, "bold")
    s += text(80, 160, "官方原话：会影响 UMAP 布局、单个 cluster 的归属，甚至 cluster 的个数。", 24, LIGHT)

    rnd = random.Random(42)
    centres = [(0, 0), (90, -50), (-80, 60), (60, 80), (-60, -70), (120, 40),
               (-120, -10), (10, -110), (-10, 130)]
    colours = [TEAL, ORANGE, "#7A9E7E", "#8C6BB1", "#4F8A8B", "#C08A3E",
               "#5B7DB1", "#B05B7A", "#6E8B3D"]

    panels = [
        (90, "8 核机器", "setThreads() 默认 4 线程", "9 个 cluster", 8),
        (850, "64 核服务器", "setThreads() 默认 32 线程", "10 个 cluster", 9),
    ]
    for px, title, sub, badge, nclust in panels:
        cid = f"clip{px}"
        s += f'<clipPath id="{cid}"><rect x="{px+8}" y="338" width="644" height="322" rx="8"/></clipPath>\n'
        s += f'<rect x="{px}" y="230" width="660" height="440" rx="10" fill="{PANEL}" stroke="{BORDER}" stroke-width="2"/>\n'
        s += text(px + 30, 285, title, 28, DARK, "bold")
        s += text(px + 30, 320, sub, 21, LIGHT)
        # point cloud
        cx0, cy0 = px + 330, 495
        s += f'<g clip-path="url(#{cid})">\n'
        rnd2 = random.Random(7 if nclust == 9 else 11)
        for i in range(nclust):
            cx, cy = centres[i]
            col = colours[i]
            for _ in range(46):
                dx = rnd2.gauss(0, 26)
                dy = rnd2.gauss(0, 26)
                s += (
                    f'<circle cx="{cx0 + cx + dx:.1f}" cy="{cy0 + cy + dy:.1f}" r="3.4" '
                    f'fill="{col}" opacity="0.45"/>\n'
                )
            s += (
                f'<text x="{cx0 + cx:.1f}" y="{cy0 + cy + 5:.1f}" font-family="{FONT}" '
                f'font-size="20" fill="{DARK}" text-anchor="middle" font-weight="bold">{i+1}</text>\n'
            )
        s += '</g>\n'
        s += f'<rect x="{px + 470}" y="600" width="160" height="46" rx="6" fill="{HL}" stroke="{ORANGE}" stroke-width="2"/>\n'
        s += text(px + 545, 631, badge, 22, ORANGE, "bold", anchor="middle")

    s += text(80, 760, "同一份代码、同一个 seed，换一台机器就可能换一个答案。", 26, DARK)
    s += text(80, 800, "示意图，不是实测；差异的来源是浮点精度和随机数的生成顺序。", 20, LIGHT)
    s += "</svg>\n"
    return s


def scslide():
    w, h = 1600, 900
    s = head(w, h)
    s += text(80, 110, "scSLIDE：把每个样本变成一张密度地图", 40, DARK, "bold")
    s += text(80, 160, "分析单位从细胞换成样本，细胞只用来估计密度。", 24, LIGHT)

    boxes = [
        ("细胞 × 样本", "78+10 个 donor，五十万细胞"),
        ("5,000 个 landmark", "leverage score 挑出来"),
        ("连到最近的 landmark", "类型 embedding + 疾病 embedding"),
        ("landmark × sample", "每个样本的细胞密度"),
    ]
    bw, gap, by, bh = 320, 60, 300, 230
    rnd = random.Random(3)
    for i, (title, sub) in enumerate(boxes):
        bx = 80 + i * (bw + gap)
        s += f'<rect x="{bx}" y="{by}" width="{bw}" height="{bh}" rx="8" fill="{PANEL}" stroke="{BORDER}" stroke-width="2"/>\n'
        s += text(bx + 22, by + 42, title, 24, DARK, "bold")
        s += text(bx + 22, by + 74, sub, 17, LIGHT)

    # glyph 1: cells
    bx = 80
    for _ in range(80):
        s += (
            f'<circle cx="{bx + 30 + rnd.uniform(0, 260):.1f}" cy="{by + 110 + rnd.uniform(0, 90):.1f}" '
            f'r="2.6" fill="{TEAL}" opacity="0.35"/>\n'
        )
    # glyph 2: landmarks
    for r in range(4):
        for c in range(6):
            s += (
                f'<rect x="{80 + (bw + gap) + 40 + c * 40}" y="{by + 115 + r * 26}" width="12" height="12" '
                f'rx="2" fill="{ORANGE}" opacity="{0.45 + 0.1 * r}"/>\n'
            )
    # glyph 3: two embedding bars
    gx = 80 + 2 * (bw + gap) + 30
    s += f'<rect x="{gx}" y="{by + 115}" width="250" height="26" rx="4" fill="{TEAL}" opacity="0.75"/>\n'
    s += f'<rect x="{gx}" y="{by + 155}" width="250" height="26" rx="4" fill="{ORANGE}" opacity="0.75"/>\n'
    s += text(gx, by + 200, "类型 50% + 疾病 50%", 17, LIGHT)
    # glyph 4: heat matrix
    mx = 80 + 3 * (bw + gap) + 30
    for r in range(5):
        for c in range(8):
            op = 0.08 + abs((r * 3 + c * 5) % 7) / 10.0
            s += (
                f'<rect x="{mx + c * 28}" y="{by + 108 + r * 22}" width="24" height="18" rx="2" '
                f'fill="{TEAL}" opacity="{min(op, 0.85):.2f}"/>\n'
            )

    for i in range(3):
        ax = 80 + (i + 1) * bw + i * gap + 12
        s += (
            f'<line x1="{ax}" y1="{by + bh/2}" x2="{ax + 34}" y2="{by + bh/2}" '
            f'stroke="{LIGHT}" stroke-width="3"/>\n'
            f'<polygon points="{ax+34},{by+bh/2} {ax+24},{by+bh/2-8} {ax+24},{by+bh/2+8}" fill="{LIGHT}"/>\n'
        )

    # output bar
    s += f'<rect x="80" y="620" width="1460" height="120" rx="8" fill="{HL}" stroke="{ORANGE}" stroke-width="2"/>\n'
    s += text(110, 672, "样本层 diffusion map", 26, DARK, "bold")
    s += text(110, 712, "样本聚类　·　伪时间轨迹　·　沿轨迹的差异表达（负二项回归，glmGamPoi）", 21, LIGHT)
    s += text(80, 810, "方法：Jiang et al., Cell 2027。2025-12-09 投稿，2026-10-09 接收。四个系统：COVID、AD 双队列、斑马鱼胚胎、CRISPR 敲除图谱。", 20, LIGHT)
    s += "</svg>\n"
    return s


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    for name, fn in [("cover", cover), ("timeline", timeline),
                     ("threads", threads), ("scslide", scslide)]:
        (OUT / f"{name}.svg").write_text(fn(), encoding="utf-8")
        print("wrote", OUT / f"{name}.svg")


if __name__ == "__main__":
    main()