import urllib.request
import urllib.parse
import re
import json
import ssl
import time

ctx = ssl.create_default_context()
ctx.check_hostname = False
ctx.verify_mode = ssl.CERT_NONE

def get_html(url):
    req = urllib.request.Request(url, headers={'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36'})
    try:
        time.sleep(1) # Add delay to avoid rate limit
        return urllib.request.urlopen(req, context=ctx, timeout=10).read().decode('utf-8')
    except Exception as e:
        print(f"Failed to fetch {url}: {e}")
        return ""

def search_yemek_com(recipe_name):
    query = urllib.parse.quote_plus(recipe_name)
    url = f"https://yemek.com/ara/?q={query}"
    html = get_html(url)
    
    # <a href="/tarif/mercimek-corbasi/"
    matches = re.findall(r'href="(/tarif/[^/]+/)"', html)
    if matches:
        recipe_url = "https://yemek.com" + matches[0]
        html2 = get_html(recipe_url)
        img_match = re.search(r'<meta property="og:image" content="([^"]+)"', html2)
        if img_match:
            return img_match.group(1)
    return None

def main():
    with open('assets/recipes/recipes.json', 'r') as f:
        data = json.load(f)
    
    updated = 0
    for r in data['recipes']:
        # If it's already a non-unsplash image, skip
        if "unsplash.com" in r.get("imageUrl", "") or not r.get("imageUrl"):
            print(f"Searching image for: {r['name']}")
            new_url = search_yemek_com(r['name'])
            if new_url:
                print(f"  => Found on yemek.com: {new_url}")
                r["imageUrl"] = new_url
                updated += 1
            else:
                print(f"  => NOT FOUND")
    
    if updated > 0:
        with open('assets/recipes/recipes.json', 'w') as f:
            json.dump(data, f, ensure_ascii=False, indent=2)
        print(f"Updated {updated} recipes with new images.")

if __name__ == "__main__":
    main()
