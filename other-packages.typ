#import "lib.typ": quill, fletcher, timeliney, rubby, fretwork, zebraw, alchemist

// 図の HTML とダークモード対応
#context if target() == "html" {
  html.style(
    ```css
    .adaptive-figure svg [fill="#000000"] { fill: currentColor; }
    .adaptive-figure svg [stroke="#000000"] { stroke: currentColor; }
    @media (prefers-color-scheme: dark) {
      .adaptive-figure svg [fill="#ffffff"] { fill: oklch(21% .006 285.885); }
    }
    ```.text,
  )
}

#let drawing(body, width: auto) = context if target() == "html" {
  html.div(class: "adaptive-figure", html.frame(block(width: width, body)))
} else {
  body
}

#title[他のパッケージ]

= quill

#let ket(x) = $lr(|#x⟩)$

#figure(
  drawing(quill.quantum-circuit(
    quill.lstick($ket(0)$), quill.gate($H$), quill.ctrl(1), quill.rstick($(ket(00) + ket(11)) / sqrt(2)$, n: 2), [\ ],
    quill.lstick($ket(0)$), 1, quill.targ(), 1,
  )),
  caption: [ベル状態を作る量子回路],
)

= fletcher

#let hom = fletcher.edge.with(in-math: true)

#figure(
  drawing(fletcher.diagram(
    spacing: (1em, 3em),
    $
      & tau^* (bold(A B)^n R slash.double R^times) hom(->) &
      bold(B)^n R slash.double R^times \
      X hom("ur", "-->") hom("=tilde=") &
      X hom(->, tau) hom("u", <-) &
      bold(B) R^times hom("u", <-)
    $,
    fletcher.edge((0, 1), "d,rr,u", "->>", text(blue, $Gamma^*_R$), stroke: blue, label-side: center),
  )),
  caption: [可換図式],
)

= timeliney

#figure(
  // timeliney は幅いっぱいに広がるので, HTML では幅を指定する
  drawing(width: 16cm, timeliney.timeline(
    show-grid: true,
    {
      import timeliney: *

      headerline(group(([*2027 年*], 6)))
      headerline(..("1 月", "2 月", "3 月", "4 月", "5 月", "6 月").map(m => group(([*#m*], 1))))

      taskgroup(
        title: [*企画*],
        content: text(9pt, white)[*企画チーム*],
        style: (stroke: 14pt + black),
        {
          task("市場調査", (from: 0, to: 1.5, content: text(8pt)[完了]), style: (stroke: 13pt + gray))
          task("要件定義", (from: 1, to: 2, content: text(8pt)[完了]), style: (stroke: 13pt + gray))
        },
      )

      taskgroup(title: [*開発*], {
        task("設計", (1.5, 2.5), style: (stroke: 2pt + gray))
        task("実装", (2, 4.5), style: (stroke: 2pt + gray))
        task("テスト", (3.5, 5), style: (stroke: 2pt + gray))
      })

      taskgroup(title: [*リリース*], {
        task("ベータ版公開", (4.5, 5.5), style: (stroke: 2pt + gray))
        task("正式リリース", (5.5, 6), style: (stroke: 2pt + gray))
      })

      milestone(
        at: 2,
        style: (stroke: (dash: "dashed")),
        align(center)[*要件確定*\ 2 月末],
      )

      milestone(
        at: 5.5,
        style: (stroke: (dash: "dashed")),
        align(center)[*正式リリース*\ 6 月中旬],
      )
    },
  )),
  caption: [新サービス開発プロジェクトの進行],
)

= rubby

// rubby は HTML 出力では無視されるので, HTML では <ruby> 要素を使う
#let rubby-ruby = rubby.get-ruby()
#let ruby(rt, base) = context if target() == "html" {
  html.ruby[#base#html.rt(rt)]
} else {
  rubby-ruby(rt, base)
}

#quote(
  block: true,
  attribution: [芥川龍之介「#link("https://www.aozora.gr.jp/cards/000879/files/127_15260.html")[羅生門]」],
)[
  　ある日の暮方の事である。一人の#ruby[げにん][下人]が、#ruby[らしょうもん][羅生門]の下で雨やみを待っていた。

  　広い門の下には、この男のほかに誰もいない。ただ、所々#ruby[にぬり][丹塗]の#ruby[は][剥]げた、大きな#ruby[まるばしら][円柱]に、#ruby[きりぎりす][蟋蟀]が一匹とまっている。#ruby[らしょうもん][羅生門]が、#ruby[すざくおおじ][朱雀大路]にある以上は、この男のほかにも、雨やみをする#ruby[いちめがさ][市女笠]や#ruby[もみえぼし][揉烏帽子]が、もう二三人はありそうなものである。それが、この男のほかには誰もいない。
]

= fretwork

#figure(
  drawing(fretwork.tab(theme: fretwork.theme(font: "DejaVu Sans"), ```
  |: @E5 e 0/6 0/6 {PM: 0/6 0/6} 3/6 0/6 5/6 3/6 :|
   | @A5 e 7/3 9/3b 7/3 9/3 q 9/2v 7/3
  ```)),
  caption: [ギターのタブ譜],
)

= zebraw

// zebraw の HTML 出力に必要な CSS と JavaScript はこの節の中だけで読み込む
#[
  #show: zebraw.zebraw-init

  // ダークモードでは Haita のコードブロックと同じ黒地にする
  #context if target() == "html" {
    html.style(
      ```css
      @media (prefers-color-scheme: dark) {
        .expressive-code {
          --ec-codeBg: #000 !important;
          --ec-codeFg: oklch(97% 0 0) !important;
          --ec-gutterBg: #000 !important;
          --ec-copyBg: oklch(27.4% .006 286.033) !important;
        }
        .expressive-code :is(.ec-header, .ec-ext) { background: #000 !important; }
        /* コピーボタンのアイコンは黒で固定されているので, 明るい色のアイコンに差し替える */
        .expressive-code .copy-button {
          background-image: url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='%23f5f5f5' stroke-width='1.75' stroke-linecap='round' stroke-linejoin='round'%3E%3Cpath d='M3 19a2 2 0 0 1-1-2V3a2 2 0 0 1 1-1h13a2 2 0 0 1 2 1'/%3E%3Crect x='6' y='5' width='16' height='18' rx='1.6' ry='1.6'/%3E%3C/svg%3E") !important;
        }
        .expressive-code .ec-line.highlight { --lineBg: oklch(30% .04 180) !important; background: oklch(30% .04 180) !important; }
        .expressive-code .ec-comment { background: oklch(24% .03 180) !important; }
      }
      ```.text,
    )
  }

  #zebraw.zebraw(
    header: [*monte_carlo.py*],
    // ファイル名で言語は分かるので, コピーボタンと重なる言語表示は消す
    lang: false,
    highlight-lines: (
      (7, [四分円の内側に入ったかを判定する]),
      (9, $pi approx 4 dot N_"in" / N$),
    ),
    ```python
    import random

    def estimate_pi(n):
        inside = 0
        for _ in range(n):
            x, y = random.random(), random.random()
            if x * x + y * y <= 1:
                inside += 1
        return 4 * inside / n

    print(estimate_pi(10000))
    ```,
  )
]

= alchemist

#figure(
  drawing(alchemist.skeletize({
    import alchemist: *
    cycle(6, {
      single()
      double()
      single()
      double()
      // アセトキシ基 (-O-CO-CH3)
      branch({
        single()
        fragment("O")
        single(relative: -60deg)
        branch({
          double(relative: -60deg)
          fragment("O")
        })
        single(relative: 60deg)
        fragment("CH_3")
      })
      single()
      // カルボキシ基 (-COOH)
      branch({
        single()
        branch({
          double(relative: 60deg)
          fragment("O")
        })
        single(relative: -60deg)
        fragment("OH")
      })
      double()
    })
  })),
  caption: [アセチルサリチル酸 (アスピリン) の構造式],
)
