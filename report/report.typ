// Theme palette: midnight slate, sea teal, warm coral, alabaster paper
#let navy = rgb("#13222e")
#let ink = rgb("#182026")
#let muted = rgb("#616b73")
#let line-c = rgb("#dcd7cc")
#let paper = rgb("#faf8f4")
#let teal = rgb("#0f6f58")
#let teal-bg = rgb("#e7f3ef")
#let teal-line = rgb("#b8dcd1")
#let coral = rgb("#c2410c")
#let coral-bg = rgb("#fdf0ea")
#let coral-line = rgb("#f1c7b4")
#let chip-bg = rgb("#f0ede6")

#set document(
  title: "PhishCheck: Phishing Website Detection",
  author: ("Khawaja Muhammad Ali", "Mehboob ul Qadri"),
)

#set page(
  paper: "a4",
  margin: (top: 20mm, bottom: 19mm, left: 19mm, right: 19mm),
  fill: white,
  header: context {
    if counter(page).get().first() > 1 [
      #grid(
        columns: (auto, 1fr, auto),
        align: (left + horizon, center + horizon, right + horizon),
        gutter: 8pt,
        box(fill: teal-bg, stroke: 0.6pt + teal-line, radius: 99pt, inset: (x: 7pt, y: 2.5pt))[
          #text(font: "IBM Plex Mono", size: 6.7pt, fill: teal, weight: "bold")[PHISHCHECK]
        ],
        line(length: 100%, stroke: 0.5pt + line-c),
        text(font: "IBM Plex Mono", size: 6.8pt, fill: muted)[BSCS-14D · ALI & QADRI],
      )
    ]
  },
  footer: context {
    if counter(page).get().first() > 1 [
      #grid(
        columns: (1fr, auto),
        align: (left + horizon, right + horizon),
        text(font: "IBM Plex Mono", size: 6.8pt, fill: muted)[UCI Phishing Websites · Classical ML],
        box(fill: chip-bg, radius: 99pt, inset: (x: 8pt, y: 2.5pt))[
          #text(font: "IBM Plex Mono", size: 6.8pt, fill: navy, weight: "bold")[#counter(page).display("1")]
        ],
      )
    ]
  },
)

#set text(font: "IBM Plex Sans", size: 9.4pt, fill: ink, lang: "en")
#set par(leading: 0.66em, spacing: 0.8em)
#set heading(numbering: "01")

// Section heading with circular teal number bubble
#show heading.where(level: 1): it => {
  v(11pt)
  block(breakable: false)[
    #grid(
      columns: (auto, 1fr),
      align: (left + horizon, left + horizon),
      gutter: 8pt,
      box(
        width: 21pt, height: 21pt, radius: 99pt,
        fill: navy,
        align(center + horizon)[
          #text(font: "IBM Plex Mono", size: 7.8pt, fill: white, weight: "bold")[#counter(heading).display("01")]
        ],
      ),
      [
        #text(size: 13pt, weight: "bold", tracking: -0.015em, fill: navy)[#it.body]
        #v(-2pt)
        #line(length: 100%, stroke: 0.7pt + line-c)
      ],
    )
  ]
  v(5pt)
}

#let pill(label, c: teal, bg: teal-bg, bd: teal-line) = box(
  fill: bg,
  stroke: 0.6pt + bd,
  radius: 99pt,
  inset: (x: 6.5pt, y: 2pt),
  baseline: 1pt,
  text(font: "IBM Plex Mono", size: 7.2pt, weight: "semibold", fill: c)[#label],
)

#let tag(label) = box(
  fill: chip-bg,
  radius: 5pt,
  inset: (x: 4.5pt, y: 1.5pt),
  baseline: 0.8pt,
  text(font: "IBM Plex Mono", size: 7.6pt, fill: navy)[#label],
)

// Rounded bubble callout with overlapping pill badge (placed after block so it sits on top)
#let bubble(badge, body, c: teal, bg: teal-bg, bd: teal-line) = block(
  width: 100%,
  breakable: false,
  above: 15pt,
  below: 9pt,
)[
  #block(
    width: 100%,
    fill: bg,
    stroke: 0.9pt + bd,
    radius: 12pt,
    inset: (x: 14pt, top: 14pt, bottom: 11pt),
  )[
    #set text(size: 8.9pt, fill: ink)
    #body
  ]
  #place(
    top + left,
    dx: 13pt,
    dy: -8pt,
    box(fill: c, radius: 99pt, inset: (x: 9pt, y: 3pt))[
      #text(font: "IBM Plex Mono", size: 6.7pt, weight: "bold", fill: white, tracking: 0.05em)[#upper(badge)]
    ],
  )
]

#let stat-bubble(value, label, c: teal, bg: paper) = block(
  width: 100%,
  fill: bg,
  stroke: 0.8pt + line-c,
  radius: 14pt,
  inset: (x: 10pt, y: 11pt),
  align(center)[
    #box(width: 7pt, height: 7pt, radius: 99pt, fill: c)
    #v(4pt)
    #text(font: "IBM Plex Mono", size: 15.5pt, weight: "bold", fill: navy)[#value]
    #v(1pt)
    #text(font: "IBM Plex Mono", size: 6.5pt, fill: muted, tracking: 0.06em)[#upper(label)]
  ],
)

#let fig(path, caption, width: 100%) = figure(
  block(
    width: width,
    radius: 10pt,
    clip: true,
    stroke: 0.7pt + line-c,
    fill: rgb("#fcfbf8"),
    inset: 5pt,
    image(path, width: 100%),
  ),
  caption: text(size: 7.9pt, fill: muted)[#caption],
)

// ==================== PAGE 1: COVER ====================
#page(margin: 0mm, fill: navy)[
  // Subtle geometric radar arcs & soft glow circles in background
  #place(top + right, dx: 55mm, dy: -45mm, circle(radius: 105mm, fill: rgb("#1a3342")))
  #place(top + right, dx: 28mm, dy: -18mm, circle(radius: 72mm, fill: none, stroke: 0.8pt + rgb("#2b5266")))
  #place(top + right, dx: 10mm, dy: 0mm, circle(radius: 48mm, fill: none, stroke: 0.8pt + rgb("#1f7a62")))
  #place(bottom + left, dx: -35mm, dy: 30mm, circle(radius: 70mm, fill: rgb("#0f6f58").transparentize(82%)))

  #pad(x: 22mm, top: 22mm, bottom: 20mm)[
    #grid(
      columns: (auto, 1fr, auto),
      align: horizon,
      box(fill: rgb("#1f7a62").transparentize(65%), stroke: 0.7pt + rgb("#41b394"), radius: 99pt, inset: (x: 10pt, y: 4pt))[
        #text(font: "IBM Plex Mono", size: 7.5pt, fill: rgb("#a7f3d0"), tracking: 0.08em, weight: "bold")[ML PROJECT REPORT]
      ],
      [],
      box(fill: rgb("#ffffff").transparentize(90%), stroke: 0.6pt + rgb("#ffffff").transparentize(78%), radius: 99pt, inset: (x: 10pt, y: 4pt))[
        #text(font: "IBM Plex Mono", size: 7.5pt, fill: rgb("#dbe4ea"), tracking: 0.07em)[BSCS-14D]
      ],
    )

    #v(40mm)

    // Minimal vector shield mark (exact centered box)
    #box(width: 40pt, height: 40pt, radius: 12pt, fill: teal)[
      #place(center + horizon, box(width: 18pt, height: 21pt)[
        #polygon(
          fill: none,
          stroke: 2pt + white,
          (9pt, 0pt), (18pt, 4pt), (17pt, 14pt), (9pt, 21pt), (1pt, 14pt), (0pt, 4pt),
        )
      ])
    ]

    #v(14pt)
    #text(size: 50pt, weight: "bold", tracking: -0.04em, fill: white)[PhishCheck]
    #v(6pt)
    #box(width: 120mm)[
      #text(size: 15.5pt, fill: rgb("#b9c8d2"))[
        Detecting phishing websites from URL and page signals using classical machine learning
      ]
    ]

    #v(24pt)
    // Floating pill stat strip
    #grid(
      columns: (auto, auto, auto, auto),
      gutter: 8pt,
      ..(("11,055 URLs", rgb("#1e3442")), ("96.95% CV Acc", rgb("#164a3e")), ("0.9945 AUC", rgb("#1e3442")), ("-34% Missed", rgb("#4a2518"))).map(((txt, bg)) =>
        box(fill: bg, stroke: 0.7pt + rgb("#ffffff").transparentize(80%), radius: 99pt, inset: (x: 11pt, y: 6pt))[
          #text(font: "IBM Plex Mono", size: 8.5pt, fill: white, weight: "semibold")[#txt]
        ]
      ),
    )

    #v(62mm)

    // Rounded translucent author / instructor card
    #block(
      width: 100%,
      fill: rgb("#ffffff").transparentize(93%),
      stroke: 0.7pt + rgb("#ffffff").transparentize(80%),
      radius: 16pt,
      inset: (x: 18pt, y: 16pt),
    )[
      #grid(
        columns: (1.2fr, 1pt, 1fr),
        gutter: 16pt,
        align: horizon,
        [
          #text(font: "IBM Plex Mono", size: 6.9pt, fill: rgb("#89b4a8"), tracking: 0.08em)[PREPARED BY]
          #v(4pt)
          #text(size: 11.5pt, fill: white, weight: "semibold")[Khawaja Muhammad Ali]\
          #v(2pt)
          #text(size: 11.5pt, fill: white, weight: "semibold")[Mehboob ul Qadri]
        ],
        rect(width: 0.6pt, height: 34pt, fill: rgb("#ffffff").transparentize(78%)),
        [
          #text(font: "IBM Plex Mono", size: 6.9pt, fill: rgb("#89b4a8"), tracking: 0.08em)[SUBMITTED TO]
          #v(4pt)
          #text(size: 11.5pt, fill: white, weight: "semibold")[Iram Tariq Bhatti]\
          #v(2pt)
          #text(size: 9pt, fill: rgb("#b9c8d2"))[Instructor · Class BSCS-14D]
        ],
      )
    ]

    #v(14pt)
    #grid(
      columns: (1fr, auto),
      text(font: "IBM Plex Mono", size: 7.5pt, fill: rgb("#8fa3b0"))[github.com/KM-Alee/phishcheck],
      text(font: "IBM Plex Mono", size: 7.5pt, fill: rgb("#8fa3b0"))[December 2026],
    )
  ]
]

// ==================== PAGE 2: OVERVIEW & DATA ====================
= Overview

Static URL blocklists only stop scams after someone reports them. *PhishCheck* flags phishing early from URL structure and page clues, then turns the best model into a local Flask scanner.

#v(5pt)
// Connected 2-node flow diagram (not plain grey boxes)
#grid(
  columns: (1fr, auto, 1fr),
  align: horizon,
  gutter: 8pt,
  block(fill: teal-bg, stroke: 0.9pt + teal-line, radius: 14pt, inset: 12pt, width: 100%)[
    #pill("Phase 1 · Notebook", c: white, bg: teal, bd: teal)
    #v(5pt)
    Compare four classifiers on UCI #327, catch duplicate leakage, tune cutoff for recall, and export deployable subsets.
  ],
  box(width: 24pt, height: 24pt, radius: 99pt, fill: navy, align(center + horizon)[
    #text(size: 11pt, fill: white, weight: "bold")[→]
  ]),
  block(fill: coral-bg, stroke: 0.9pt + coral-line, radius: 14pt, inset: 12pt, width: 100%)[
    #pill("Phase 2 · Flask App", c: white, bg: coral, bd: coral)
    #v(5pt)
    Extract live URL, TLS, and DOM signals safely, show risk vs. threshold, and explain what pushed each verdict.
  ],
)

= Dataset & Sanity Checks

The UCI Phishing Websites dataset (ID 327) holds *11,055 URLs*, *30 integer features* in #tag("{-1, 0, 1}"), and zero missing values.

#v(4pt)
// Visual proportional capsule bar for class balance
#block(width: 100%, radius: 99pt, clip: true, height: 22pt)[
  #grid(
    columns: (55.7fr, 44.3fr),
    rect(width: 100%, height: 22pt, fill: teal, align(left + horizon, pad(left: 10pt)[
      #text(font: "IBM Plex Mono", size: 7.4pt, fill: white, weight: "bold")[6,157 LEGIT (55.7%)]
    ])),
    rect(width: 100%, height: 22pt, fill: coral, align(right + horizon, pad(right: 10pt)[
      #text(font: "IBM Plex Mono", size: 7.4pt, fill: white, weight: "bold")[4,898 PHISHING (44.3%)]
    ])),
  )
]

#v(6pt)
Four quick checks before modeling reshaped our pipeline:

#grid(
  columns: (1fr, 1fr),
  gutter: 10pt,
  ..((
    "1", "Target sign", teal, teal-bg, teal-line,
    [Raw #tag("1") is legit, #tag("-1") is phishing. Verified via SSL state and flipped so *1 = phishing*.],
  ), (
    "2", "5,206 duplicates", coral, coral-bg, coral-line,
    [Nearly half the file repeats. Every model is re-checked on *5,849 unique URLs*.],
  ), (
    "3", "URL_Length quirk", teal, teal-bg, teal-line,
    [#tag("-1") covers 81% of rows, meaning short URLs (< 54 chars), not long ones.],
  ), (
    "4", "Redirect range", navy, paper, line-c,
    [Only #tag("0") (88%) and #tag("1") (12%) exist in the ARFF file; matched our extractor.],
  )).map(((num, title, c, bg, bd, body)) => block(
    width: 100%, fill: bg, stroke: 0.75pt + bd, radius: 12pt, inset: 10pt,
    [
      #grid(
        columns: (auto, 1fr), gutter: 7pt, align: horizon,
        box(width: 16pt, height: 16pt, radius: 99pt, fill: c, align(center + horizon)[
          #text(font: "IBM Plex Mono", size: 7pt, fill: white, weight: "bold")[#num]
        ]),
        text(weight: "bold", size: 9.2pt, fill: navy)[#title],
      )
      #v(4pt)
      #set text(size: 8.6pt, fill: ink)
      #body
    ]
  )),
)

#bubble("Key takeaway", c: navy, bg: paper, bd: line-c)[
  Skipping these checks would have inverted #tag("URL_Length") in the live app and hidden ~2% of score inflation from duplicate rows leaking across folds.
]

#pagebreak()

// ==================== PAGE 3: MODEL COMPARISON ====================
= Model Comparison

Stratified 80/20 split (8,844 train / 2,211 test) with 5-fold stratified CV. Scaling sits strictly inside pipelines to prevent leakage; RBF SVM uses #tag("CalibratedClassifierCV") for clean probabilities.

#block(radius: 10pt, clip: true, stroke: 0.7pt + line-c, width: 100%)[
  #table(
    columns: (2.05fr, 0.85fr, 0.85fr, 0.8fr, 0.8fr, 0.85fr),
    inset: (x: 7pt, y: 6pt),
    align: (left, right, right, right, right, right),
    stroke: (x: none, y: 0.5pt + line-c),
    fill: (x, y) => if y == 0 { navy } else if y == 1 { teal-bg } else { white },
    table.header(
      text(fill: white, weight: "bold", size: 8.2pt)[Model · Full 30 (5-fold CV)],
      text(fill: white, weight: "bold", size: 8.2pt)[Acc],
      text(fill: white, weight: "bold", size: 8.2pt)[Prec],
      text(fill: white, weight: "bold", size: 8.2pt)[Recall],
      text(fill: white, weight: "bold", size: 8.2pt)[F1],
      text(fill: white, weight: "bold", size: 8.2pt)[ROC-AUC],
    ),
    [*Random Forest* #pill("Winner", c: white, bg: teal, bd: teal)], [*0.9695*], [*0.9699*], [*0.9609*], [*0.9654*], [*0.9945*],
    [MLP (64, 32)], [0.9573], [0.9524], [0.9512], [0.9518], [0.9926],
    [SVM (RBF)], [0.9547], [0.9574], [0.9395], [0.9483], [0.9888],
    [Logistic Regression], [0.9282], [0.9294], [0.9068], [0.9180], [0.9787],
  )
]

#v(2pt)
#fig("assets/fig_cv.svg", [Five-fold stratified CV on the full 30-feature training split (y-axis zoomed to 0.88–1.015).], width: 90%)

#v(4pt)
*Deduplicated check (5,849 unique URLs).* Removing repeats drops every model by ~2 points; Random Forest and SVM finish nearly tied while MLP drops most (-3.0 points).

#block(radius: 10pt, clip: true, stroke: 0.7pt + line-c, width: 100%)[
  #table(
    columns: (2.05fr, 0.85fr, 0.85fr, 0.8fr, 0.8fr, 0.85fr),
    inset: (x: 7pt, y: 5.5pt),
    align: (left, right, right, right, right, right),
    stroke: (x: none, y: 0.5pt + line-c),
    fill: (x, y) => if y == 0 { navy } else if y == 1 { teal-bg } else { white },
    table.header(
      text(fill: white, weight: "bold", size: 8.2pt)[Model · Unique rows],
      text(fill: white, weight: "bold", size: 8.2pt)[Acc],
      text(fill: white, weight: "bold", size: 8.2pt)[Prec],
      text(fill: white, weight: "bold", size: 8.2pt)[Recall],
      text(fill: white, weight: "bold", size: 8.2pt)[F1],
      text(fill: white, weight: "bold", size: 8.2pt)[ROC-AUC],
    ),
    [*Random Forest*], [*0.9485*], [*0.9554*], [0.9444], [*0.9499*], [*0.9888*],
    [SVM (RBF)], [0.9468], [0.9469], [*0.9503*], [0.9486], [0.9862],
    [MLP (64, 32)], [0.9268], [0.9310], [0.9271], [0.9290], [0.9813],
    [Logistic Regression], [0.9190], [0.9260], [0.9162], [0.9211], [0.9758],
  )
]

#pagebreak()

// ==================== PAGE 4: THRESHOLD & SIGNALS ====================
= Test Set & Threshold Tuning

Letting a scam through hurts far more than warning on a safe page. We tuned the Random Forest cutoff strictly on out-of-fold #tag("X_train") probabilities, moving from #tag("0.50") to #pill("t = 0.28", c: white, bg: coral, bd: coral).

#v(4pt)
// Visual horizontal slider badge showing 0.50 -> 0.28
#block(width: 100%, fill: paper, stroke: 0.7pt + line-c, radius: 12pt, inset: (x: 14pt, y: 11pt))[
  #grid(
    columns: (auto, 1fr, auto),
    align: horizon,
    gutter: 12pt,
    [
      #text(font: "IBM Plex Mono", size: 7.5pt, fill: muted)[DEFAULT]\
      #text(font: "IBM Plex Mono", size: 12pt, fill: navy, weight: "bold")[0.50] #text(size: 8pt, fill: muted)[(32 FN)]
    ],
    box(width: 100%, height: 14pt)[
      #place(horizon, rect(width: 100%, height: 4pt, radius: 99pt, fill: line-c))
      #place(horizon, dx: 28%, rect(width: 22%, height: 4pt, radius: 99pt, fill: coral))
      #place(horizon, dx: 49%, circle(radius: 5pt, fill: white, stroke: 1.5pt + navy))
      #place(horizon, dx: 26%, circle(radius: 6pt, fill: coral, stroke: 1.5pt + white))
    ],
    [
      #text(font: "IBM Plex Mono", size: 7.5pt, fill: coral)[TUNED]\
      #text(font: "IBM Plex Mono", size: 12pt, fill: coral, weight: "bold")[0.28] #text(size: 8pt, fill: teal)[*(21 FN)*]
    ],
  )
]

#v(4pt)
#fig("assets/fig_roc_cm.svg", [Test ROC zoom (left) and Random Forest confusion matrices before and after threshold tuning.], width: 98%)

#grid(
  columns: (1fr, 1fr, 1fr, 1fr),
  gutter: 10pt,
  stat-bubble("97.9%", "Tuned Recall", c: teal, bg: teal-bg),
  stat-bubble("95.3%", "Precision", c: navy, bg: paper),
  stat-bubble("32 → 21", "Missed Phishing", c: coral, bg: coral-bg),
  stat-bubble("-34%", "FN Reduction", c: teal, bg: teal-bg),
)

#v(4pt)
= What Signals Drive the Verdict

Just two signals carry *57.8%* of split weight: #tag("SSLfinal_State") (0.3211) and #tag("URL_of_Anchor") (0.2568). Phishing pages consistently pair weak or missing TLS with dead or off-domain anchors.

#fig("assets/fig_importance.svg", [Top 10 Gini importances from the full 30-feature Random Forest.], width: 92%)

#pagebreak()

// ==================== PAGE 5: HONEST SUBSETS ====================
= Honest Subsets for Real Scanning

Nine UCI columns depend on dead or paid lookups, so we dropped them instead of faking default values:

#v(2pt)
#for name in (
  "web_traffic (Alexa dead)", "Page_Rank", "Google_Index",
  "age_of_domain", "Domain_registeration_length", "DNSRecord",
  "Links_pointing_to_page", "Statistical_report", "Abnormal_URL",
) [
  #box(
    fill: coral-bg, stroke: 0.6pt + coral-line, radius: 99pt,
    inset: (x: 7pt, y: 3pt),
  )[#text(font: "IBM Plex Mono", size: 7.1pt, fill: coral)[#strike[#name]]]
  #h(4pt)
]

#v(8pt)
#block(radius: 10pt, clip: true, stroke: 0.7pt + line-c, width: 100%)[
  #table(
    columns: (0.9fr, 1.8fr, 0.72fr, 0.78fr, 0.78fr, 0.78fr, 0.85fr),
    inset: (x: 6.5pt, y: 6.5pt),
    align: (left, left, right, right, right, right, right),
    stroke: (x: none, y: 0.5pt + line-c),
    fill: (x, y) => if y == 0 { navy } else if y == 1 { teal-bg } else { white },
    table.header(
      text(fill: white, weight: "bold", size: 8pt)[Subset],
      text(fill: white, weight: "bold", size: 8pt)[Winner & Cutoff],
      text(fill: white, weight: "bold", size: 8pt)[CV F1],
      text(fill: white, weight: "bold", size: 8pt)[Acc],
      text(fill: white, weight: "bold", size: 8pt)[Recall],
      text(fill: white, weight: "bold", size: 8pt)[AUC],
      text(fill: white, weight: "bold", size: 8pt)[Dedup Acc],
    ),
    [*`live_21`*], [Random Forest (0.30)], [*0.9427*], [0.9335], [0.9531], [0.9882], [0.9386],
    [*`url_10`*], [Random Forest (0.23)], [0.8889], [0.8666], [0.9327], [0.9580], [0.8931],
  )
]

#v(6pt)
#grid(
  columns: (1fr, 1fr),
  gutter: 12pt,
  block(fill: teal-bg, stroke: 0.8pt + teal-line, radius: 13pt, inset: 12pt, width: 100%)[
    #pill("Primary · live_21", c: white, bg: teal, bd: teal)
    #v(4pt)
    Runs whenever a page responds: URL shape, real TLS check, and 11 HTML/DOM signals.
  ],
  block(fill: paper, stroke: 0.8pt + line-c, radius: 13pt, inset: 12pt, width: 100%)[
    #pill("Fallback · url_10", c: white, bg: navy, bd: navy)
    #v(4pt)
    Runs instantly on unreachable, dead, or zero-day hosts using URL shape + TLS only.
  ],
)

#bubble("UCI quirk handled cleanly", c: coral, bg: coral-bg, bd: coral-line)[
  Every #tag("Prefix_Suffix = 1") row in UCI is labeled legitimate, so a URL-only model can under-score rare tricks like an unhyphenated IP host. We keep the model score untouched and surface a caution tag whenever any of these appear:
  #v(5pt)
  #pill("IP host", c: coral, bg: white, bd: coral-line) #h(4pt)
  #pill("@ symbol", c: coral, bg: white, bd: coral-line) #h(4pt)
  #pill("extra // redirect", c: coral, bg: white, bd: coral-line) #h(4pt)
  #pill("https in domain", c: coral, bg: white, bd: coral-line)
]

#v(8pt)
#grid(
  columns: (1fr, 1fr, 1fr),
  gutter: 10pt,
  ..((
    "Modern TLS", teal, [Verifies OS-trusted chains instead of UCI's old 2-year cert rule (modern certs rotate in 90 days).],
  ), (
    "SSRF Safe", navy, [Blocks loopback, private, and link-local IPs before fetching and again after redirects.],
  ), (
    "Compact Bundle", coral, [Compressed from 87 MB down to *14.4 MB* (`compress=3`) for quick startup and clean git.],
  )).map(((t, c, b)) => block(
    width: 100%, fill: paper, stroke: 0.75pt + line-c, radius: 13pt, inset: 11pt,
    [
      #box(width: 8pt, height: 8pt, radius: 99pt, fill: c) #h(4pt)
      #text(font: "IBM Plex Mono", size: 7.6pt, weight: "bold", fill: navy)[#upper(t)]
      #v(4pt)
      #set text(size: 8.5pt, fill: ink)
      #b
    ]
  )),
)

#pagebreak()

// ==================== PAGE 6: LIVE APP DEMO ====================
= Live Flask Scanner

The app (#tag("app/app.py"), #tag("app/extractor.py")) runs locally with zero external frontend dependencies. Pick #pill("Auto", c: white, bg: teal, bd: teal) #pill("Fast", c: navy, bg: chip-bg, bd: line-c) or #pill("Offline", c: navy, bg: chip-bg, bd: line-c), inspect risk against the cutoff marker, and read per-signal impact from a companion Logistic Regression.

#v(4pt)
#grid(
  columns: (1fr, 1fr),
  gutter: 12pt,
  fig("assets/app_phish.png", [Unreachable scam sample: falls back to `url_10` and flags *78.4%* risk (above the 23% cutoff).], width: 100%),
  fig("assets/app_github.png", [Live scan of `github.com`: fetches HTML (HTTP 200), inspects 21 signals, clears at *0.3%* risk.], width: 100%),
)

#v(8pt)
#fig("assets/app_bench.png", [Built-in Benchmarks tab loaded live from `models/metrics.json`.], width: 84%)

#pagebreak()

// ==================== PAGE 7: LIMITATIONS & CONCLUSION ====================
= Limitations & Next Steps

#grid(
  columns: (1fr, 1fr),
  gutter: 10pt,
  ..((
    "2012 Dataset", coral, coral-bg, coral-line,
    [Modern scams often use free HTTPS certs. Retraining on fresh PhishTank, OpenPhish, and Tranco data is the top upgrade.],
  ), (
    "Static HTML Only", navy, paper, line-c,
    [No JavaScript execution means client-rendered login forms look sparser than in a real browser.],
  ), (
    "No Domain Age", navy, paper, line-c,
    [Dropping WHOIS age and traffic keeps scans fast and honest, trading ~2–4% accuracy vs. all 30 features.],
  ), (
    "Cloud Ready", teal, teal-bg, teal-line,
    [Easy to put behind Gunicorn or package inside an AWS Lambda / API Gateway container.],
  )).map(((t, c, bg, bd, b)) => block(
    width: 100%, fill: bg, stroke: 0.8pt + bd, radius: 13pt, inset: 12pt,
    [
      #pill(t, c: white, bg: c, bd: c)
      #v(5pt)
      #set text(size: 8.8pt, fill: ink)
      #b
    ]
  )),
)

#v(10pt)
= Conclusion

Classical ML solves tabular phishing detection cleanly and cheaply. Random Forest reaches *0.9695 CV accuracy* (*0.9485 deduplicated*), out-of-fold threshold tuning cuts missed phishing by *34%*, and honest observable-only subsets keep the live Flask scanner fast, transparent, and actually usable.

#v(18pt)
#block(width: 100%, fill: paper, stroke: 0.8pt + line-c, radius: 14pt, inset: (x: 16pt, y: 13pt))[
  #pill("References", c: white, bg: navy, bd: navy)
  #v(6pt)
  #set text(size: 8.4pt, fill: muted)
  + Mohammad, R. M., Thabtah, F., & McCluskey, L. (2015). *Phishing Websites* [Dataset]. UCI Machine Learning Repository, ID 327.
  + Mohammad, R. M., Thabtah, F., & McCluskey, L. (2012). An assessment of features related to phishing websites using an automated technique. *ICITST*.
  + Pedregosa, F. et al. (2011). Scikit-learn: Machine Learning in Python. *JMLR*, 12, 2825–2830.
  + Repository, notebook, models, report, and Flask app: #tag("github.com/KM-Alee/phishcheck").
]
