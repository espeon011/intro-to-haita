#import "lib.typ": cetz, merman

// 図の HTML とダークモード対応
#context if target() == "html" {
  html.style(
    ```css
    .adaptive-figure svg [fill="#000000"] { fill: currentColor; }
    .adaptive-figure svg [stroke="#000000"] { stroke: currentColor; }
    ```.text,
  )
}

#let drawing(body) = context if target() == "html" {
  html.div(class: "adaptive-figure", html.frame(body))
} else {
  body
}

// merman の図. テーマのライト版とダーク版を両方出力し,
// Haita (Tailwind) の dark: クラスでブラウザの設定に合わせて出し分ける.
#let themed-mermaid(source, theme: "studio", width: 9cm) = context if target() == "html" {
  let render(appearance) = merman.mermaid(source, theme: theme, appearance: appearance, background: "transparent")
  html.div(class: "flex justify-center dark:hidden", render("light"))
  html.div(class: "hidden justify-center dark:flex", render("dark"))
} else {
  merman.mermaid(source, theme: theme, appearance: "light", width: width)
}

// --- 疑似乱数 (線形合同法) ------------------------------------------
// Typst には乱数関数がないので, 自前で決定的な乱数列を作る.
#let lcg-points(n, seed: 2026) = {
  let (a, c, m) = (1103515245, 12345, 2147483648) // m = 2^31
  let s = seed
  let pts = ()
  for _ in range(n) {
    s = calc.rem(a * s + c, m)
    let x = s / m
    s = calc.rem(a * s + c, m)
    let y = s / m
    pts.push((x, y))
  }
  pts
}

#let inside(p) = p.at(0) * p.at(0) + p.at(1) * p.at(1) <= 1

#let points = lcg-points(10000)

// 先頭 n 点だけを使ったときの推定値
#let estimate(n) = 4 * points.slice(0, n).filter(inside).len() / n

// ライトモードでもダークモードでも見やすい青と赤
#let blue = rgb("#3b82f6")
#let red = rgb("#ef4444")

// text(fill: ..) は HTML 出力では色が付かないので, HTML のときは span で色を付ける
#let colored(color, body) = context if target() == "html" {
  html.span(style: "color: " + color.to-hex(), body)
} else {
  text(fill: color, body)
}

#title[モンテカルロ法で円周率を求める]

乱数をたくさん投げて面積の比から $pi$ を推定する, モンテカルロ法の定番の例です.
このページの点の生成・推定値の計算・作図はすべて Typst のコンパイル時に行っています.

= 考え方

1 辺が 1 の正方形 $[0, 1]^2$ の中に一様に点を打つと, 点が半径 1 の四分円の内側に入る確率は面積の比に等しくなります.

$ P(x^2 + y^2 <= 1) = (pi slash 4) / 1 = pi / 4 $

したがって $N$ 個の点のうち $N_"in"$ 個が円の内側に入ったとすると, 次のように推定できます.

$ pi approx 4 dot N_"in" / N $

= アルゴリズム

手順を図にすると次のとおりです.

#figure(
  themed-mermaid(
    ```
    flowchart TD
      S([開始]) --> I["count = 0, i = 0"]
      I --> C{"i < N ?"}
      C -- Yes --> P["点 (x, y) を一様乱数で生成"]
      P --> D{"x² + y² ≤ 1 ?"}
      D -- Yes --> K["count += 1"]
      D -- No --> J["i += 1"]
      K --> J
      J --> C
      C -- No --> R["π ≈ 4 × count / N"]
      R --> E([終了])
    ```.text,
  ),
  caption: [モンテカルロ法で円周率を求める手順],
)

= 乱数を作る

Typst には乱数を生成する関数がないので, ここでは線形合同法で疑似乱数を作っています.

$ s_(n+1) = (a s_n + c) mod m, quad x_n = s_n / m $

パラメータは $a = 1103515245$, $c = 12345$, $m = 2^31$ です.
シード値を固定しているので, 何度コンパイルしても同じ結果になります.

= 点を打ってみる

最初の 1000 点を打つと次のようになります.
#colored(blue)[青]が円の内側, #colored(red)[赤]が外側の点です.

#let shown = points.slice(0, 1000)

#figure(
  drawing(cetz.canvas(length: 6cm, {
    import cetz.draw: *

    rect((0, 0), (1, 1), stroke: 0.6pt + gray)
    arc((1, 0), start: 0deg, stop: 90deg, radius: 1, stroke: 1.2pt + black)

    for p in shown {
      circle(p, radius: 0.007, fill: if inside(p) { blue } else { red }, stroke: none)
    }

    content((0, -0.06), $0$)
    content((1, -0.06), $1$)
    content((-0.06, 1), $1$)
    content((0.5, -0.13), $x$)
    content((-0.13, 0.5), $y$)
  })),
  caption: [最初の 1000 点の分布],
)

このうち内側に入ったのは #shown.filter(inside).len() 点なので, 推定値は
$pi approx #calc.round(estimate(1000), digits: 4)$ になります.

= 点を増やすと

点の数を増やしていったときの推定値と誤差は次のとおりです.

#let ns = (10, 100, 1000, 10000)

#figure(
  table(
    columns: 3,
    align: (right, right, right),
    table.header([$N$], [推定値], [誤差 $|hat(pi) - pi|$]),
    ..ns
      .map(n => {
        let e = estimate(n)
        (str(n), str(calc.round(e, digits: 4)), str(calc.round(calc.abs(e - calc.pi), digits: 4)))
      })
      .flatten(),
  ),
  caption: [点の数と推定値の誤差],
)

推定値の標準誤差は二項分布から見積もれます.
$p = pi slash 4$ とすると

$ sigma_(hat(pi)) = 4 sqrt((p (1 - p)) / N) approx 1.64 / sqrt(N) $

となり, 精度を 1 桁上げるには点を 100 倍に増やす必要があります.
下の図は $N$ に対する推定値の推移で, 灰色の帯が $pi plus.minus sigma_(hat(pi))$ の範囲です.

#figure(
  drawing(cetz.canvas(length: 1cm, {
    import cetz.draw: *
    // 横軸は log10(N) (1 〜 4), 縦軸は推定値 (2.4 〜 3.7)
    let (w, h) = (10, 5)
    let (ymin, ymax) = (2.4, 3.7)
    let px(n) = (calc.log(n) - 1) / 3 * w
    let py(v) = (calc.min(calc.max(v, ymin), ymax) - ymin) / (ymax - ymin) * h

    // ±σ の帯 (半透明なので背景色を選ばない)
    let steps = range(0, 61).map(i => calc.pow(10, 1 + i / 20))
    let band(sign) = steps.map(n => (px(n), py(calc.pi + sign * 1.64 / calc.sqrt(n))))
    line(..band(1), ..band(-1).rev(), close: true, fill: gray.transparentize(65%), stroke: none)

    // π の基準線
    line((0, py(calc.pi)), (w, py(calc.pi)), stroke: (paint: black, dash: "dashed"))
    content((w + 0.1, py(calc.pi)), $pi$, anchor: "west")

    // 推定値の推移
    let samples = range(0, 61).map(i => int(calc.round(calc.pow(10, 1 + i / 20))))
    line(..samples.map(n => (px(n), py(estimate(n)))), stroke: 1.2pt + blue)

    // 軸
    line((0, 0), (w, 0), stroke: 0.6pt)
    line((0, 0), (0, h), stroke: 0.6pt)
    for k in range(1, 5) {
      let x = (k - 1) / 3 * w
      line((x, 0), (x, -0.12), stroke: 0.6pt)
      content((x, -0.45), $10^#k$)
    }
    for v in ("2.6", "2.8", "3.0", "3.2", "3.4", "3.6") {
      line((0, py(float(v))), (-0.12, py(float(v))), stroke: 0.6pt)
      content((-0.25, py(float(v))), v, anchor: "east")
    }
    content((w / 2, -1.0), $N$)
  })),
  caption: [点の数と推定値の推移],
)
