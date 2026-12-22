# phishing website detection

by khawaja muhammad ali & mehboob ul qadri

## problem
static url blocklists only catch sites that have already been reported. newly created phishing domains pop up constantly and stay online long enough to steal passwords or banking details. instead of relying on a hardcoded list, we want to detect suspicious sites from their structural and page-level signals.

## dataset
uci phishing websites dataset (~11,055 labeled urls, 30 discrete features in {-1, 0, 1}).
- class 0: legitimate site
- class 1: phishing site (flipped from the raw uci encoding where -1 is phishing and 1 is legit)

features cover url shape (length, ip address, subdomains, prefix/suffix, @ symbol, shortening, https token), ssl and redirects, dom/link behavior (anchors, iframes, forms, external requests), and legacy domain/traffic stats.

## approach
phase 1 (ml notebook, `phishing_detection.ipynb`):
- quick eda, duplicate check, verify target encoding against obvious signals like ssl state
- stratified 80/20 split and 5-fold stratified cv using pipelines so scaling never leaks across folds
- compare the 4 classifiers:
  1. logistic regression (linear baseline, interpretable weights)
  2. random forest (tree ensemble, feature interactions + importances)
  3. svm with rbf kernel (non-linear margin boundary)
  4. mlp neural network (regularized multi-layer net)
- evaluate with accuracy, precision, recall, f1, roc-auc, confusion matrices, and roc/pr curves
- tune decision threshold on out-of-fold probabilities since missing a phishing site (false negative) is worse than warning on a safe one, while keeping false positives low
- also train a deployable subset model using only features we can actually extract in real time (url-only fallback when a site is dead/unreachable, and url + live page signals when reachable), so the app never fakes dead third-party scores like alexa rank

phase 2 (practical app, `app/`):
- clean local web scanner backed by the saved models
- paste any url to get a verdict, threat probability, which model path was used (url-only vs live scan), and the exact signals that pushed the score up or down
- keeps a small local scan history and lets you inspect sample urls
- optionally wraps easily behind a serverless/aws api later (api gateway + lambda or ecs) if we want to deploy it
