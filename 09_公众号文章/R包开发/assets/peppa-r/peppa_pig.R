# 小猪佩奇 · 纯 R 版
# 等价移植 Python turtle 脚本，只用 base graphics，不装任何包。

new_turtle <- function() {
  x <- y <- 0; a <- 0; down <- FALSE
  pen <- "black"; fill <- "black"; lwd <- 1
  path <- NULL; fillpath <- NULL; border <- "black"; events <- list()

  flush <- function() {
    if (!is.null(path) && nrow(path) > 1)
      events[[length(events) + 1]] <<-
        list(type = "line", pts = path, col = pen, border = NA, lwd = lwd)
    path <<- NULL
  }

  step <- function(nx, ny) {
    if (down) {
      if (is.null(path)) path <<- rbind(path, c(x, y))
      path <<- rbind(path, c(nx, ny))
    } else flush()
    if (!is.null(fillpath)) fillpath <<- rbind(fillpath, c(nx, ny))
    x <<- nx; y <<- ny
  }

  t <- list(
    goto = step,
    fd   = function(d) step(x + d * cos(a * pi / 180), y + d * sin(a * pi / 180)),
    lt   = function(d) a <<- a + d,
    seth = function(d) a <<- d,
    pu   = function() { flush(); down <<- FALSE },
    pd   = function() down <<- TRUE,
    color = function(p, f = p) { flush(); pen <<- p; fill <<- f },
    pensize = function(w) { flush(); lwd <<- w },
    begin_fill = function() {
      fillpath <<- matrix(c(x, y), 1); border <<- pen
      flush()
    },
    end_fill = function() {
      if (!is.null(fillpath) && nrow(fillpath) > 2)
        events[[length(events) + 1]] <<-
          list(type = "poly", pts = fillpath, col = fill,
               border = border, lwd = lwd)
      fillpath <<- NULL
    },
    circle = function(r, extent = 360) {
      # 逐字照搬 CPython turtle._circle：半径<0 时步进反向，朝向变化为 -extent
      steps <- 1 + floor(min(11 + abs(r) / 6, 59) * abs(extent) / 360)
      w <- extent / steps; w2 <- w / 2
      l <- 2 * r * sin(w2 * pi / 180)
      if (r < 0) { l <- -l; w <- -w; w2 <- -w2 }
      a <<- a + w2
      for (i in seq_len(steps)) { t$fd(l); a <<- a + w }
      a <<- a - w2
    },
    transform = function(f) {
      evs <- events
      for (i in seq_along(evs)) evs[[i]]$pts <- f(evs[[i]]$pts)
      events <<- evs
    },
    paths = function() {
      do.call(rbind, lapply(seq_along(events), function(i) {
        ev <- events[[i]]
        data.frame(x = ev$pts[, 1], y = ev$pts[, 2], id = i,
                   type = ev$type, fill = ev$col, border = ev$border,
                   lwd = ev$lwd)
      }))
    },
    draw = function(out = "peppa.png") {
      flush()
      pts <- do.call(rbind, lapply(events, `[[`, "pts"))
      xr <- range(pts[, 1]); yr <- range(pts[, 2])
      W <- 900; H <- round(W * diff(yr) / diff(xr))
      png(out, width = W, height = H, res = 120, bg = "white")
      par(mar = c(2, 2, 2, 2))
      plot.new()
      plot.window(xr + c(-.03, .03) * diff(xr),
                  yr + c(-.03, .03) * diff(yr), asp = 1)
      for (ev in events) {
        if (ev$type == "poly")
          polygon(ev$pts[, 1], ev$pts[, 2], col = ev$col,
                  border = ev$border, lwd = ev$lwd)
        else
          lines(ev$pts[, 1], ev$pts[, 2], col = ev$col, lwd = ev$lwd)
      }
      dev.off()
    }
  )
  t
}

t <- new_turtle()
t$color("#FF9BC0", "pink"); t$pensize(4)   # setting()

nose <- function(x, y) {
  t$pu(); t$goto(x, y); t$pd(); t$seth(-30); t$begin_fill()
  a <- 0.4
  for (i in 0:119) {
    if (i < 30 || (i >= 60 && i < 90)) a <- a + 0.08 else a <- a - 0.08
    t$lt(3); t$fd(a)
  }
  t$end_fill()
  t$pu(); t$seth(90); t$fd(25); t$seth(0); t$fd(10); t$pd()
  t$color("#FF9BC0"); t$seth(10); t$begin_fill(); t$circle(5)
  t$color("#A0522D"); t$end_fill()
  t$pu(); t$seth(0); t$fd(20); t$pd()
  t$color("#FF9BC0"); t$seth(10); t$begin_fill(); t$circle(5)
  t$color("#A0522D"); t$end_fill()
}

head <- function(x, y) {
  t$color("#FF9BC0", "pink")
  t$pu(); t$goto(x, y); t$seth(0); t$pd(); t$begin_fill()
  t$seth(180)
  t$circle(300, -30); t$circle(100, -60); t$circle(80, -100)
  t$circle(150, -20); t$circle(60, -95)
  t$seth(161); t$circle(-300, 15)
  t$pu(); t$goto(-100, 100); t$pd(); t$seth(-30)
  a <- 0.4
  for (i in 0:59) {
    if (i < 30) a <- a + 0.08 else a <- a - 0.08
    t$lt(3); t$fd(a)
  }
  t$end_fill()
}

ears <- function(x, y) {
  t$color("#FF9BC0", "pink")
  t$pu(); t$goto(x, y); t$pd(); t$begin_fill()
  t$seth(100); t$circle(-50, 50); t$circle(-10, 120); t$circle(-50, 54)
  t$end_fill()
  t$pu(); t$seth(90); t$fd(-12); t$seth(0); t$fd(30); t$pd(); t$begin_fill()
  t$seth(100); t$circle(-50, 50); t$circle(-10, 120); t$circle(-50, 56)
  t$end_fill()
}

eyes <- function(x, y) {
  t$color("#FF9BC0", "white")
  t$pu(); t$seth(90); t$fd(-20); t$seth(0); t$fd(-95); t$pd()
  t$begin_fill(); t$circle(15); t$end_fill()
  t$color("black")
  t$pu(); t$seth(90); t$fd(12); t$seth(0); t$fd(-3); t$pd()
  t$begin_fill(); t$circle(3); t$end_fill()
  t$color("#FF9BC0", "white")
  t$pu(); t$seth(90); t$fd(-25); t$seth(0); t$fd(40); t$pd()
  t$begin_fill(); t$circle(15); t$end_fill()
  t$color("black")
  t$pu(); t$seth(90); t$fd(12); t$seth(0); t$fd(-3); t$pd()
  t$begin_fill(); t$circle(3); t$end_fill()
}

cheek <- function(x, y) {
  t$color("#FF9BC0")
  t$pu(); t$goto(x, y); t$pd(); t$seth(0); t$begin_fill()
  t$circle(30); t$end_fill()
}

mouth <- function(x, y) {
  t$color("#EF4513")
  t$pu(); t$goto(x, y); t$pd(); t$seth(-80)
  t$circle(30, 40); t$circle(40, 80)
}

body <- function(x, y) {
  t$color("red", "#FF6347")
  t$pu(); t$goto(x, y); t$pd(); t$begin_fill()
  t$seth(-130); t$circle(100, 10); t$circle(300, 30)
  t$seth(0); t$fd(230); t$seth(90); t$circle(300, 30); t$circle(100, 3)
  t$color("#FF9BC0", "#FF6464")
  t$seth(-135); t$circle(-80, 63); t$circle(-150, 24)
  t$end_fill()
}

hands <- function(x, y) {
  t$color("#FF9BC0")
  t$pu(); t$goto(x, y); t$pd(); t$seth(-160); t$circle(300, 15)
  t$pu(); t$seth(90); t$fd(15); t$seth(0); t$fd(0); t$pd()
  t$seth(-10); t$circle(-20, 90)
  t$pu(); t$seth(90); t$fd(30); t$seth(0); t$fd(237); t$pd()
  t$seth(-20); t$circle(-300, 15)
  t$pu(); t$seth(90); t$fd(20); t$seth(0); t$fd(0); t$pd()
  t$seth(-170); t$circle(20, 90)
}

foot <- function(x, y) {
  t$pensize(10); t$color("#F08080")
  t$pu(); t$goto(x, y); t$pd(); t$seth(-90); t$fd(40); t$seth(-180)
  t$color("black"); t$pensize(15); t$fd(20)
  t$pensize(10); t$color("#F08080")
  t$pu(); t$seth(90); t$fd(40); t$seth(0); t$fd(90); t$pd()
  t$seth(-90); t$fd(40); t$seth(-180)
  t$color("black"); t$pensize(15); t$fd(20)
}

tail <- function(x, y) {
  t$pensize(4); t$color("#FF9BC0")
  t$pu(); t$goto(x, y); t$pd(); t$seth(0)
  t$circle(70, 20); t$circle(10, 330); t$circle(70, 30)
}

nose(-100, 100)
head(-69, 167)
ears(0, 160)
eyes(0, 140)
cheek(80, 10)
mouth(-20, 30)
body(-32, -8)
hands(-56, -45)
foot(2, -177)
tail(148, -155)

if (sys.nframe() == 0L) t$draw("peppa.png")
