# 小猪乔治 · 纯 R 版
# 移植 Python turtle 画乔治的脚本（CSDN: weixin_39573136/109876512），
# 只画角色本身，不画天空/草地/泥坑。复用 peppa_pig.R 里的海龟。

source("peppa_pig.R")
g <- new_turtle()
g$color("#FF9BC0", "pink")
g$pensize(4)

hx <- function(r, gg, b) sprintf("#%02X%02X%02X", r, gg, b)

# 原脚本用 1100x700 画布，坐标以左上角为原点
move_pen <- function(x, y) {
  g$pu(); g$goto(x - 500, y - 300); g$pd()
}
pen_set <- function(size, r1, g1, b1, r2 = 0, g2 = 0, b2 = 0) {
  g$pensize(size)
  g$color(hx(r1, g1, b1), hx(r2, g2, b2))
}

draw_shoes <- function() {
  pen_set(3, 253, 6, 6, 253, 70, 70)
  for (x0 in c(400, 470)) {
    move_pen(x0, 100)
    g$begin_fill()
    g$seth(0); g$fd(50); g$seth(87); g$fd(50); g$seth(180); g$fd(25)
    g$seth(-93); g$fd(20); g$seth(-180); g$fd(25)
    g$seth(-120); g$circle(45, 38)
    g$end_fill()
  }
}

draw_leg <- function() {
  pen_set(6, 255, 155, 192, 255, 155, 192)
  for (x0 in c(440, 510)) {
    move_pen(x0, 140)
    g$seth(90); g$fd(20)
  }
}

draw_trousers <- function() {
  move_pen(400, 300)
  pen_set(6, 15, 124, 215, 66, 163, 242)
  g$begin_fill()
  a <- -130
  for (i in 1:60) { a <- a + 2;    g$seth(a); g$fd(3) }
  for (i in 1:14) { a <- a + 0.02; g$seth(a); g$fd(2) }
  a <- -a
  for (i in 1:14) { a <- a + 0.02; g$seth(a); g$fd(2) }
  for (i in 1:60) { a <- a + 2.2;  g$seth(a); g$fd(3) }
  g$end_fill()
}

draw_tile <- function() {
  move_pen(550, 177)
  pen_set(6, 255, 155, 192, 255, 155, 192)
  a <- -60
  for (i in 1:25) {
    a <- a + 4; g$seth(a); g$fd(1); g$circle(5)
  }
  a <- -a
  for (i in 1:30) { a <- a + 4; g$seth(a); g$fd(1) }
}

draw_hands <- function() {
  move_pen(550, 250)
  pen_set(6, 255, 155, 192, 255, 155, 192)
  g$seth(20); g$fd(70)
  move_pen(600, 270); g$seth(60);  g$fd(20)
  move_pen(600, 270); g$seth(-20); g$fd(20)
  move_pen(380, 250); g$seth(160); g$fd(50)
  move_pen(350, 260); g$seth(100); g$fd(20)
  move_pen(350, 260); g$seth(-140); g$fd(20)
}

draw_face <- function() {
  move_pen(400, 360)
  pen_set(4, 255, 155, 192, 255, 196, 218)
  g$begin_fill()
  a <- -120
  for (i in 1:20)  { a <- a + 2.5;  g$seth(a); g$fd(2.2) }
  for (i in 1:130) { a <- a + 1.3;  g$seth(a); g$fd(1.8) }
  for (i in 1:35)  { a <- a + 1.4;  g$seth(a); g$fd(2) }
  for (i in 1:50)  { a <- a + 0.35; g$seth(a); g$fd(2) }
  for (i in 1:50)  { a <- a + 0.2;  g$seth(a); g$fd(2) }
  n <- 0.4
  for (i in 0:179) {
    if (i < 30 || (i >= 60 && i < 90) || (i >= 120 && i < 150)) {
      n <- n + 0.08
    } else {
      n <- n - 0.08
    }
    g$lt(3); g$fd(n)
  }
  a <- -50
  for (i in 1:20) { a <- a + 2.8; g$seth(a); g$fd(5) }
  g$end_fill()
}

draw_other <- function() {
  move_pen(310, 440)
  pen_set(6, 255, 145, 192, 255, 145, 192)
  g$begin_fill(); g$circle(3); g$end_fill()
  move_pen(330, 430)
  g$begin_fill(); g$circle(3); g$end_fill()

  pen_set(6, 255, 145, 192, 255, 255, 255)
  move_pen(410, 425)
  g$begin_fill(); g$circle(10); g$end_fill()
  move_pen(460, 395)
  g$begin_fill(); g$circle(10); g$end_fill()

  pen_set(6, 0, 0, 0, 0, 0, 0)
  move_pen(405, 429)
  g$begin_fill(); g$circle(3); g$end_fill()
  move_pen(455, 399)
  g$begin_fill(); g$circle(3); g$end_fill()

  move_pen(510, 310)
  pen_set(6, 255, 155, 192, 255, 155, 192)
  g$begin_fill(); g$circle(25); g$end_fill()

  move_pen(410, 340)
  pen_set(6, 255, 145, 192, 255, 145, 192)
  a <- -80
  for (i in 1:20) { a <- a + 6; g$seth(a); g$fd(3) }

  ## 乔治的耳朵是两颗小圆疙瘩，不是佩奇那种尖叶子
  pen_set(4, 255, 155, 192, 255, 196, 218)
  for (xy in list(c(430, 445), c(480, 430))) {
    move_pen(xy[1], xy[2])
    g$seth(0)
    g$begin_fill(); g$circle(12); g$end_fill()
  }
}

draw_leg()
draw_shoes()
draw_trousers()
draw_tile()
draw_hands()
draw_face()
draw_other()

## 先把最后一笔落定，再统一做仿射变换，否则描边会剩在未变换的 path 里
g$pu()
## 整体横向收一点，脸和鼻子短一些；仿射变换不会在脖子处产生折角
g$transform(function(p) cbind(-60 + (p[, 1] + 60) * 0.90, p[, 2]))

if (sys.nframe() == 0L) g$draw("george.png")
