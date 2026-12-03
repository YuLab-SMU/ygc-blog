#!/usr/bin/env python3
"""Render the YGC article to a WeChat-pasteable HTML preview page (Claude style)."""
import base64, re, sys
from pathlib import Path

ART = Path(sys.argv[1])
OUT = ART.parent / "layout" / "index.html"
COVER = ART.parent / "assets" / "cover-body.jpg"

raw = ART.read_text(encoding="utf-8")
fm = re.search(r"^---\n(.*?)\n---\n", raw, re.S)
meta = dict(re.findall(r"^(\w+):\s*(.+)$", fm.group(1), re.M))
body = raw[fm.end():]

# WeChat-safe inline font stack
FONT = "-apple-system,BlinkMacSystemFont,'Segoe UI','PingFang SC','Microsoft YaHei',Arial,sans-serif"
MONO = "Consolas,'SF Mono',Menlo,Monaco,monospace"

TERMS = [
    "grayleafspotr", "SmallUNet", "immLynx", "Hugging Face", "ESM-2", "wavFeatExt",
    "Bioconductor", "DuckDB", "Parquet", "spatialdata", "scverse", "embedding",
    "lasso", "GDS", "Zarr", "Python", "UNet",
]
term_re = re.compile(r"(?<![A-Za-z0-9])(" + "|".join(map(re.escape, TERMS)) + r")(?![A-Za-z0-9])")

def esc(s):
    return s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")

def inline(s):
    s = esc(s)
    s = re.sub(r"`([^`]+)`",
               lambda m: f'<span style="font-family:{MONO};font-size:14px;'
                         f'background:#f4efe6;color:#7a5c14;padding:1px 5px;'
                         f'border-radius:4px;">{m.group(1)}</span>', s)
    s = term_re.sub(
        lambda m: f'<span style="font-family:{MONO};font-size:14.5px;color:#8a5a00;">{m.group(1)}</span>', s)
    s = re.sub(r"“([^”]+)”",
               lambda m: f'<span style="color:#171717;font-weight:600;">“{m.group(1)}”</span>', s)
    return s

cover_uri = "data:image/jpeg;base64," + base64.b64encode(COVER.read_bytes()).decode()

paras = [p.strip() for p in body.split("\n") if p.strip()]
blocks, callout = [], None
for p in paras:
    m = re.match(r"^>\[!(.*?)\]\s*$", p, re.S)
    if m:
        callout = m.group(1).strip()
        continue
    blocks.append(p)

parts = []
# 档期/栏目 kicker 不放进渲染文件头部（2026-11-02 用户要求），档期只记在 content-log.md
parts.append(
    f'<h1 style="font-family:{FONT};font-size:22px;line-height:1.5;color:#171717;'
    f'font-weight:700;margin:14px 0 6px 0;letter-spacing:.2px;">{esc(meta["title"])}</h1>')
parts.append(
    f'<section style="font-family:{FONT};font-size:13px;color:#6f6a62;margin:0 0 18px 0;">'
    f'{esc(meta.get("date",""))} · 余光创</section>')
parts.append(
    f'<section style="margin:0 0 20px 0;">'
    f'<img src="{cover_uri}" alt="封面" style="width:100%;display:block;'
    f'border-radius:8px;border:1px solid #e8e3da;" /></section>')
if callout:
    parts.append(
        f'<section style="font-family:{FONT};border-left:3px solid #d8b37c;background:#fffaf0;'
        f'padding:12px 14px;border-radius:0 8px 8px 0;margin:0 0 22px 0;">'
        f'<p style="margin:0;font-size:14.5px;line-height:1.85;color:#5b4a22;">{inline(callout)}</p></section>')
parts.append(
    f'<section style="height:1px;background:#e7e1d7;border:0;margin:0 0 22px 0;"></section>')

for b in blocks:
    n = len(re.sub(r"\s", "", b))
    parts.append(
        f'<p style="font-family:{FONT};font-size:16px;line-height:1.9;color:#171717;'
        f'margin:0 0 {18 if n > 20 else 14}px 0;letter-spacing:.2px;">{inline(b)}</p>')

parts.append(
    f'<section style="height:1px;background:#e7e1d7;border:0;margin:26px 0 14px 0;"></section>')
parts.append(
    f'<p style="font-family:{FONT};font-size:12.5px;line-height:1.8;color:#8b857c;margin:0;">'
    f'数据统计口径：Bioconductor 3.24 devel 分支（2026-11-02 快照）与 3.23 的软件包差集，'
    f'共 108 个新包；3.23 发布公告 94 个新包。深度学习判定依据各包 DESCRIPTION 与 vignette 原文。</p>')

article_html = "\n".join(parts)

page = f"""<!DOCTYPE html>
<html lang="zh-CN">
<head>
<meta charset="utf-8" />
<meta name="viewport" content="width=device-width, initial-scale=1" />
<title>{esc(meta["title"])} · 公众号排版预览</title>
<style>
  body {{ margin:0; background:#efece6; font-family:{FONT}; }}
  .bar {{ position:sticky; top:0; z-index:10; background:#fbfaf7; border-bottom:1px solid #e0dad0;
          padding:10px 16px; display:flex; align-items:center; gap:12px; flex-wrap:wrap; }}
  .bar b {{ font-size:14px; color:#171717; }}
  #copy {{ background:#a16207; color:#fff; border:0; border-radius:6px; padding:8px 16px;
           font-size:14px; cursor:pointer; }}
  #copy:hover {{ background:#8a5406; }}
  #status {{ font-size:13px; color:#6f6a62; }}
  .wrap {{ padding:22px 12px 60px; }}
  .sheet {{ max-width:677px; margin:0 auto; background:#ffffff; border:1px solid #e0dad0;
            border-radius:8px; padding:28px 22px; box-sizing:border-box; }}
  @media (max-width:520px) {{ .sheet {{ padding:20px 14px; }} }}
</style>
</head>
<body>
  <div class="bar">
    <b>公众号正文预览</b>
    <button id="copy">复制 HTML</button>
    <span id="status">粘贴到 mp.weixin.qq.com 编辑器正文区即可，样式全内联。</span>
  </div>
  <div class="wrap">
    <div class="sheet"><article id="article">
{article_html}
    </article></div>
  </div>
<script>
document.getElementById('copy').addEventListener('click', async () => {{
  const node = document.getElementById('article');
  const status = document.getElementById('status');
  const html = node.innerHTML, text = node.innerText;
  try {{
    await navigator.clipboard.write([new ClipboardItem({{
      "text/html": new Blob([html], {{ type: "text/html" }}),
      "text/plain": new Blob([text], {{ type: "text/plain" }}),
    }})]);
    status.textContent = "已复制 HTML，可直接粘贴到公众号正文区域。";
  }} catch (e) {{
    const r = document.createRange(); r.selectNodeContents(node);
    const s = window.getSelection(); s.removeAllRanges(); s.addRange(r);
    document.execCommand("copy"); s.removeAllRanges();
    status.textContent = "已用兼容模式复制当前预览内容。";
  }}
}});
</script>
</body>
</html>
"""

OUT.parent.mkdir(parents=True, exist_ok=True)
OUT.write_text(page, encoding="utf-8")
print(f"wrote {OUT}  ({OUT.stat().st_size/1024:.1f} KB)")
print(f"article blocks: {len(blocks)} + callout={bool(callout)}")
