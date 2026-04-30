import json
import time
import urllib.request
import re
import ssl
import glob
from googlesearch import search

ctx = ssl.create_default_context()
ctx.check_hostname = False
ctx.verify_mode = ssl.CERT_NONE

def get_html(url):
    req = urllib.request.Request(url, headers={'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko)'})
    try:
        return urllib.request.urlopen(req, context=ctx, timeout=10).read().decode('utf-8')
    except Exception as e:
        print(f"Failed to fetch {url}: {e}")
        return ""

def get_image_from_url(url):
    html = get_html(url)
    img_match = re.search(r'<meta property="og:image" content="([^"]+)"', html)
    if img_match and 'avatar' not in img_match.group(1):
        img_url = img_match.group(1)
        # Remove resize paths from yemek.com / lezzet.com.tr to get high-res images
        if 'yemek.com' in img_url:
            img_url = re.sub(r'mncrop/\d+/\d+/', '', img_url)
            img_url = re.sub(r'mnresize/\d+/\d+/', '', img_url)
        return img_url
    return None

def find_image_for_recipe(recipe_name):
    # Use reliable domains for professional and watermark-free images
    query = f'site:yemek.com/tarif OR site:lezzet.com.tr "{recipe_name}" tarifi'
    
    try:
        results = list(search(query, num_results=3, sleep_interval=2))
        for url in results:
            if '/tarif/' in url or 'lezzet.com.tr' in url:
                if 'kategori' in url or 'video' in url or 'defter' in url:
                    continue
                img = get_image_from_url(url)
                if img: 
                    # Extra check for watermark indicators in image urls if possible, though yemek.com is usually fine
                    return img, url
    except Exception as e:
        print(f"Error searching {query}: {e}")
    return None, None

def main():
    files = glob.glob('assets/recipes/*.json')
    # Filter out empty or recipes.json if it's an aggregate
    files = [f for f in files if "recipes.json" not in f]
    
    updated_recipes = []
    
    for file_path in files:
        with open(file_path, 'r', encoding='utf-8') as f:
            try:
                data = json.load(f)
            except:
                continue
                
        if 'recipes' not in data:
            continue
            
        updatedCount = 0
        for i, r in enumerate(data['recipes']):
            print(f"[{file_path}] Searching for: {r['name']}")
            
            new_url, source = find_image_for_recipe(r['name'])
            if new_url:
                print(f"  => Found ({source}): {new_url}")
                r["imageUrl"] = new_url
                updatedCount += 1
                updated_recipes.append(r['name'])
                
                # Save dynamically so progress is not lost
                with open(file_path, 'w', encoding='utf-8') as fw:
                    json.dump(data, fw, ensure_ascii=False, indent=2)
            else:
                print("  => NOT FOUND")
                
            time.sleep(2) # Protect against ratelimits
            
    print(f"\nİşlem tamamlandı. Güncellenen yemekler:")
    for m in updated_recipes:
        print(f"- {m}")

if __name__ == "__main__":
    main()
