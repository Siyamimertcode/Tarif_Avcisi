import json
import time
import urllib.request
import urllib.parse
import re
import ssl

ctx = ssl.create_default_context()
ctx.check_hostname = False
ctx.verify_mode = ssl.CERT_NONE

def fetch_nefis_search_image(recipe_name):
    # urlencode
    query = urllib.parse.quote(recipe_name)
    url = f"https://www.nefisyemektarifleri.com/ara/?s={query}"
    
    req = urllib.request.Request(url, headers={'User-Agent': 'Mozilla/5.0'})
    try:
        html = urllib.request.urlopen(req, context=ctx, timeout=10).read().decode('utf-8')
        # Find first recipe card
        match = re.search(r'<div class="recipe-cards">.*?data-lazy-src-twox="([^"]+)"', html, re.DOTALL)
        if match:
            return match.group(1)
        # fallback if twox is not present
        match2 = re.search(r'<div class="recipe-cards">.*?data-lazy-src="([^"]+)"', html, re.DOTALL)
        if match2:
            return match2.group(1)
            
    except Exception as e:
        print(f"Error fetching {url}: {e}")
    return None

def main():
    with open('assets/recipes/recipes.json', 'r') as f:
        data = json.load(f)
        
    updated = 0
    for i, r in enumerate(data['recipes']):
        print(f"[{i+1}/{len(data['recipes'])}] Searching for: {r['name']}")
        
        current_img = r.get("imageUrl", "")
        # Always overwrite unsplash or the placeholder kisir-yemekcom
        if "unsplash.com" in current_img or "kisir" in current_img or not current_img:
            new_url = fetch_nefis_search_image(r['name'])
            if new_url:
                print(f"  => Found on nefis: {new_url}")
                r["imageUrl"] = new_url
                updated += 1
                if updated % 5 == 0:
                    with open('assets/recipes/recipes.json', 'w') as f:
                        json.dump(data, f, ensure_ascii=False, indent=2)
            else:
                print("  => NOT FOUND")
            time.sleep(2)
        else:
            print("  => Skipping, already has a valid image.")
            
    if updated > 0:
        with open('assets/recipes/recipes.json', 'w') as f:
            json.dump(data, f, ensure_ascii=False, indent=2)
        print(f"\\nSuccessfully updated {updated} recipes with new images.")

if __name__ == "__main__":
    main()
