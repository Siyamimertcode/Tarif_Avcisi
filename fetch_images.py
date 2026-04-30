import urllib.request
import urllib.parse
import re
import json
import ssl

ctx = ssl.create_default_context()
ctx.check_hostname = False
ctx.verify_mode = ssl.CERT_NONE

def get_html(url):
    req = urllib.request.Request(url, headers={'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/91.0.4472.124 Safari/537.36'})
    try:
        return urllib.request.urlopen(req, context=ctx, timeout=10).read().decode('utf-8')
    except Exception as e:
        print(f"Failed to fetch {url}: {e}")
        return ""

def search_nefis(recipe_name):
    query = urllib.parse.quote_plus(recipe_name)
    url = f"https://www.nefisyemektarifleri.com/?s={query}"
    html = get_html(url)
    matches = re.findall(r'href="(https://www\.nefisyemektarifleri\.com/[^/]+-tarifi/?[^"]*)"', html)
    if not matches:
        matches = re.findall(r'href="(https://www\.nefisyemektarifleri\.com/[^/]+/[^"]*)"', html)
    if matches:
        for recipe_url in matches:
            if "video" in recipe_url or "kategori" in recipe_url or "defter" in recipe_url: continue
            html2 = get_html(recipe_url)
            img_match = re.search(r'<meta property="og:image" content="([^"]+)"', html2)
            if img_match and 'avatar' not in img_match.group(1):
                return img_match.group(1)
    return None

def search_yemek_com(recipe_name):
    query = urllib.parse.quote_plus(recipe_name)
    url = f"https://yemek.com/ara/?q={query}"
    html = get_html(url)
    matches = re.findall(r'href="(https://yemek\.com/tarif/[^/]+/)"', html)
    if matches:
        recipe_url = matches[0]
        html2 = get_html(recipe_url)
        img_match = re.search(r'<meta property="og:image" content="([^"]+)"', html2)
        if img_match:
            return img_match.group(1)
    return None

def find_image(name):
    img = search_nefis(name)
    if img: return img, "nefisyemektarifleri.com"
    img = search_yemek_com(name)
    if img: return img, "yemek.com"
    return None, None

def main():
    with open('assets/recipes/recipes.json', 'r') as f:
        data = json.load(f)
    
    updated = 0
    for r in data['recipes']:
        # If it's already a non-unsplash Turkish site image, we can skip, but currently all are unsplash
        if "unsplash.com" in r.get("imageUrl", "") or not r.get("imageUrl"):
            print(f"Searching image for: {r['name']}")
            new_url, source = find_image(r['name'])
            if new_url:
                print(f"  => Found on {source}: {new_url}")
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
