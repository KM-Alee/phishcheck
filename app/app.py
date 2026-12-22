import json
from pathlib import Path

import joblib
import pandas as pd
from flask import Flask, jsonify, render_template, request

from extractor import FEATURE_LABELS, inspect_url

ROOT = Path(__file__).resolve().parent.parent
MODELS_PATH = ROOT / 'models' / 'phishing_models.joblib'
METRICS_PATH = ROOT / 'models' / 'metrics.json'

app = Flask(__name__)

bundle = joblib.load(MODELS_PATH)
with open(METRICS_PATH) as f:
    metrics_summary = json.load(f)


def explain_prediction(sub_bundle, row_df):
    lr_pipe = sub_bundle['explainer_lr']
    scaler = lr_pipe.named_steps['standardscaler']
    lr = lr_pipe.named_steps['logisticregression']
    z = scaler.transform(row_df)[0]
    contribs = z * lr.coef_[0]
    return {col: float(val) for col, val in zip(row_df.columns, contribs)}


@app.get('/')
def home():
    return render_template('index.html')


@app.get('/api/metrics')
def api_metrics():
    return jsonify(metrics_summary)


def signal_status(col, val):
    if col == 'URL_Length':
        return 'safe' if val == -1 else ('warn' if val == 0 else 'risk')
    if col == 'Redirect':
        return 'safe' if val == 0 else 'warn'
    return 'safe' if val == 1 else ('warn' if val == 0 else 'risk')


@app.post('/api/scan')
def api_scan():
    payload = request.get_json(silent=True) or {}
    raw_url = payload.get('url', '')
    mode = payload.get('mode', 'auto')
    if mode not in ('auto', 'fast', 'offline'):
        mode = 'auto'

    try:
        info = inspect_url(raw_url, mode=mode)
    except ValueError as exc:
        return jsonify({'error': str(exc)}), 400

    key = info['model_key']
    sub = bundle[key]
    cols = sub['features']
    row = pd.DataFrame([[info['features'][c] for c in cols]], columns=cols)

    prob = float(sub['model'].predict_proba(row)[0, 1])
    thr = float(sub['threshold'])
    is_phish = prob >= thr

    if is_phish:
        verdict = 'phishing'
        verdict_label = 'phishing blocked'
    elif prob >= thr * 0.72:
        verdict = 'suspicious'
        verdict_label = 'caution: borderline'
    else:
        verdict = 'legit'
        verdict_label = 'legitimate site'

    contribs = explain_prediction(sub, row)
    signals = []
    for col in cols:
        val = int(info['features'][col])
        signals.append({
            'key': col,
            'label': FEATURE_LABELS.get(col, col.lower()),
            'value': val,
            'state': signal_status(col, val),
            'detail': info['details'][col],
            'impact': round(contribs[col], 3),
        })

    signals.sort(key=lambda s: abs(s['impact']), reverse=True)

    red_flags = []
    if info['features'].get('having_IP_Address') == -1:
        red_flags.append('ip address host')
    if info['features'].get('having_At_Symbol') == -1:
        red_flags.append('@ symbol')
    if info['features'].get('double_slash_redirecting') == -1:
        red_flags.append('extra // redirect')
    if info['features'].get('HTTPS_token') == -1:
        red_flags.append('https token in domain')

    note = info['note']
    if red_flags and verdict == 'legit':
        verdict = 'suspicious'
        verdict_label = 'caution: suspicious url tricks'
        flag_txt = 'url tricks flagged: ' + ', '.join(red_flags)
        note = f'{note} · {flag_txt}' if note else flag_txt

    return jsonify({
        'url': info['url'],
        'final_url': info['final_url'],
        'domain': info['domain'],
        'model_used': key,
        'model_name': sub['metrics']['winner'],
        'feature_count': len(cols),
        'probability': round(prob, 4),
        'threshold': round(thr, 3),
        'verdict': verdict,
        'verdict_label': verdict_label,
        'note': note,
        'http_status': info['http_status'],
        'signals': signals,
    })


if __name__ == '__main__':
    app.run(host='127.0.0.1', port=5050, debug=False)
