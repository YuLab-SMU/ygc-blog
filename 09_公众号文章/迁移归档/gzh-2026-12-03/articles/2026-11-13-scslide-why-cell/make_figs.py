#!/usr/bin/env python3
"""Figures for the scSLIDE-why-Cell long article. Same visual language as make_figs.py."""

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
OUT = Path(__file__).parent / "assets" / "scslide-cell"


def head(w, h):
    return (
        f'<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}" '
        f'viewBox="0 0 {w} {h}">\n'
        f'<rect width="{w}" height="{h}" fill="{BG}"/>\n'
    )


def text(x, y, s, size=22, fill=DARK, weight="normal", anchor="start"):
    return (
        f'<text x="{x}" y="{y}" font-family="{FONT}" font-size="{size}" '
        f'fill="{fill}" font-weight="{weight}" text-anchor="{anchor}">{s}</text>\n'
    )


def parts():
    """Left: 6 borrowed parts. Right: what is actually new."""
    w, h = 1600, 900
    s = head(w, h)
    s += text(80, 110, "零件全是现成的，换的是装配图", 40, DARK, "bold")
    s += text(80, 160, "scSLIDE 的六个组件，每一个都能找到出处。", 24, LIGHT)

    rows = [
        ("landmark 细胞", "leverage score 抽样", "scLKME (Yi and Stanley 2023)"),
        ("类型向 embedding", "参考映射 / 整合", "Azimuth, Seurat 自家"),
        ("疾病向 embedding", "CPLS 监督降维", "Wold 1986 的 PLS"),
        ("两个空间合并", "固定权重 0.5 + 0.5", "WNN, Hao 2021 Cell"),
        ("样本层降维", "diffusion map", "Haghverdi 2015；destiny 包"),
        ("密度归一化", "卡方残差", "列联表的教科书做法"),
    ]
    y = 230
    for name, what, src in rows:
        s += f'<rect x="80" y="{y}" width="900" height="76" rx="8" fill="{PANEL}" stroke="{BORDER}" stroke-width="2"/>\n'
        s += text(110, y + 34, name, 24, DARK, "bold")
        s += text(110, y + 62, what, 20, LIGHT)
        s += text(560, y + 48, src, 20, TEAL)
        y += 92

    s += f'<rect x="1020" y="230" width="500" height="468" rx="8" fill="{HL}" stroke="{ORANGE}" stroke-width="2"/>\n'
    s += text(1050, 285, "真正新的一件事", 26, ORANGE, "bold")
    s += text(1050, 340, "表征的选择", 34, DARK, "bold")
    s += text(1050, 395, "样本 = 它的细胞落在哪些状态附近、", 21, DARK)
    s += text(1050, 428, "密度多少，而不是平均表达向量。", 21, DARK)
    s += text(1050, 495, "pseudobulk 答不了的问题：", 20, LIGHT)
    s += text(1050, 528, "这两个人在细胞组成上差在哪。", 20, DARK)
    s += text(1050, 595, "所以样本能排成连续轨迹，", 20, DARK)
    s += text(1050, 628, "而不是只分成两组。", 20, DARK)

    s += text(80, 790, "数据：Jiang et al., Cell 2027 正文与 STAR Methods。", 20, LIGHT)
    s += "</svg>\n"
    return s


def evidence():
    """Four systems with their real numbers."""
    w, h = 1600, 900
    s = head(w, h)
    s += text(80, 110, "它端上桌的证据，不是一个数据集", 40, DARK, "bold")
    s += text(80, 160, "四个系统、七个数据集，每个都配了独立验证。", 24, LIGHT)

    cards = [
        ("COVID-19", "COMBAT 78+10 donor", "质控后约 50 万细胞",
         ["DC1 分病例对照", "DC2 对发病时间 r=-0.46", "DC3 分轻重症 p=1e-7"], TEAL),
        ("阿尔茨海默", "SEA-AD ↔ Psych-AD", "各约 130 / 120 万核",
         ["轨迹 vs CPS r=0.67", "复现率 17.8% → 79.1%", "SNCA 由不显著变显著"], ORANGE),
        ("斑马鱼发育", "ZSCAPE 1,025 胚胎", "53 万核、18 个时间点",
         ["未喂时间顺序也复原", "同时间点内分伪阶段", "挑出培养温度异常的胚胎"], TEAL),
        ("CRISPR 敲除", "ZSCAPE 645 胚胎", "170 万核、23 个靶基因",
         ["按表型聚类而非靶基因", "tbx1/hand2/phox2a 同心簇", "找回已知低效 sgRNA"], ORANGE),
    ]
    cw, gap = 355, 30
    for i, (title, sub, num, bullets, col) in enumerate(cards):
        x = 80 + i * (cw + gap)
        s += f'<rect x="{x}" y="230" width="{cw}" height="480" rx="8" fill="{PANEL}" stroke="{BORDER}" stroke-width="2"/>\n'
        s += f'<rect x="{x}" y="230" width="{cw}" height="8" fill="{col}"/>\n'
        s += text(x + 24, 292, title, 27, DARK, "bold")
        s += text(x + 24, 326, sub, 19, LIGHT)
        s += text(x + 24, 356, num, 19, LIGHT)
        yy = 410
        for b in bullets:
            s += f'<circle cx="{x + 30}" cy="{yy - 6}" r="4" fill="{col}"/>\n'
            s += text(x + 48, yy, b, 19, DARK)
            yy += 46
        s += text(x + 24, 665, "独立金标准验证", 18, col, "bold")

    s += text(80, 790, "另有一个 CRISPRi Perturb-seq（138 个 sgRNA）做扰动梯度的小场景。", 20, LIGHT)
    s += text(80, 828, "数字取自正文与各 figure legend。", 20, LIGHT)
    s += "</svg>\n"
    return s


def repro():
    """The headline number: replication rate 17.8% -> 79.1%."""
    w, h = 1600, 900
    s = head(w, h)
    s += text(80, 110, "最硬的那个数：跨队列复现率", 40, DARK, "bold")
    s += text(80, 160, "Psych-AD 做发现，SEA-AD 做复现。同一个金标准，两种建模。", 24, LIGHT)

    left, right = 420, 1300
    base_y, bar_h = 300, 110
    scale = (right - left) / 100.0

    bars = [
        ("case-control DE", 17.8, GREY, "中位复现比例"),
        ("轨迹 DE（|log2FC|≥0.5）", 89.7, ORANGE, "效应量大的那批"),
        ("轨迹 DE（全部显著基因）", 79.1, TEAL, "本文推荐口径"),
    ]
    y = base_y
    for label, val, col, note in bars:
        s += text(left - 30, y + 46, label, 24, DARK, anchor="end")
        bw = val * scale
        s += f'<rect x="{left}" y="{y}" width="{bw:.1f}" height="{bar_h}" rx="4" fill="{col}"/>\n'
        s += text(left + bw + 24, y + 48, f"{val:.1f}%", 34, col, "bold")
        s += text(left + bw + 24, y + 82, note, 19, LIGHT)
        y += 150

    s += f'<line x1="{left}" y1="{base_y - 30}" x2="{left}" y2="{y - 40}" stroke="{BORDER}" stroke-width="2"/>\n'

    s += f'<rect x="80" y="770" width="1440" height="80" rx="8" fill="{HL}" stroke="{ORANGE}" stroke-width="2"/>\n'
    s += text(110, 822, "阈值统一：发现集 Bonferroni 0.05/30000，复现集名义 p≤0.01 且方向一致。两边口径一样，差只在建模方式。", 22, DARK)
    s += "</svg>\n"
    return s


def calibration():
    """What the simulations did and did not cover."""
    w, h = 1600, 900
    s = head(w, h)
    s += text(80, 110, "模拟验了三件事，没验第四件", 40, DARK, "bold")
    s += text(80, 160, "200 个合成样本 × 20 次重复，把样本标签打乱以清除真实信号。", 24, LIGHT)

    cols = [
        ("空模型", "不引入任何效应", "FPR 全程贴着 α 线", "通过", TEAL),
        ("只有丰度变化", "两类细胞 ±0.5 log2FC", "受影响与未受影响细胞都不误报", "通过", TEAL),
        ("只有表达变化", "1000 基因分五个效应档", "中等以上效应 TPR 近满，弱效应如实偏低", "通过", TEAL),
        ("真实技术混杂", "批次、供体结构、建库深度", "正文没有这一档", "缺失", ORANGE),
    ]
    cw, gap = 340, 30
    for i, (title, setup, result, verdict, col) in enumerate(cols):
        x = 80 + i * (cw + gap)
        bg = HL if col == ORANGE else PANEL
        bd = ORANGE if col == ORANGE else BORDER
        s += f'<rect x="{x}" y="240" width="{cw}" height="360" rx="8" fill="{bg}" stroke="{bd}" stroke-width="2"/>\n'
        s += text(x + 24, 296, f"{i+1} {title}", 25, DARK, "bold")
        s += text(x + 24, 336, setup, 19, LIGHT)
        yy = 400
        for chunk in [result[j:j+12] for j in range(0, len(result), 12)]:
            s += text(x + 24, yy, chunk, 20, DARK)
            yy += 34
        s += f'<rect x="{x + 24}" y="{540}" width="140" height="44" rx="6" fill="{col}"/>\n'
        s += text(x + 94, 570, verdict, 22, "#FFFFFF", "bold", anchor="middle")

    s += text(80, 700, "有意思的是他们自己承认的那一条：CRISPR 数据集里，对照胚胎先出现了版次聚集，", 24, DARK)
    s += text(80, 740, "于是加了一步 ComBat 式的校正才往下走。这个风险是实的，只是没进模拟。", 24, DARK)
    s += text(80, 820, "来源：STAR Methods「Evaluating specificity and robustness」与 ZSCAPE CRISPR 一节。", 20, LIGHT)
    s += "</svg>\n"
    return s


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    for name, fn in [("cover", cover), ("parts", parts), ("evidence", evidence),
                     ("repro", repro), ("calibration", calibration),
                     ("milo-table", milo_table)]:
        (OUT / f"{name}.svg").write_text(fn(), encoding="utf-8")
        print("wrote", OUT / f"{name}.svg")



def cover():
    w, h = 1600, 681
    s = head(w, h)
    import random
    rnd = random.Random(2027)
    # a sliding trajectory: dots along a gentle curve, denser at one end
    pts = []
    for i in range(46):
        t = i / 45.0
        x = 900 + t * 620
        y = 340 + 120 * (t ** 1.6) - 60 * rnd.uniform(-0.25, 0.25)
        pts.append((x, y))
    for i, (x, y) in enumerate(pts):
        r = 4 + 7 * (i / len(pts))
        col = TEAL if i % 5 else ORANGE
        op = 0.25 + 0.6 * (i / len(pts))
        s += f'<circle cx="{x:.1f}" cy="{y:.1f}" r="{r:.1f}" fill="{col}" opacity="{op:.2f}"/>\n'
    xs = " ".join(f"{x:.1f},{y:.1f}" for x, y in pts)
    s += f'<polyline points="{xs}" fill="none" stroke="{LIGHT}" stroke-width="2" stroke-dasharray="6 8" opacity="0.6"/>\n'

    s += f'<rect x="110" y="200" width="8" height="190" fill="{ORANGE}"/>\n'
    s += text(150, 300, "scSLIDE", 100, DARK, "bold")
    s += text(152, 385, "凭什么发 Cell", 54, LIGHT)
    s += text(152, 590, "2026-11 · YGC", 26, LIGHT)
    s += "</svg>\n"
    return s




def milo_table():
    """Milo vs scSLIDE, side by side."""
    w, h = 1600, 940
    s = head(w, h)
    s += text(80, 96, "同一张矩阵，两种用法", 40, DARK, "bold")
    s += text(80, 142, "Milo 把样本 × 邻域的表拿去做检验，scSLIDE 拿它去排样本。", 23, LIGHT)

    col_x = [80, 420, 1010]
    col_w = [340, 590, 510]
    top = 190
    head_h = 64
    row_h = 84
    rows = [
        ("参考点", "随机抽索引细胞", "leverage score 挑 5,000 个"),
        ("邻域", "重叠 kNN（k = 10，50 PC）", "每个细胞连最近的 5 个 landmark"),
        ("矩阵", "样本 × 邻域，细胞计数", "样本 × landmark，细胞密度"),
        ("归一化", "负二项 GLM + 测序深度 offset", "卡方残差，只做归一化"),
        ("表征空间", "无监督的 PC 或整合结果", "类型轴 + 监督 PLS 轴，各占一半"),
        ("主要输出", "逐邻域的 DA：p 值、logFC", "样本嵌入、轨迹、沿轨迹的差异表达"),
        ("零假设", "有，能带协变量、做多重校正", "没有"),
    ]

    # header
    s += f'<rect x="{col_x[0]}" y="{top}" width="{col_w[0]}" height="{head_h}" fill="{TEAL}"/>\n'
    s += f'<rect x="{col_x[1]}" y="{top}" width="{col_w[1]}" height="{head_h}" fill="{TEAL}"/>\n'
    s += f'<rect x="{col_x[2]}" y="{top}" width="{col_w[2]}" height="{head_h}" fill="{ORANGE}"/>\n'
    s += text(col_x[0] + 26, top + 42, "维度", 24, "#FFFFFF", "bold")
    s += text(col_x[1] + 26, top + 42, "Milo（2022）", 24, "#FFFFFF", "bold")
    s += text(col_x[2] + 26, top + 42, "scSLIDE（2027）", 24, "#FFFFFF", "bold")

    y = top + head_h
    for i, (dim, a, b) in enumerate(rows):
        bg = PANEL if i % 2 == 0 else "#F2EEE5"
        s += f'<rect x="{col_x[0]}" y="{y}" width="{col_w[0]}" height="{row_h}" fill="{bg}"/>\n'
        s += f'<rect x="{col_x[1]}" y="{y}" width="{col_w[1]}" height="{row_h}" fill="{bg}"/>\n'
        s += f'<rect x="{col_x[2]}" y="{y}" width="{col_w[2]}" height="{row_h}" fill="{bg}"/>\n'
        s += text(col_x[0] + 26, y + 52, dim, 23, LIGHT, "bold")
        s += text(col_x[1] + 26, y + 52, a, 23, DARK)
        fill = ORANGE if i == len(rows) - 1 else DARK
        s += text(col_x[2] + 26, y + 52, b, 23, fill, "bold" if i == len(rows) - 1 else "normal")
        y += row_h

    s += f'<line x1="{col_x[0]}" y1="{y}" x2="{col_x[2] + col_w[2]}" y2="{y}" stroke="{BORDER}" stroke-width="2"/>\n'
    s += text(80, y + 56, "最后一行是分水岭：Milo 给的是带零假设的检验，scSLIDE 给的是坐标。", 22, DARK)
    s += text(80, y + 92, "来源：Dann et al., Nat Biotechnol 2022；Jiang et al., Cell 2027 及其 STAR Methods。", 19, LIGHT)
    s += "</svg>\n"
    return s


if __name__ == "__main__":
    main()
