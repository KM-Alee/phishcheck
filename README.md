# PhishCheck

By Khawaja Muhammad Ali & Mehboob ul Qadri.

A phishing URL detector built on the UCI Phishing Websites dataset (11,055 URLs, 30 features). Compares Logistic Regression, Random Forest, SVM (RBF), and MLP in a notebook, then wraps the best observable-feature models into a local Flask scanner.

## Results (5-fold CV, full 30 features)

| Model | Accuracy | F1 | ROC-AUC |
|---|---:|---:|---:|
| Random Forest | 0.9695 | 0.9654 | 0.9945 |
| MLP | 0.9573 | 0.9518 | 0.9926 |
| SVM (RBF) | 0.9547 | 0.9483 | 0.9888 |
| Logistic Regression | 0.9282 | 0.9180 | 0.9787 |

- Dedup check (5,849 unique rows, Random Forest): 0.9485 accuracy, 0.9499 F1, 0.9888 AUC.
- Threshold tuning on Random Forest (test set, 0.50 to 0.28): recall went from 0.9673 to 0.9786, cutting missed phishing from 32 to 21.
- Deployable subsets (no dead Alexa or PageRank lookups):
  - `live_21` (URL, TLS, DOM): 0.9427 CV F1, 0.9531 test recall at 0.30.
  - `url_10` (URL and TLS fallback): 0.8889 CV F1, 0.9327 test recall at 0.23.

## Structure

- `phishing_detection.ipynb`: EDA, CV comparison, plots, threshold tuning, duplicate check, and saved models.
- `premise.md`: Short project premise.
- `report/`: Typst source, vector figures, and compiled PDF report (`phishcheck_report.pdf`).
- `phishcheck_demo.mp4`: Narrated walkthrough and live app demo video.
- `data/phishing.csv`: UCI Phishing Websites dataset.
- `models/`: Compressed `phishing_models.joblib` and `metrics.json`.
- `app/`: Flask scanner (`app.py`, `extractor.py`, templates, static files).

## Run locally

```bash
uv venv --python 3.12 .venv
uv pip install --python .venv/bin/python -r requirements.txt

.venv/bin/python app/app.py
```

Open `http://127.0.0.1:5050`.
