import urllib.request
import urllib.parse
import re
import json

def fetch_yemek_image(recipe_name):
    query = urllib.parse.quote(recipe_name)
    url = f"https://yemek.com/ara/?q={query}"
    
    req = urllib.request.Request(url, headers={'User-Agent': 'Mozilla/5.0'})
    try:
        html = urllib.request.urlopen(req, timeout=10).read().decode('utf-8')
        match = re.search(r'<script id="__NEXT_DATA__" type="application/json">(.*?)</script>', html, re.DOTALL)
        if match:
            data = json.loads(match.group(1))
            # navigate to search results
            # data['props']['pageProps']['initialState']['search']['data']
            try:
                state = data.get('props', {}).get('pageProps', {}).get('initialState', {})
                # It's probably in there, let's find the first image
                # Let's just regex for 'ImageUrl' or similar
                img_matches = re.findall(r'"ImageUrl":"([^"]+)"', match.group(1))
                if img_matches:
                    return img_matches[0]
                img_matches2 = re.findall(r'"Image":"([^"]+)"', match.group(1))
                if img_matches2:
                    return img_matches2[0]
                img_matches3 = re.findall(r'"image":"([^"]+)"', match.group(1))
                for img in img_matches3:
                    if 'cdn.yemek.com' in img and 'mnresize' in img:
                        return img
            except Exception as e:
                print("JSON parsing error:", e)
    except Exception as e:
        print(f"Error: {e}")
    return None

print(fetch_yemek_image("Kuru Fasulye"))
