# Phishing Website Detection

By Khawaja Muhammad Ali & Mehboob ul Qadri.

## Problem

Static URL blocklists only catch scams after they are reported. New phishing domains pop up constantly, grab passwords, and disappear. We wanted to detect them from URL structure and page behavior instead.

## Dataset

UCI Phishing Websites dataset: 11,055 labeled URLs and 30 discrete features in {-1, 0, 1}.

- Class 0: Legitimate site.
- Class 1: Phishing site (flipped from raw UCI where -1 means phishing).

Features cover URL shape, SSL/TLS state, redirects, DOM/link behavior, and legacy domain/traffic stats.

## Plan

Phase 1 (notebook, `phishing_detection.ipynb`):

- Check data, duplicates, and target direction against SSL state.
- Stratified 80/20 split and 5-fold CV with scaling inside pipelines.
- Compare Logistic Regression, Random Forest, SVM (RBF), and MLP.
- Tune the decision threshold on out-of-fold probabilities to reduce missed phishing.
- Train two deployable subsets (`live_21` and `url_10`) so the app never fakes dead APIs like Alexa rank.

Phase 2 (local web app, `app/`):

- Flask scanner backed by the saved models.
- Shows verdict, phishing risk vs. threshold, model path used, and per-signal details.
- Keeps a small scan history in local storage.
