import urllib.request
import urllib.parse
import re
import json

def test():
    query = urllib.parse.quote("kuru fasulye")
    url = f"https://yemek.com/ara/?q={query}"
    
    req = urllib.request.Request(url, headers={'User-Agent': 'Mozilla/5.0'})
    html = urllib.request.urlopen(req, timeout=10).read().decode('utf-8')
    match = re.search(r'<script id="__NEXT_DATA__" type="application/json">(.*?)</script>', html, re.DOTALL)
    if match:
        data = json.loads(match.group(1))
        with open('yemek_data.json', 'w') as f:
            json.dump(data, f, indent=2)
test()
