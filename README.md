# phishcheck

khawaja muhammad ali & mehboob ul qadri

phishing url detector built on the uci phishing websites dataset (11,055 urls, 30 features).
compares logistic regression, random forest, svm (rbf), and mlp in a notebook, then wraps the best observable-feature models into a small local flask app.

## results (5-fold cv, full 30 features)
| model | acc | f1 | roc-auc |
|---|---:|---:|---:|
| random forest | 0.9695 | 0.9654 | 0.9945 |
| mlp | 0.9573 | 0.9518 | 0.9926 |
| svm (rbf) | 0.9547 | 0.9483 | 0.9888 |
| logistic regression | 0.9282 | 0.9180 | 0.9787 |

- dedup check (5,849 unique rows, random forest): acc `0.9485`, f1 `0.9499`, auc `0.9888`
- threshold tuning (random forest, test set, `0.50` -> `0.28`): recall `0.9673` -> `0.9786`, false negatives `32` -> `21`
- app subsets (no dead alexa/pagerank features):
  - `live_21` (url + tls + html/dom): cv f1 `0.9427`, test recall `0.9531` @ thr `0.30`
  - `url_10` (url + tls fallback): cv f1 `0.8889`, test recall `0.9327` @ thr `0.23`

## layout
- `phishing_detection.ipynb`: eda, cv comparison, plots, threshold tuning, duplicate check, subset models
- `premise.md`: short project premise
- `data/phishing.csv`: uci phishing dataset
- `models/`: compressed `phishing_models.joblib` and `metrics.json`
- `app/`: flask scanner (`app.py`, `extractor.py`, templates, static assets)

## run locally
```bash
uv venv --python 3.12 .venv
uv pip install --python .venv/bin/python -r requirements.txt

.venv/bin/python app/app.py
```
open `http://127.0.0.1:5050`
