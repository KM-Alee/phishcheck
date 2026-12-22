import ipaddress
import re
import socket
import ssl
from urllib.parse import urljoin, urlparse

import requests
import tldextract
from bs4 import BeautifulSoup

SHORTENERS = {
    'bit.ly', 'tinyurl.com', 'goo.gl', 'ow.ly', 't.co', 'is.gd', 'buff.ly',
    'adf.ly', 'bit.do', 'mcaf.ee', 'su.pr', 'rebrand.ly', 'cutt.ly', 'shorturl.at',
    'rb.gy', 'tiny.cc', 'lnkd.in', 'db.tt', 'qr.ae', 'bl.ink',
}

TRUSTED_CA_KEYWORDS = (
    'digicert', 'let\'s encrypt', 'lets encrypt', 'sectigo', 'comodo',
    'globalsign', 'godaddy', 'google trust', 'amazon', 'cloudflare',
    'entrust', 'geotrust', 'thawte', 'verisign', 'identrust', 'zerossl',
    'ssl.com', 'buypass', 'microsoft', 'apple', 'fastly', 'usertrust', 'isrg',
)

STD_PORTS = {80, 443, None}
MAX_HTML_BYTES = 512 * 1024
REQ_TIMEOUT = 4.5
HEADERS = {'User-Agent': 'Mozilla/5.0 (compatible; phishing-scanner/1.0)'}

URL_10_COLS = [
    'having_IP_Address', 'URL_Length', 'Shortining_Service',
    'having_At_Symbol', 'double_slash_redirecting', 'Prefix_Suffix',
    'having_Sub_Domain', 'port', 'HTTPS_token', 'SSLfinal_State',
]

DOM_11_COLS = [
    'Favicon', 'Request_URL', 'URL_of_Anchor', 'Links_in_tags',
    'SFH', 'Submitting_to_email', 'Redirect', 'on_mouseover',
    'RightClick', 'popUpWidnow', 'Iframe',
]

LIVE_21_COLS = URL_10_COLS + DOM_11_COLS

FEATURE_LABELS = {
    'having_IP_Address': 'ip address as host',
    'URL_Length': 'url length',
    'Shortining_Service': 'url shortener',
    'having_At_Symbol': '@ symbol in url',
    'double_slash_redirecting': 'extra // redirect',
    'Prefix_Suffix': 'hyphen in domain',
    'having_Sub_Domain': 'subdomain depth',
    'port': 'non-standard port',
    'HTTPS_token': 'https token in domain',
    'SSLfinal_State': 'ssl / tls state',
    'Favicon': 'favicon domain',
    'Request_URL': 'external media objects',
    'URL_of_Anchor': 'anchor link targets',
    'Links_in_tags': 'meta/script/link domain',
    'SFH': 'form action handler',
    'Submitting_to_email': 'mailto form submit',
    'Redirect': 'redirect hops',
    'on_mouseover': 'status bar rewrite',
    'RightClick': 'right-click disabled',
    'popUpWidnow': 'prompt/popup script',
    'Iframe': 'hidden/inline iframe',
}


def normalize_url(raw):
    text = (raw or '').strip()
    if not text:
        raise ValueError('enter a url to scan')
    if any(ch.isspace() for ch in text):
        raise ValueError('invalid url: remove spaces')
    if '://' not in text:
        text = 'https://' + text
    parsed = urlparse(text)
    host = (parsed.hostname or '').strip()
    if parsed.scheme not in ('http', 'https') or not host:
        raise ValueError('invalid url: use http:// or https://')
    if not _is_ip(host) and host.lower() != 'localhost' and '.' not in host:
        raise ValueError('invalid url: enter a full domain like example.com')
    if not re.fullmatch(r'[a-zA-Z0-9.\-:\[\]]+', parsed.netloc.split('@')[-1]):
        raise ValueError('invalid characters in host name')
    return text, parsed


def _is_ip(host):
    cleaned = host.strip('[]')
    try:
        ipaddress.ip_address(cleaned)
        return True
    except ValueError:
        pass
    if re.fullmatch(r'0x[0-9a-fA-F]+(\.0x[0-9a-fA-F]+){3}', cleaned):
        return True
    return False


def _is_private_host(host):
    if host.lower() in ('localhost', 'localhost.localdomain'):
        return True
    try:
        infos = socket.getaddrinfo(host, None, type=socket.SOCK_STREAM)
    except socket.gaierror:
        return False
    for info in infos:
        ip = ipaddress.ip_address(info[4][0])
        if ip.is_private or ip.is_loopback or ip.is_link_local or ip.is_reserved or ip.is_multicast:
            return True
    return False


def _reg_domain(url_or_host):
    ext = tldextract.extract(url_or_host)
    if ext.domain and ext.suffix:
        return f'{ext.domain}.{ext.suffix}'.lower()
    return (ext.domain or urlparse(url_or_host).hostname or '').lower()


def _same_domain(target_url, base_domain):
    if not target_url:
        return True
    if target_url.startswith(('#', 'javascript:', 'data:', 'about:', 'mailto:', 'tel:')):
        return False
    host = urlparse(target_url).hostname
    if not host:
        return True
    return _reg_domain(host) == base_domain


def _ratio_score(ratio, safe_max, warn_max):
    if ratio < safe_max:
        return 1
    if ratio <= warn_max:
        return 0
    return -1


def check_ssl(host, port=443):
    ctx = ssl.create_default_context()
    try:
        with socket.create_connection((host, port), timeout=3.0) as sock:
            with ctx.wrap_socket(sock, server_hostname=host) as ssock:
                cert = ssock.getpeercert()
                issuer_parts = []
                for item in cert.get('issuer', ()):
                    for k, v in item:
                        if k in ('organizationName', 'commonName'):
                            issuer_parts.append(v)
                issuer_str = ' '.join(issuer_parts)
                trusted = any(kw in issuer_str.lower() for kw in TRUSTED_CA_KEYWORDS)
                if trusted:
                    return 1, f'valid trusted tls ({issuer_str[:38]})'
                return 1, f'valid tls ({issuer_str[:38] or "os-trusted ca"})'
    except ssl.SSLCertVerificationError as exc:
        return 0, f'unverified tls cert ({str(exc)[:48]})'
    except Exception:
        return 0, 'https declared (tls check unavailable)'


def extract_url_features(url, parsed, check_live_tls=True):
    host = (parsed.hostname or '').lower()
    ext = tldextract.extract(url)
    domain_only = ext.domain.lower() if ext.domain else host
    reg_dom = _reg_domain(url)

    is_ip = _is_ip(host)
    url_len = len(url)
    shortened = reg_dom in SHORTENERS
    has_at = '@' in url
    last_ds = url.rfind('//')
    has_extra_ds = last_ds > 7 if parsed.scheme == 'https' else last_ds > 6
    has_hyphen = '-' in domain_only

    sub = ext.subdomain.lower() if ext.subdomain else ''
    sub_parts = [p for p in sub.split('.') if p and p != 'www']
    sub_count = len(sub_parts)
    if sub_count == 0:
        sub_val = 1
    elif sub_count == 1:
        sub_val = 0
    else:
        sub_val = -1

    try:
        port = parsed.port
    except ValueError:
        port = -1
    bad_port = port not in STD_PORTS
    https_in_domain = 'https' in (sub + domain_only)

    if parsed.scheme != 'https':
        ssl_val = -1
        ssl_note = 'no https (plain http)'
    elif check_live_tls and not _is_private_host(host):
        ssl_val, ssl_note = check_ssl(host, port or 443)
    else:
        ssl_val = 1
        ssl_note = 'https declared (live tls check skipped)'

    feats = {
        'having_IP_Address': -1 if is_ip else 1,
        'URL_Length': -1 if url_len < 54 else (0 if url_len <= 75 else 1),
        'Shortining_Service': -1 if shortened else 1,
        'having_At_Symbol': -1 if has_at else 1,
        'double_slash_redirecting': -1 if has_extra_ds else 1,
        'Prefix_Suffix': -1 if has_hyphen else 1,
        'having_Sub_Domain': sub_val,
        'port': -1 if bad_port else 1,
        'HTTPS_token': -1 if https_in_domain else 1,
        'SSLfinal_State': ssl_val,
    }

    details = {
        'having_IP_Address': f'host is {"an ip address" if is_ip else "a domain name"}',
        'URL_Length': f'{url_len} characters',
        'Shortining_Service': f'{"known shortener: " + reg_dom if shortened else "not a shortener"}',
        'having_At_Symbol': 'contains @ symbol' if has_at else 'none',
        'double_slash_redirecting': 'extra // in path' if has_extra_ds else 'none',
        'Prefix_Suffix': f'hyphen in "{domain_only}"' if has_hyphen else 'no hyphen in domain',
        'having_Sub_Domain': f'{sub_count} subdomain level{"s" if sub_count != 1 else ""}' + (f' ({sub})' if sub_parts else ''),
        'port': f'non-standard port ({port})' if bad_port else 'default port',
        'HTTPS_token': '"https" inside domain name' if https_in_domain else 'none',
        'SSLfinal_State': ssl_note,
    }
    return feats, details


def fetch_html(url):
    parsed = urlparse(url)
    host = parsed.hostname or ''
    if _is_private_host(host):
        return None, 'blocked private or local host for safety'

    resp = None
    try:
        resp = requests.get(
            url, headers=HEADERS, timeout=REQ_TIMEOUT,
            allow_redirects=True, stream=True,
        )
        final_host = urlparse(resp.url).hostname or ''
        if _is_private_host(final_host):
            return None, 'redirected to private host (blocked)'
        ctype = resp.headers.get('content-type', '').lower()
        if 'html' not in ctype and 'text' not in ctype:
            return None, f'non-html response ({ctype[:32] or "unknown"})'
        chunks = []
        total = 0
        for chunk in resp.iter_content(chunk_size=16384):
            chunks.append(chunk)
            total += len(chunk)
            if total >= MAX_HTML_BYTES:
                break
        html = b''.join(chunks).decode(resp.encoding or 'utf-8', errors='replace')
        return {
            'html': html,
            'final_url': resp.url,
            'redirects': len(resp.history),
            'status': resp.status_code,
        }, None
    except requests.exceptions.SSLError:
        return None, 'ssl handshake failed while fetching page'
    except requests.exceptions.Timeout:
        return None, 'host timed out'
    except requests.exceptions.RequestException:
        return None, 'host unreachable or refused connection'
    finally:
        if resp is not None:
            resp.close()


def extract_dom_features(page_info):
    html = page_info['html']
    final_url = page_info['final_url']
    redirects = page_info['redirects']
    base_domain = _reg_domain(final_url)

    soup = BeautifulSoup(html, 'html.parser')
    feats = {}
    details = {}

    # favicon
    icons = [
        lnk.get('href', '') for lnk in soup.find_all('link', href=True)
        if 'icon' in ' '.join(lnk.get('rel', [])).lower()
    ]
    if not icons:
        feats['Favicon'] = 1
        details['Favicon'] = 'no external favicon tag'
    else:
        ext_icon = any(not _same_domain(urljoin(final_url, h), base_domain) for h in icons)
        feats['Favicon'] = -1 if ext_icon else 1
        details['Favicon'] = 'loaded from external domain' if ext_icon else 'same domain or inline'

    # request_url (img/video/audio/source)
    media_urls = []
    for tag in soup.find_all(['img', 'video', 'audio', 'source']):
        src = tag.get('src')
        if src and not src.startswith('data:'):
            media_urls.append(urljoin(final_url, src))
    if not media_urls:
        feats['Request_URL'] = 1
        details['Request_URL'] = '0 media objects'
    else:
        ext_count = sum(1 for u in media_urls if not _same_domain(u, base_domain))
        ratio = ext_count / len(media_urls)
        feats['Request_URL'] = _ratio_score(ratio, 0.22, 0.61)
        details['Request_URL'] = f'{ext_count}/{len(media_urls)} ({ratio:.0%}) external'

    # url_of_anchor
    anchors = soup.find_all('a')
    if not anchors:
        feats['URL_of_Anchor'] = 0
        details['URL_of_Anchor'] = '0 anchor tags'
    else:
        bad = 0
        for a in anchors:
            href = (a.get('href') or '').strip()
            if not href or href.lower().startswith(('#', 'javascript:', 'mailto:')):
                bad += 1
            elif not _same_domain(urljoin(final_url, href), base_domain):
                bad += 1
        ratio = bad / len(anchors)
        feats['URL_of_Anchor'] = _ratio_score(ratio, 0.31, 0.67)
        details['URL_of_Anchor'] = f'{bad}/{len(anchors)} ({ratio:.0%}) external or empty'

    # links_in_tags
    tag_urls = []
    for tag in soup.find_all('link', href=True):
        tag_urls.append(urljoin(final_url, tag['href']))
    for tag in soup.find_all('script', src=True):
        tag_urls.append(urljoin(final_url, tag['src']))
    if not tag_urls:
        feats['Links_in_tags'] = 1
        details['Links_in_tags'] = '0 external script/link tags'
    else:
        ext_t = sum(1 for u in tag_urls if not _same_domain(u, base_domain))
        ratio = ext_t / len(tag_urls)
        feats['Links_in_tags'] = _ratio_score(ratio, 0.17, 0.81)
        details['Links_in_tags'] = f'{ext_t}/{len(tag_urls)} ({ratio:.0%}) external'

    # sfh (server form handler)
    forms = soup.find_all('form')
    if not forms:
        feats['SFH'] = 1
        details['SFH'] = 'no forms found'
    else:
        sfh_val = 1
        sfh_note = 'forms post to same domain'
        for form in forms:
            action = (form.get('action') or '').strip()
            if not action or action.lower() == 'about:blank':
                sfh_val = -1
                sfh_note = 'blank form action found'
                break
            full_action = urljoin(final_url, action)
            if not _same_domain(full_action, base_domain):
                sfh_val = 0
                sfh_note = f'form posts to {_reg_domain(full_action)}'
        feats['SFH'] = sfh_val
        details['SFH'] = sfh_note

    # submitting_to_email
    has_mailto = any('mailto:' in (f.get('action') or '').lower() for f in forms)
    feats['Submitting_to_email'] = -1 if has_mailto else 1
    details['Submitting_to_email'] = 'form uses mailto:' if has_mailto else 'none'

    # redirect hops (uci arff encodes Redirect as 0 = <=1 hop, 1 = >=2 hops)
    feats['Redirect'] = 0 if redirects <= 1 else 1
    details['Redirect'] = f'{redirects} redirect hop{"s" if redirects != 1 else ""}'

    html_low = html.lower()
    # on_mouseover status bar rewrite
    has_mo = bool(re.search(r'onmouseover\s*=.*window\.status', html_low))
    feats['on_mouseover'] = -1 if has_mo else 1
    details['on_mouseover'] = 'rewrites status bar on hover' if has_mo else 'none'

    # right click disabled
    has_rc = bool(re.search(r'event\.button\s*==\s*2|oncontextmenu\s*=\s*["\']return false', html_low))
    feats['RightClick'] = -1 if has_rc else 1
    details['RightClick'] = 'blocks context menu' if has_rc else 'allowed'

    # popup window / prompt
    has_popup = bool(re.search(r'\bprompt\s*\(', html_low))
    feats['popUpWidnow'] = -1 if has_popup else 1
    details['popUpWidnow'] = 'contains prompt() dialog' if has_popup else 'none'

    # iframe
    iframes = soup.find_all('iframe')
    suspicious_iframe = any(
        'display:none' in (i.get('style') or '').replace(' ', '').lower()
        or str(i.get('width', '')).strip() in ('0', '1')
        or str(i.get('height', '')).strip() in ('0', '1')
        for i in iframes
    )
    feats['Iframe'] = -1 if suspicious_iframe else 1
    details['Iframe'] = (
        f'{len(iframes)} iframe(s) (hidden/tiny frame found)'
        if suspicious_iframe else f'{len(iframes)} iframe(s)'
    )

    return feats, details


def inspect_url(raw_url, mode='auto'):
    url, parsed = normalize_url(raw_url)
    check_tls = mode != 'offline'
    url_feats, url_details = extract_url_features(url, parsed, check_live_tls=check_tls)

    used_model = 'url_10'
    note = None
    page_status = None
    final_url = url
    feats = dict(url_feats)
    details = dict(url_details)

    if mode == 'auto':
        page_info, err = fetch_html(url)
        if page_info is not None:
            dom_feats, dom_details = extract_dom_features(page_info)
            feats.update(dom_feats)
            details.update(dom_details)
            used_model = 'live_21'
            final_url = page_info['final_url']
            page_status = page_info['status']
            # if we followed an http -> https redirect to a valid host, reflect final url ssl state
            fp = urlparse(final_url)
            if fp.scheme == 'https' and parsed.scheme != 'https':
                feats['SSLfinal_State'] = 1
                details['SSLfinal_State'] = 'redirected to https'
        else:
            note = f'url-only fallback ({err})'
    elif mode == 'fast':
        note = 'fast mode: url structure + tls check only'
    else:
        note = 'offline mode: pure url structure only'

    return {
        'url': url,
        'final_url': final_url,
        'domain': _reg_domain(final_url),
        'model_key': used_model,
        'features': feats,
        'details': details,
        'note': note,
        'http_status': page_status,
    }
