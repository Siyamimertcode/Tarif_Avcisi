import urllib.request
import urllib.parse
import re
import json
import os
import ssl

ctx = ssl.create_default_context()
ctx.check_hostname = False
ctx.verify_mode = ssl.CERT_NONE

names = [
    "Domates Çorbası",
    "Tavuklu Pilav",
    "Kuru Fasulye",
    "Yaprak Sarma",
    "Çikolatalı Sufle",
    "Tavuk Sote",
    "İzmir Köfte"
]

ua = 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko)'


def normalize_slug(s):
    s = s.strip().lower()
    trans = {
        'ç':'c','ğ':'g','ı':'i','i':'i','İ':'i','ö':'o','ş':'s','ü':'u','â':'a','î':'i'
    }
    for k,v in trans.items():
        s = s.replace(k, v)
    # remove anything that's not alnum or space or dash
    s = re.sub(r"[^a-z0-9\s-]","", s)
    s = re.sub(r"\s+", "-", s)
    s = re.sub(r"-+","-", s)
    s = s.strip('-')
    return s

os.makedirs('samples', exist_ok=True)

for name in names:
    slug = normalize_slug(name)
    candidates = [slug, slug + '-tarifi']
    found = False
    for c in candidates:
        urls_to_try = [f'https://yemek.com/tarif/{c}/', f'https://yemek.com/tarif/{c}-tarifi/']
        for url in urls_to_try:
            try:
                req = urllib.request.Request(url, headers={'User-Agent': ua})
                resp = urllib.request.urlopen(req, context=ctx, timeout=10)
                html = resp.read().decode('utf-8')
                m = re.search(r'<meta[^>]+property=["\']og:image["\'][^>]+content=["\']([^"\']+)["\']', html, re.I)
                if m:
                    img_url = m.group(1)
                    # clean Yemek.com resizes if present
                    img_url = re.sub(r'mncrop/\d+/\d+/', '', img_url)
                    img_url = re.sub(r'mnresize/\d+/\d+/', '', img_url)
                    ext = os.path.splitext(urllib.parse.urlparse(img_url).path)[1]
                    if not ext:
                        ext = '.jpg'
                    filename = os.path.join('samples', f"{slug}{ext}")
                    try:
                        req2 = urllib.request.Request(img_url, headers={'User-Agent': ua})
                        with urllib.request.urlopen(req2, context=ctx, timeout=15) as r2:
                            data = r2.read()
                            with open(filename, 'wb') as fw:
                                fw.write(data)
                        print(f"{name} -> {img_url} -> saved: {filename}")
                    except Exception as e:
                        print(f"{name} -> {img_url} -> download failed: {e}")
                    found = True
                    break
            except Exception as e:
                # continue trying other candidate urls
                pass
        if found:
            break
    if not found:
        print(f"{name} -> NOT FOUND on yemek.com")
