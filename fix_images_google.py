import json
import time
import urllib.request
import re
import ssl
from googlesearch import search

ctx = ssl.create_default_context()
ctx.check_hostname = False
ctx.verify_mode = ssl.CERT_NONE

def get_html(url):
    req = urllib.request.Request(url, headers={'User-Agent': 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko)'})
    try:
        return urllib.request.urlopen(req, context=ctx, timeout=10).read().decode('utf-8')
    except Exception as e:
        print(f"Failed to fetch {url}: {e}")
        return ""

def get_image_from_url(url):
    html = get_html(url)
    img_match = re.search(r'<meta property="og:image" content="([^"]+)"', html)
    if img_match and 'avatar' not in img_match.group(1):
        return img_match.group(1)
    return None

def find_image_for_recipe(recipe_name):
    # Try nefis yemek tarifleri first
    queries = [
        f'site:nefisyemektarifleri.com "{recipe_name}" tarifi',
        f'site:yemek.com "{recipe_name}" tarifi'
    ]
    
    for query in queries:
        try:
            results = list(search(query, num_results=3, sleep_interval=2))
            for url in results:
                if 'nefisyemektarifleri.com' in url and ('-tarifi' in url or '/tarif/' in url):
                    # Exclude categories or videos
                    if 'kategori' in url or 'video' in url or 'defter' in url:
                        continue
                    img = get_image_from_url(url)
                    if img: return img, "nefisyemektarifleri.com"
                elif 'yemek.com' in url and '/tarif/' in url:
                    img = get_image_from_url(url)
                    if img: return img, "yemek.com"
        except Exception as e:
            print(f"Error searching {query}: {e}")
    return None, None

def main():
    with open('assets/recipes/recipes.json', 'r') as f:
        data = json.load(f)
    
    updated = 0
    # Keep track of updated to save frequently
    for i, r in enumerate(data['recipes']):
        print(f"[{i+1}/{len(data['recipes'])}] Searching for: {r['name']}")
        
        # Don't update if we already found a valid non-unsplash image that isn't kisir (since we messed up kisir earlier)
        # Actually, let's just update all of them to be sure, or only update if unsplash OR kisir
        current_img = r.get("imageUrl", "")
        if "unsplash.com" in current_img or "kisir" in current_img or not current_img:
            new_url, source = find_image_for_recipe(r['name'])
            if new_url:
                print(f"  => Found ({source}): {new_url}")
                r["imageUrl"] = new_url
                updated += 1
                # Save every 5 recipes so we don't lose progress if it crashes
                if updated % 5 == 0:
                    with open('assets/recipes/recipes.json', 'w') as f:
                        json.dump(data, f, ensure_ascii=False, indent=2)
            else:
                print("  => NOT FOUND")
            time.sleep(2) # Pause between recipes to avoid rate limits
        else:
            print("  => Skipping, already has a valid image.")
            
    if updated > 0:
        with open('assets/recipes/recipes.json', 'w') as f:
            json.dump(data, f, ensure_ascii=False, indent=2)
        print(f"\\nSuccessfully updated {updated} recipes with new images.")

if __name__ == "__main__":
    main()
