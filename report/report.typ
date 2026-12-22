// PhishCheck - Editorial Edition (print/risograph palette + bold geometry)
#let cream = rgb("#f4efe4")
#let paper = rgb("#fbf9f3")
#let ink = rgb("#121210")
#let muted = rgb("#55524b")
#let red = rgb("#de3c2a")
#let red-soft = rgb("#fbe4e0")
#let gold = rgb("#f2bf26")
#let gold-soft = rgb("#fcf1c9")
#let pine = rgb("#165940")
#let pine-soft = rgb("#e1efe9")
#let rule-c = rgb("#cbc3b4")

// --- Funky print-editorial vector helpers ---
#let starburst(label, sub: "", fill-c: gold, text-c: ink, r-out: 30pt, r-in: 22pt, points: 14, ang: -10deg) = {
  let pts = ()
  for i in range(points * 2) {
    let a = i * 360deg / (points * 2)
    let r = if calc.rem(i, 2) == 0 { r-out } else { r-in }
    pts.push((r-out + r * calc.cos(a), r-out + r * calc.sin(a)))
  }
  rotate(ang, box(width: r-out * 2, height: r-out * 2)[
    #polygon(fill: fill-c, stroke: 1.4pt + ink, ..pts)
    #place(center + horizon, align(center)[
      #text(font: "IBM Plex Mono", size: 8.6pt, weight: "bold", fill: text-c)[#label]
      #if sub != "" [
        #v(-2pt)
        #text(font: "IBM Plex Mono", size: 5.5pt, weight: "bold", fill: text-c)[#upper(sub)]
      ]
    ])
  ])
}

#let stamp(txt, c: red, ang: -4deg, bg: white) = box(
  baseline: 1.5pt,
  inset: (x: 1pt, y: 0pt),
  rotate(ang, reflow: true, box(
    fill: bg,
    stroke: 1.2pt + c,
    inset: (x: 5.5pt, y: 2pt),
    radius: 1.5pt,
    text(font: "IBM Plex Mono", size: 6.7pt, weight: "bold", fill: c, tracking: 0.08em)[#upper(txt)],
  )),
)

#let zigzag(width: 100%, step: 8pt, amp: 3.5pt, c: ink, lw: 1.0pt) = {
  layout(size => {
    let w = size.width
    let n = calc.max(4, int(w / step))
    let dx = w / n
    let pts = ()
    for i in range(n + 1) {
      pts.push((i * dx, if calc.rem(i, 2) == 0 { 0pt } else { amp }))
    }
    box(width: w, height: amp + 1pt)[
      #place(top + left, polygon(fill: none, stroke: lw + c, ..pts))
    ]
  })
}

#let ticket(body, bg: paper, shadow: ink, pad-x: 12pt, pad-y: 10pt, label: none, label-bg: gold, label-c: ink, ang: 0deg) = block(
  width: 100%,
  breakable: false,
  above: if label != none { 14pt } else { 8pt },
  below: 9pt,
)[
  #place(dx: 3.2pt, dy: 3.2pt, block(width: 100%, fill: shadow, inset: (x: pad-x, y: pad-y))[#hide(body)])
  #block(
    width: 100%,
    fill: bg,
    stroke: 1.2pt + ink,
    inset: (x: pad-x, y: pad-y),
  )[#body]
  #if label != none {
    place(top + left, dx: 10pt, dy: -8.5pt, rotate(ang, box(
      fill: label-bg, stroke: 1.1pt + ink, inset: (x: 7pt, y: 2.5pt),
    )[#text(font: "IBM Plex Mono", size: 6.6pt, weight: "bold", fill: label-c, tracking: 0.07em)[#upper(label)]]))
  }
]

#let code-tag(txt) = box(
  fill: rgb("#ebe5d7"),
  stroke: 0.5pt + rule-c,
  inset: (x: 3.5pt, y: 1pt),
  baseline: 0.8pt,
  text(font: "IBM Plex Mono", size: 7.6pt, fill: ink)[#txt],
)

#let plate(num, path, caption, width: 100%, tab-c: ink) = figure(
  block(width: width, breakable: false, above: 12pt)[
    #place(dx: 3.5pt, dy: 3.5pt, block(
      width: 100%, fill: ink, inset: 5pt,
      hide(image(path, width: 100%)),
    ))
    #block(
      width: 100%,
      fill: rgb("#fcfbf8"),
      stroke: 1.1pt + ink,
      inset: 5pt,
      image(path, width: 100%),
    )
    #place(top + left, dx: 0pt, dy: -11pt, box(
      fill: tab-c, inset: (x: 6pt, y: 2.5pt),
    )[#text(font: "IBM Plex Mono", size: 6.3pt, weight: "bold", fill: white, tracking: 0.07em)[FIG. #num]])
  ],
  caption: text(font: "IBM Plex Mono", size: 7.2pt, fill: muted)[#caption],
  supplement: none,
)

#let shape-marker(idx) = {
  if idx == 1 {
    box(width: 14pt, height: 14pt, fill: red, stroke: 1pt + ink)
  } else if idx == 2 {
    circle(radius: 7pt, fill: gold, stroke: 1pt + ink)
  } else if idx == 3 {
    rotate(45deg, box(width: 10pt, height: 10pt, fill: pine, stroke: 1pt + ink))
  } else if idx == 4 {
    polygon(fill: red, stroke: 1pt + ink, (7pt, 0pt), (14pt, 13pt), (0pt, 13pt))
  } else if idx == 5 {
    box(width: 14pt, height: 14pt, radius: (top-left: 14pt, top-right: 14pt), fill: gold, stroke: 1pt + ink)
  } else if idx == 6 {
    circle(radius: 7pt, fill: pine, stroke: 1pt + ink)
  } else if idx == 7 {
    rotate(45deg, box(width: 10pt, height: 10pt, fill: gold, stroke: 1pt + ink))
  } else {
    box(width: 14pt, height: 14pt, fill: ink)
  }
}

#set document(
  title: "PhishCheck — Editorial Edition",
  author: ("Khawaja Muhammad Ali", "Mehboob ul Qadri"),
)

#set page(
  paper: "a4",
  margin: (top: 20mm, bottom: 18mm, left: 18mm, right: 18mm),
  fill: cream,
  header: context {
    if counter(page).get().first() > 1 [
      #grid(
        columns: (auto, 1fr, auto),
        align: horizon,
        gutter: 10pt,
        text(font: "IBM Plex Serif", size: 8.5pt, weight: "bold", fill: ink)[PhishCheck],
        line(length: 100%, stroke: 0.7pt + ink),
        text(font: "IBM Plex Mono", size: 6.7pt, fill: muted, tracking: 0.06em)[EDITORIAL ED. · BSCS-14D],
      )
    ]
  },
  footer: context {
    if counter(page).get().first() > 1 [
      #line(length: 100%, stroke: 0.7pt + ink)
      #v(2pt)
      #grid(
        columns: (1fr, auto, 1fr),
        align: horizon,
        text(font: "IBM Plex Mono", size: 6.6pt, fill: muted)[ALI & QADRI · UCI 327],
        box(fill: ink, inset: (x: 7pt, y: 2pt))[
          #text(font: "IBM Plex Mono", size: 6.8pt, fill: gold, weight: "bold")[P. #counter(page).display("01")]
        ],
        align(right, text(font: "IBM Plex Mono", size: 6.6pt, fill: muted)[INSTRUCTOR: I. T. BHATTI]),
      )
    ]
  },
)

#set text(font: "IBM Plex Sans", size: 9.2pt, fill: ink, lang: "en")
#set par(leading: 0.62em, spacing: 0.78em)
#set heading(numbering: "01")

#show heading.where(level: 1): it => {
  v(10pt)
  block(breakable: false)[
    #grid(
      columns: (auto, auto, 1fr),
      align: (left + bottom, left + horizon, left + horizon),
      gutter: 8pt,
      text(font: "IBM Plex Serif", size: 22pt, weight: "bold", fill: red)[#counter(heading).display("01")],
      shape-marker(counter(heading).get().first()),
      text(font: "IBM Plex Serif", size: 15.5pt, weight: "bold", tracking: -0.015em, fill: ink)[#it.body],
    )
    #v(-1pt)
    #line(length: 100%, stroke: 1.4pt + ink)
  ]
  v(5pt)
}

// ==================== PAGE 1: POSTER EDITORIAL COVER ====================
#page(margin: 0mm, fill: cream)[
  // Funky Bauhaus geometric backdrop shapes
  #place(top + right, dx: -16mm, dy: 24mm, box(width: 68mm, height: 68mm, radius: (bottom-left: 68mm), fill: red, stroke: 1.6pt + ink))
  #place(top + right, dx: -6mm, dy: 72mm, circle(radius: 17mm, fill: gold, stroke: 1.6pt + ink))
  #place(top + right, dx: -62mm, dy: 76mm, rotate(28deg, box(width: 24mm, height: 24mm, fill: pine, stroke: 1.6pt + ink)))
  #place(top + left, dx: -10mm, dy: 192mm, rotate(-9deg, rect(width: 235mm, height: 14mm, fill: ink)))
  #place(top + left, dx: 18mm, dy: 195.5mm, rotate(-9deg, text(
    font: "IBM Plex Mono", size: 8.6pt, weight: "bold", fill: gold, tracking: 0.14em
  )[URLS · TLS · DOM · RANDOM FOREST · SVM · MLP · LOGISTIC REGRESSION · LIVE APP]))

  // Rotated starburst seal
  #place(top + right, dx: -24mm, dy: 112mm, starburst("96.95%", sub: "cv acc", fill-c: gold, r-out: 22mm, r-in: 17mm, points: 14, ang: 9deg))

  // Top newspaper masthead bar
  #pad(x: 18mm, top: 14mm)[
    #line(length: 100%, stroke: 2pt + ink)
    #v(3pt)
    #grid(
      columns: (auto, 1fr, auto),
      text(font: "IBM Plex Mono", size: 7.4pt, weight: "bold", fill: ink, tracking: 0.08em)[ISSUE 01 · DECEMBER 2026],
      align(center, text(font: "IBM Plex Mono", size: 7.4pt, fill: red, weight: "bold", tracking: 0.12em)[✦ MACHINE LEARNING REPORT ✦]),
      text(font: "IBM Plex Mono", size: 7.4pt, weight: "bold", fill: ink, tracking: 0.08em)[CLASS BSCS-14D],
    )
    #v(3pt)
    #line(length: 100%, stroke: 0.9pt + ink)

    #v(18mm)

    // Oversized stacked poster headline with tilted vermilion slash
    #text(font: "IBM Plex Mono", size: 8pt, weight: "bold", fill: pine, tracking: 0.12em)[SUPERVISED BINARY CLASSIFICATION]
    #v(6pt)
    #text(font: "IBM Plex Serif", size: 74pt, weight: "bold", tracking: -0.04em, fill: ink)[Phish]
    #v(-20pt)
    #box[
      #place(dx: -4pt, dy: 30pt, rotate(-2deg, rect(width: 225pt, height: 32pt, fill: gold)))
      #text(font: "IBM Plex Serif", size: 74pt, weight: "bold", tracking: -0.04em, fill: ink)[Check]
    ]

    #v(14pt)
    #box(width: 108mm)[
      #text(font: "IBM Plex Serif", size: 15pt, style: "italic", fill: muted)[
        Spotting fraudulent URLs before static blocklists catch up — from UCI benchmarks to a live Flask scanner.
      ]
    ]

    #v(10pt)
    #stamp("Editorial Edition", c: red, ang: -4deg, bg: cream) #h(8pt)
    #stamp("11,055 URLs", c: pine, ang: 3deg, bg: cream) #h(8pt)
    #stamp("0.9945 AUC", c: ink, ang: -2deg, bg: gold)
  ]

  // Bottom colophon ticket table
  #place(bottom + left, dx: 18mm, dy: -16mm, box(width: 174mm)[
    #zigzag(c: ink, amp: 4pt, step: 7pt, lw: 1.1pt)
    #v(6pt)
    #ticket(bg: paper, pad-x: 14pt, pad-y: 12pt)[
      #grid(
        columns: (1.2fr, 1pt, 1fr, 1pt, 0.75fr),
        gutter: 12pt,
        align: horizon,
        [
          #text(font: "IBM Plex Mono", size: 6.4pt, fill: red, weight: "bold", tracking: 0.08em)[BYLINE]
          #v(3pt)
          #text(font: "IBM Plex Serif", size: 11.2pt, weight: "bold")[Khawaja Muhammad Ali]\
          #text(font: "IBM Plex Serif", size: 11.2pt, weight: "bold")[Mehboob ul Qadri]
        ],
        rect(width: 0.8pt, height: 32pt, fill: ink),
        [
          #text(font: "IBM Plex Mono", size: 6.4pt, fill: pine, weight: "bold", tracking: 0.08em)[INSTRUCTOR]
          #v(3pt)
          #text(font: "IBM Plex Serif", size: 11.2pt, weight: "bold")[Iram Tariq Bhatti]\
          #text(font: "IBM Plex Mono", size: 7.4pt, fill: muted)[BSCS-14D]
        ],
        rect(width: 0.8pt, height: 32pt, fill: ink),
        [
          #text(font: "IBM Plex Mono", size: 6.4pt, fill: ink, weight: "bold", tracking: 0.08em)[SOURCE]
          #v(3pt)
          #text(font: "IBM Plex Mono", size: 7.2pt)[github.com/\ KM-Alee/\ phishcheck]
        ],
      )
    ]
  ])
]

// ==================== PAGE 2: PREMISE & DATA ====================
= The Brief

Static URL blocklists only block scams *after* someone gets caught. New phishing domains appear, steal passwords, and vanish before lists update. *PhishCheck* catches structural and page-level clues automatically and ships the result as a working local scanner.

#v(12pt)
// Stepped ticket flow diagram
#grid(
  columns: (1fr, 28pt, 1fr),
  align: horizon,
  ticket(bg: pine-soft, pad-x: 11pt, pad-y: 10pt, label: "Phase 01 · Notebook", label-bg: pine, label-c: white, ang: -1.5deg)[
    Train and compare Logistic Regression, Random Forest, SVM (RBF), and MLP on UCI 327. Check duplicates, tune cutoff, save models.
  ],
  align(center, rotate(-8deg, box(fill: gold, stroke: 1.2pt + ink, inset: 5pt)[
    #text(font: "IBM Plex Mono", size: 12pt, weight: "bold")[→]
  ])),
  ticket(bg: red-soft, pad-x: 11pt, pad-y: 10pt, label: "Phase 02 · Flask App", label-bg: red, label-c: white, ang: 1.5deg)[
    Extract real URL, TLS, and DOM signals safely, show risk against the tuned cutoff, and explain each clue without faking dead APIs.
  ],
)

= Dataset & Field Notes

The UCI Phishing Websites dataset (ID 327) holds *11,055 URLs*, *30 integer features* in #code-tag("{-1, 0, 1}"), and zero missing values.

#v(4pt)
// Bold printed proportional bar
#block(width: 100%, stroke: 1.2pt + ink)[
  #grid(
    columns: (55.7fr, 1.4pt, 44.3fr),
    rect(width: 100%, height: 24pt, fill: pine, align(left + horizon, pad(left: 10pt)[
      #text(font: "IBM Plex Mono", size: 7.8pt, fill: white, weight: "bold")[6,157 LEGIT · 55.7%]
    ])),
    rect(width: 100%, height: 24pt, fill: ink),
    rect(width: 100%, height: 24pt, fill: red, align(right + horizon, pad(right: 10pt)[
      #text(font: "IBM Plex Mono", size: 7.8pt, fill: white, weight: "bold")[4,898 PHISHING · 44.3%]
    ])),
  )
]

#v(6pt)
Four quick checks before modeling reshaped the whole pipeline:

#grid(
  columns: (1fr, 1fr),
  gutter: 12pt,
  ticket(bg: paper, pad-x: 10pt, pad-y: 9pt)[
    #stamp("01 · Label flip", c: pine, ang: -2deg, bg: pine-soft)
    #v(4pt)
    Raw #code-tag("1") is legit and #code-tag("-1") is phishing. Verified via SSL state and flipped so *1 = phishing*.
  ],
  ticket(bg: gold-soft, pad-x: 10pt, pad-y: 9pt)[
    #stamp("02 · 5,206 dupes", c: red, ang: 2deg, bg: white)
    #v(4pt)
    Nearly half the file repeats. Re-tested every classifier on the *5,849 unique URLs* to expose repeat inflation.
  ],
  ticket(bg: paper, pad-x: 10pt, pad-y: 9pt)[
    #stamp("03 · URL_Length", c: ink, ang: 1.5deg, bg: gold)
    #v(4pt)
    #code-tag("-1") covers 81% of rows — meaning *short* URLs (< 54 chars), not long ones. Saved us from flipping live scores.
  ],
  ticket(bg: paper, pad-x: 10pt, pad-y: 9pt)[
    #stamp("04 · Redirect", c: pine, ang: -1.5deg, bg: white)
    #v(4pt)
    ARFF only contains #code-tag("0") (88%) and #code-tag("1") (12%), never #code-tag("-1"). Matched our extractor exactly.
  ],
)

#v(2pt)
#ticket(bg: ink, shadow: red, pad-x: 14pt, pad-y: 11pt, label: "Editor's note", label-bg: gold, label-c: ink, ang: -2deg)[
  #text(font: "IBM Plex Serif", size: 10.6pt, style: "italic", fill: cream)[
    "Inspecting raw distributions beat trusting the README — it caught a silent feature flip and \~2% of duplicate leakage before a single model shipped."
  ]
]

#pagebreak()

// ==================== PAGE 3: MODEL COMPARISON ====================
= Four Models, Head to Head

Stratified 80/20 split (8,844 train / 2,211 test) with 5-fold stratified CV. All scaling stays inside pipelines to prevent leakage; RBF SVM uses #code-tag("CalibratedClassifierCV") for clean probabilities.

#block(width: 100%, stroke: 1.3pt + ink, fill: paper)[
  #table(
    columns: (2.1fr, 0.8fr, 0.8fr, 0.8fr, 0.8fr, 0.85fr),
    inset: (x: 7pt, y: 6pt),
    align: (left, right, right, right, right, right),
    stroke: (x: none, y: 0.6pt + ink),
    fill: (x, y) => if y == 0 { ink } else if y == 1 { gold-soft } else { paper },
    table.header(
      text(font: "IBM Plex Mono", fill: gold, weight: "bold", size: 7.4pt)[MODEL · FULL 30 (CV)],
      text(font: "IBM Plex Mono", fill: white, weight: "bold", size: 7.4pt)[ACC],
      text(font: "IBM Plex Mono", fill: white, weight: "bold", size: 7.4pt)[PREC],
      text(font: "IBM Plex Mono", fill: white, weight: "bold", size: 7.4pt)[REC],
      text(font: "IBM Plex Mono", fill: white, weight: "bold", size: 7.4pt)[F1],
      text(font: "IBM Plex Mono", fill: white, weight: "bold", size: 7.4pt)[AUC],
    ),
    [*Random Forest* #h(5pt) #stamp("Winner", c: red, ang: -3deg, bg: white)], [*0.9695*], [*0.9699*], [*0.9609*], [*0.9654*], [*0.9945*],
    [MLP (64, 32)], [0.9573], [0.9524], [0.9512], [0.9518], [0.9926],
    [SVM (RBF)], [0.9547], [0.9574], [0.9395], [0.9483], [0.9888],
    [Logistic Regression], [0.9282], [0.9294], [0.9068], [0.9180], [0.9787],
  )
]

#v(14pt)
#plate("01", "assets/fig_cv.svg", [Five-fold stratified CV on the full 30-feature split (y-axis zoomed to 0.88–1.015).], width: 92%, tab-c: red)

#v(6pt)
#zigzag(c: rule-c, amp: 3pt, step: 7pt, lw: 0.9pt)
#v(4pt)

*After removing 5,206 duplicate rows (5,849 unique URLs):* every model drops \~2 points. Random Forest and SVM finish nearly tied; MLP loses the most (-3.0 points).
#v(3pt)

#block(width: 100%, stroke: 1.3pt + ink, fill: paper)[
  #table(
    columns: (2.1fr, 0.8fr, 0.8fr, 0.8fr, 0.8fr, 0.85fr),
    inset: (x: 7pt, y: 5.5pt),
    align: (left, right, right, right, right, right),
    stroke: (x: none, y: 0.6pt + ink),
    fill: (x, y) => if y == 0 { pine } else if y == 1 { pine-soft } else { paper },
    table.header(
      text(font: "IBM Plex Mono", fill: white, weight: "bold", size: 7.4pt)[MODEL · UNIQUE ROWS],
      text(font: "IBM Plex Mono", fill: white, weight: "bold", size: 7.4pt)[ACC],
      text(font: "IBM Plex Mono", fill: white, weight: "bold", size: 7.4pt)[PREC],
      text(font: "IBM Plex Mono", fill: white, weight: "bold", size: 7.4pt)[REC],
      text(font: "IBM Plex Mono", fill: white, weight: "bold", size: 7.4pt)[F1],
      text(font: "IBM Plex Mono", fill: white, weight: "bold", size: 7.4pt)[AUC],
    ),
    [*Random Forest*], [*0.9485*], [*0.9554*], [0.9444], [*0.9499*], [*0.9888*],
    [SVM (RBF)], [0.9468], [0.9469], [*0.9503*], [0.9486], [0.9862],
    [MLP (64, 32)], [0.9268], [0.9310], [0.9271], [0.9290], [0.9813],
    [Logistic Regression], [0.9190], [0.9260], [0.9162], [0.9211], [0.9758],
  )
]

#pagebreak()

// ==================== PAGE 4: THRESHOLD & SIGNALS ====================
= Tuning the Cutoff

Letting a scam through hurts far more than warning on a safe page. Tuned strictly on out-of-fold #code-tag("X_train") probabilities, we moved Random Forest's cutoff from *0.50 → 0.28*.

#v(6pt)
// Funky chunky printed stat-ticker strip with a rotated starburst
#grid(
  columns: (1fr, 1fr, 1fr, auto),
  gutter: 10pt,
  align: horizon,
  ticket(bg: paper, pad-x: 10pt, pad-y: 8pt)[
    #text(font: "IBM Plex Mono", size: 6.4pt, fill: muted)[RECALL @ 0.28]\
    #text(font: "IBM Plex Serif", size: 22pt, weight: "bold", fill: pine)[97.9%]
  ],
  ticket(bg: paper, pad-x: 10pt, pad-y: 8pt)[
    #text(font: "IBM Plex Mono", size: 6.4pt, fill: muted)[PRECISION @ 0.28]\
    #text(font: "IBM Plex Serif", size: 22pt, weight: "bold", fill: ink)[95.3%]
  ],
  ticket(bg: red-soft, pad-x: 10pt, pad-y: 8pt)[
    #text(font: "IBM Plex Mono", size: 6.4pt, fill: red)[MISSED PHISHING]\
    #text(font: "IBM Plex Serif", size: 22pt, weight: "bold", fill: red)[32 → 21]
  ],
  starburst("-34%", sub: "missed fn", fill-c: red, text-c: white, r-out: 27pt, r-in: 21pt, points: 12, ang: 7deg),
)

#v(12pt)
#plate("02", "assets/fig_roc_cm.svg", [Test ROC zoom (left) and Random Forest confusion matrices before vs. after tuning.], width: 98%, tab-c: ink)

#v(6pt)
= What Drives the Verdict

Just two signals carry *57.8%* of Random Forest's split weight: #code-tag("SSLfinal_State") (0.3211) and #code-tag("URL_of_Anchor") (0.2568). Phishing pages consistently pair weak TLS with dead or off-domain anchors.

#v(12pt)
#plate("03", "assets/fig_importance.svg", [Top 10 Gini importances from the full 30-feature Random Forest.], width: 92%, tab-c: pine)

#pagebreak()

// ==================== PAGE 5: HONEST SUBSETS ====================
= Dropping the Dead APIs

Nine UCI columns rely on dead or paid lookups (like Alexa rank and PageRank). Instead of faking defaults, we crossed them out and trained two honest subset models:

#v(4pt)
#for (i, name) in (
  "web_traffic (Alexa dead)", "Page_Rank", "Google_Index",
  "age_of_domain", "Domain_registeration_length", "DNSRecord",
  "Links_pointing_to_page", "Statistical_report", "Abnormal_URL",
).enumerate() {
  let a = if calc.rem(i, 3) == 0 { -1.5deg } else if calc.rem(i, 3) == 1 { 1deg } else { -0.5deg }
  box(baseline: 1pt, inset: (x: 2.5pt, y: 2.5pt), rotate(a, reflow: true,
    box(fill: red-soft, stroke: 0.9pt + red, inset: (x: 6pt, y: 2.5pt))[
      #text(font: "IBM Plex Mono", size: 7pt, fill: red, weight: "semibold")[#strike[#name]]
    ]
  ))
}

#v(10pt)
#block(width: 100%, stroke: 1.3pt + ink, fill: paper)[
  #table(
    columns: (0.95fr, 1.85fr, 0.72fr, 0.78fr, 0.78fr, 0.78fr, 0.85fr),
    inset: (x: 6.5pt, y: 6.5pt),
    align: (left, left, right, right, right, right, right),
    stroke: (x: none, y: 0.6pt + ink),
    fill: (x, y) => if y == 0 { ink } else if y == 1 { pine-soft } else { paper },
    table.header(
      text(font: "IBM Plex Mono", fill: gold, weight: "bold", size: 7.3pt)[SUBSET],
      text(font: "IBM Plex Mono", fill: white, weight: "bold", size: 7.3pt)[WINNER / CUTOFF],
      text(font: "IBM Plex Mono", fill: white, weight: "bold", size: 7.3pt)[CV F1],
      text(font: "IBM Plex Mono", fill: white, weight: "bold", size: 7.3pt)[ACC],
      text(font: "IBM Plex Mono", fill: white, weight: "bold", size: 7.3pt)[REC],
      text(font: "IBM Plex Mono", fill: white, weight: "bold", size: 7.3pt)[AUC],
      text(font: "IBM Plex Mono", fill: white, weight: "bold", size: 7.3pt)[DEDUP],
    ),
    [*`live_21`*], [Random Forest (0.30)], [*0.9427*], [0.9335], [0.9531], [0.9882], [0.9386],
    [*`url_10`*], [Random Forest (0.23)], [0.8889], [0.8666], [0.9327], [0.9580], [0.8931],
  )
]

#v(8pt)
#grid(
  columns: (1fr, 1fr),
  gutter: 14pt,
  ticket(bg: pine-soft, pad-x: 11pt, pad-y: 10pt, label: "Primary · live_21", label-bg: pine, label-c: white, ang: -1.5deg)[
    Runs whenever a page responds: URL shape, live OS-verified TLS check, and 11 HTML/DOM signals.
  ],
  ticket(bg: paper, pad-x: 11pt, pad-y: 10pt, label: "Fallback · url_10", label-bg: ink, label-c: gold, ang: 1.5deg)[
    Runs instantly on unreachable, dead, or zero-day hosts using URL shape + TLS state only.
  ],
)

#v(10pt)
#ticket(bg: gold-soft, shadow: red, pad-x: 13pt, pad-y: 11pt, label: "Quirk flag (honest handling)", label-bg: red, label-c: white, ang: -1deg)[
  Every #code-tag("Prefix_Suffix = 1") row in UCI is labeled legitimate, so a URL-only score can under-weight rare tricks like an unhyphenated IP host. We leave the model's probability untouched and flag a caution badge whenever any of these show up:
  #v(5pt)
  #stamp("IP host", c: ink, ang: -2deg, bg: white) #h(6pt)
  #stamp("@ symbol", c: ink, ang: 2deg, bg: white) #h(6pt)
  #stamp("extra // redirect", c: ink, ang: -1.5deg, bg: white) #h(6pt)
  #stamp("https in domain", c: ink, ang: 1.5deg, bg: white)
]

#v(8pt)
#grid(
  columns: (1fr, 1fr, 1fr),
  gutter: 10pt,
  ticket(bg: paper, pad-x: 9pt, pad-y: 8pt)[
    #text(font: "IBM Plex Mono", size: 7pt, fill: pine, weight: "bold")[◆ MODERN TLS]
    #v(2pt)
    #text(size: 8.3pt)[Checks OS-trusted chains instead of UCI's old 2-year cert rule (certs rotate in 90 days).]
  ],
  ticket(bg: paper, pad-x: 9pt, pad-y: 8pt)[
    #text(font: "IBM Plex Mono", size: 7pt, fill: ink, weight: "bold")[● SSRF GUARD]
    #v(2pt)
    #text(size: 8.3pt)[Blocks loopback, private, and link-local IPs before fetching and after redirects.]
  ],
  ticket(bg: paper, pad-x: 9pt, pad-y: 8pt)[
    #text(font: "IBM Plex Mono", size: 7pt, fill: red, weight: "bold")[▲ 14.4 MB]
    #v(2pt)
    #text(size: 8.3pt)[Model bundle compressed from 87 MB (`compress=3`) for quick startup and clean git.]
  ],
)

#pagebreak()

// ==================== PAGE 6: LIVE APP DEMO ====================
= Live Flask Scanner

The app (#code-tag("app/app.py"), #code-tag("app/extractor.py")) runs locally with zero external frontend dependencies. Pick #stamp("Auto", c: pine, ang: -1deg, bg: pine-soft), #stamp("Fast", c: ink, ang: 1deg, bg: paper), or #stamp("Offline", c: ink, ang: -1deg, bg: paper), compare risk against the threshold bar, and read per-signal impact from a companion Logistic Regression.

#v(14pt)
#grid(
  columns: (1fr, 1fr),
  gutter: 14pt,
  plate("04", "assets/app_phish.png", [Unreachable scam sample: falls back to `url_10` and flags *78.4%* risk (above the 23% cutoff).], width: 100%, tab-c: red),
  plate("05", "assets/app_github.png", [Live scan of `github.com`: HTTP 200, 21 real signals, clears at *0.3%* risk.], width: 100%, tab-c: pine),
)

#v(16pt)
#plate("06", "assets/app_bench.png", [Benchmarks tab rendered directly from `models/metrics.json`.], width: 84%, tab-c: ink)

#pagebreak()

// ==================== PAGE 7: LIMITS & WRAP UP ====================
= Limits & What's Next

#grid(
  columns: (1fr, 1fr),
  column-gutter: 14pt,
  row-gutter: 14pt,
  ticket(bg: red-soft, pad-x: 11pt, pad-y: 10pt, label: "2012 Dataset", label-bg: red, label-c: white, ang: -1deg)[
    Modern scams routinely use free HTTPS certs. Retraining on fresh PhishTank, OpenPhish, and Tranco data is the top upgrade.
  ],
  ticket(bg: paper, pad-x: 11pt, pad-y: 10pt, label: "Static HTML", label-bg: ink, label-c: white, ang: 1deg)[
    No JavaScript execution means client-rendered login forms look sparser than in a real browser.
  ],
  ticket(bg: paper, pad-x: 11pt, pad-y: 10pt, label: "No Domain Age", label-bg: gold, label-c: ink, ang: 1deg)[
    Skipping WHOIS age and traffic keeps scans fast and honest, trading \~2–4% accuracy vs. all 30 features.
  ],
  ticket(bg: pine-soft, pad-x: 11pt, pad-y: 10pt, label: "Cloud Ready", label-bg: pine, label-c: white, ang: -1deg)[
    Simple to deploy behind Gunicorn or package in an AWS Lambda / API Gateway container.
  ],
)

#v(8pt)
= The Takeaway

#ticket(bg: ink, shadow: gold, pad-x: 16pt, pad-y: 14pt)[
  #text(font: "IBM Plex Serif", size: 12pt, fill: cream)[
    Classical ML handles tabular phishing detection cleanly and cheaply. *Random Forest hits 0.9695 CV accuracy* (*0.9485 deduplicated*), out-of-fold threshold tuning cuts missed phishing by *34%*, and honest observable-only subsets make the live Flask scanner actually useful.
  ]
]

#v(12pt)
#zigzag(c: ink, amp: 3.5pt, step: 7pt, lw: 1pt)
#v(10pt)

#ticket(bg: paper, pad-x: 14pt, pad-y: 12pt, label: "References", label-bg: ink, label-c: gold, ang: -1deg)[
  #set text(size: 8.4pt, fill: muted)
  + Mohammad, R. M., Thabtah, F., & McCluskey, L. (2015). *Phishing Websites* [Dataset]. UCI Machine Learning Repository, ID 327.
  + Mohammad, R. M., Thabtah, F., & McCluskey, L. (2012). An assessment of features related to phishing websites using an automated technique. *ICITST*.
  + Pedregosa, F. et al. (2011). Scikit-learn: Machine Learning in Python. *JMLR*, 12, 2825–2830.
  + Code, notebook, models, report, and demo video: #code-tag("github.com/KM-Alee/phishcheck").
]
