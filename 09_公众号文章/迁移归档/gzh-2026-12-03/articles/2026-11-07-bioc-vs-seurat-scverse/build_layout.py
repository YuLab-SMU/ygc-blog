#!/usr/bin/env python3
"""Render a YGC longform article to a WeChat-pasteable page (Claude style).

Handles: ## subheads, >[!callout], lyric quote lines starting with ",
![caption](path) inline figures with base64 embedding, **bold**.
"""
import base64, re, sys
from pathlib import Path

ART = Path(sys.argv[1]).resolve()
ROOT = ART.parent
OUT = ROOT / "layout" / "index.html"

raw = ART.read_text(encoding="utf-8")
fm = re.search(r"^---\n(.*?)\n---\n", raw, re.S)
meta = dict(re.findall(r"^(\w+):\s*(.+)$", fm.group(1), re.M))
body = raw[fm.end():]

FONT = "-apple-system,BlinkMacSystemFont,'Segoe UI','PingFang SC','Microsoft YaHei',Arial,sans-serif"
MONO = "Consolas,'SF Mono',Menlo,Monaco,monospace"
TERMS = ["Seurat", "scverse", "Bioconductor", "SingleCellExperiment", "sclet", "anndataR", "DuckDB", "Zarr", "AnnData", "OME-NGFF", "Parquet", "OpenAlex", "GitHub", "scvi-tools", "scGPT", "Geneformer", "ggsc", "SVP", "reticulate", "CSDN"]
term_re = re.compile(r"(?<![A-Za-z0-9])(" + "|".join(map(re.escape, TERMS)) + r")(?![A-Za-z0-9])")


def esc(s):
    return s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")


def inline(s):
    s = esc(s)
    s = re.sub(r"\*\*([^*]+)\*\*",
               lambda m: f'<strong style="color:#171717;font-weight:700;'
                         f'background:#fdf6e8;padding:0 2px;border-radius:3px;">{m.group(1)}</strong>', s)
    s = re.sub(r"`([^`]+)`",
               lambda m: f'<span style="font-family:{MONO};font-size:14px;background:#f4efe6;'
                         f'color:#7a5c14;padding:1px 5px;border-radius:4px;">{m.group(1)}</span>', s)
    s = term_re.sub(lambda m: f'<span style="font-family:{MONO};font-size:14.5px;color:#8a5a00;">{m.group(1)}</span>', s)
    s = re.sub(r"\[([^\]]+)\]\(([^)]+)\)",
               lambda m: f'<a href="{m.group(2)}" style="color:#8a5a00;text-decoration:none;'
                         f'border-bottom:1px solid #d8b37c;">{m.group(1)}</a>', s)
    return s


def data_uri(path):
    p = (ROOT / path).resolve()
    mime = "image/png" if p.suffix.lower() == ".png" else "image/jpeg"
    return f"data:{mime};base64," + base64.b64encode(p.read_bytes()).decode()


def b64img(path, q=4):
    """Re-encode into the page so pasted HTML keeps its figures offline."""
    import subprocess, tempfile
    src = (ROOT / path).resolve()
    if not src.exists():
        sys.exit(f"missing figure: {src}")
    out = Path(tempfile.mkstemp(suffix=".jpg")[1])
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", str(src),
                    "-q:v", str(q), str(out)], check=True)
    uri = "data:image/jpeg;base64," + base64.b64encode(out.read_bytes()).decode()
    kb = out.stat().st_size / 1024
    out.unlink()
    return uri, kb


cover_uri = data_uri("assets/cover-body.jpg")

# ---- parse blocks -------------------------------------------------------
lines = [l.rstrip() for l in body.split("\n")]
blocks = []
i = 0
while i < len(lines):
    l = lines[i]
    if not l.strip():
        i += 1
        continue
    if l.startswith("```"):
        code = [l]
        i += 1
        while i < len(lines) and not lines[i].startswith("```"):
            code.append(lines[i].rstrip())
            i += 1
        code.append("```")
        blocks.append(("code", code[1:-1]))   # strip fence lines
        i += 1
        continue
    if l.startswith("## "):
        blocks.append(("h2", l[3:].strip()))
    elif l.startswith(">[!"):
        blocks.append(("callout", re.match(r"^>\[!(.*)\]\s*$", l, re.S).group(1).strip()))
    elif l.startswith("!["):
        m = re.match(r"^!\[(.*?)\]\((.*?)\)$", l)
        blocks.append(("fig", (m.group(2), m.group(1))))
    elif l.startswith("“") and l.rstrip("？?。").count("，") >= 0 and len(l) < 60:
        # collect a run of short quoted lyric lines into one lyric block
        run = [l.strip()]
        while i + 1 < len(lines) and lines[i + 1].startswith("“") and len(lines[i + 1]) < 60:
            i += 1
            run.append(lines[i].strip())
        blocks.append(("lyric", run))
    else:
        blocks.append(("p", l.strip()))
    i += 1

# ---- render -------------------------------------------------------------
# 档期/栏目 kicker 不放进渲染文件头部（2026-11-02 用户要求），档期只记在 content-log.md
parts = []
parts.append('<h1 style="font-family:%s;font-size:22px;line-height:1.5;color:#171717;'
             'font-weight:700;margin:14px 0 6px 0;">%s</h1>' % (FONT, esc(meta["title"])))
parts.append('<section style="font-family:%s;font-size:13px;color:#6f6a62;margin:0 0 18px 0;">'
             '%s · 余光创</section>' % (FONT, esc(meta.get("date", ""))))
parts.append('<section style="margin:0 0 20px 0;"><img src="%s" alt="封面" '
             'style="width:100%%;display:block;border-radius:8px;border:1px solid #e8e3da;" /></section>' % cover_uri)

h2n = 0
fig_kb = []
for kind, val in blocks:
    if kind == "code":
        rows = "".join(
            '<p style="margin:0;font-family:%s;font-size:13.5px;line-height:1.7;'
            'color:#4a4234;white-space:pre-wrap;">%s</p>' % (MONO, esc(v) if v else "&#8203;")
            for v in val)
        parts.append('<section style="background:#f6f2ea;border:1px solid #e7e1d7;'
                     'border-radius:8px;padding:12px 14px;margin:0 0 20px 0;">%s</section>' % rows)
    elif kind == "callout":
        parts.append('<section style="font-family:%s;border-left:3px solid #d8b37c;background:#fffaf0;'
                     'padding:12px 14px;border-radius:0 8px 8px 0;margin:0 0 24px 0;">'
                     '<p style="margin:0;font-size:14.5px;line-height:1.85;color:#5b4a22;">%s</p></section>'
                     % (FONT, inline(val)))
    elif kind == "h2":
        h2n += 1
        parts.append(
            '<section style="font-family:%s;margin:30px 0 16px 0;">'
            '<p style="margin:0 0 4px 0;font-size:11px;letter-spacing:1.5px;color:#b0a89c;">%02d</p>'
            '<h2 style="margin:0;font-size:18px;line-height:1.5;color:#171717;font-weight:700;'
            'padding-bottom:8px;border-bottom:1px solid #e7e1d7;">%s</h2></section>'
            % (FONT, h2n, esc(val)))
    elif kind == "lyric":
        inner = "".join('<p style="margin:0 0 6px 0;font-size:15.5px;line-height:1.8;color:#3d3a34;">%s</p>'
                        % inline(v) for v in val[:-1]) + \
                '<p style="margin:0;font-size:15.5px;line-height:1.8;color:#3d3a34;">%s</p>' % inline(val[-1])
        parts.append('<section style="font-family:%s;background:#fbfaf7;border-left:3px solid #cfc6b6;'
                     'padding:12px 16px;border-radius:0 8px 8px 0;margin:0 0 20px 0;">%s</section>'
                     % (FONT, inner))
    elif kind == "fig":
        path, cap = val
        uri, kb = b64img(path)
        fig_kb.append((path, kb))
        parts.append('<section style="font-family:%s;margin:0 0 8px 0;">'
                     '<img src="%s" alt="%s" style="width:100%%;display:block;border-radius:8px;'
                     'border:1px solid #e0dad0;" />'
                     '<p style="margin:8px 0 22px 0;font-size:12.5px;line-height:1.7;color:#8b857c;'
                     'text-align:center;">%s</p></section>' % (FONT, uri, esc(cap), esc(cap)))
    else:
        n = len(re.sub(r"\s", "", val))
        parts.append('<p style="font-family:%s;font-size:16px;line-height:1.9;color:#171717;'
                     'margin:0 0 %dpx 0;letter-spacing:.2px;">%s</p>'
                     % (FONT, 18 if n > 20 else 14, inline(val)))

parts.append('<section style="height:1px;background:#e7e1d7;border:0;margin:30px 0 14px 0;"></section>')
parts.append('<p style="font-family:%s;font-size:12.5px;line-height:1.8;color:#8b857c;margin:0;">'
             '数字口径：引用数为 OpenAlex（2026-11-03 查询），Seurat 两篇方法文章合计 28,629 次、'
             'Scanpy 8,891 次；GitHub star 数为同日 API 查询（satijalab/seurat 2,811、'
             'scverse/scanpy 2,608、YuLab-SMU/sclet 24）。sclet 与"灰盒子"等表述出自本号'
             ' 2025-03-24《sclet：新手入门R单细胞分析的正确打开方式？》与 2025-03-27 文。</p>')

article_html = "\n".join(parts)

page = """<!DOCTYPE html>
<html lang="zh-CN">
<head>
<meta charset="utf-8" />
<meta name="viewport" content="width=device-width, initial-scale=1" />
<title>__TITLE__ · 公众号排版预览</title>
<style>
  body { margin:0; background:#efece6; font-family:__FONT__; }
  .bar { position:sticky; top:0; z-index:10; background:#fbfaf7; border-bottom:1px solid #e0dad0;
         padding:10px 16px; display:flex; align-items:center; gap:12px; flex-wrap:wrap; }
  .bar b { font-size:14px; color:#171717; }
  #copy { background:#a16207; color:#fff; border:0; border-radius:6px; padding:8px 16px;
          font-size:14px; cursor:pointer; }
  #copy:hover { background:#8a5a06; }
  #status { font-size:13px; color:#6f6a62; }
  .wrap { padding:22px 12px 60px; }
  .sheet { max-width:677px; margin:0 auto; background:#fff; border:1px solid #e0dad0;
           border-radius:8px; padding:28px 22px; box-sizing:border-box; }
  @media (max-width:520px) { .sheet { padding:20px 14px; } }
</style>
</head>
<body>
  <div class="bar">
    <b>公众号正文预览</b>
    <button id="copy">复制 HTML</button>
    <span id="status">粘贴到 mp.weixin.qq.com 编辑器正文区即可，样式与图片全内联。</span>
  </div>
  <div class="wrap">
    <div class="sheet"><article id="article">
__ARTICLE__
    </article></div>
  </div>
<script>
document.getElementById('copy').addEventListener('click', async () => {
  const node = document.getElementById('article');
  const status = document.getElementById('status');
  const html = node.innerHTML, text = node.innerText;
  try {
    await navigator.clipboard.write([new ClipboardItem({
      "text/html": new Blob([html], { type: "text/html" }),
      "text/plain": new Blob([text], { type: "text/plain" }),
    })]);
    status.textContent = "已复制 HTML，可直接粘贴到公众号正文区域。";
  } catch (e) {
    const r = document.createRange(); r.selectNodeContents(node);
    const s = window.getSelection(); s.removeAllRanges(); s.addRange(r);
    document.execCommand("copy"); s.removeAllRanges();
    status.textContent = "已用兼容模式复制当前预览内容。";
  }
});
</script>
</body>
</html>
""".replace("__FONT__", FONT).replace("__TITLE__", esc(meta["title"])).replace("__ARTICLE__", article_html)

OUT.parent.mkdir(parents=True, exist_ok=True)
OUT.write_text(page, encoding="utf-8")
print(f"wrote {OUT}  ({OUT.stat().st_size/1024:.0f} KB)")
print(f"blocks: {len(blocks)}  h2={h2n}  figures={len(fig_kb)}")
for p, kb in fig_kb:
    print(f"  fig {p} -> {kb:.0f} KB inlined")
