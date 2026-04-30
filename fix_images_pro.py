import json
import glob
import time
from duckduckgo_search import DDGS
from urllib.parse import urlparse

# Domains known for heavy watermarks or text overlays or bad images
BANNED_DOMAINS = [
    "nefisyemektarifleri", "istock", "shutterstock", "alamy", "123rf",
    "depositphotos", "dreamstime", "youtube.com", "ytimg.com", "pinterest",
    "freepik", "unsplash.com" # unsplash is often wrong abstract images
]

# Domains known for good, clean, HD food photography (bonus)
PREFERRED_DOMAINS = [
    "lezzet.com.tr", "hurriyet.com.tr", "haberturk.com", "milliyet.com.tr", 
    "sozcu.com.tr", "sabah.com.tr", "yemek.com" # Yemek.com sometimes has a tiny watermark but is usually very accurate.
]

def is_banned(url):
    url_lower = url.lower()
    for b in BANNED_DOMAINS:
        if b in url_lower:
            return True
    return False

def fetch_pro_image(recipe_name):
    query = f"{recipe_name} tarifi yüksek çözünürlük"
    # Also try just the dish name for cleaner photos if needed, but 'tarifi' finds actual dish photos.
    try:
        with DDGS() as ddgs:
            results = list(ddgs.images(query, max_results=15))
            
            # 1. Try to find a PREFERRED domain first
            for r in results:
                url = r.get('image', '')
                if not is_banned(url):
                    for p in PREFERRED_DOMAINS:
                        if p in url.lower():
                            return url
            
            # 2. If no preferred domain, find the first non-banned
            for r in results:
                url = r.get('image', '')
                if not is_banned(url):
                    return url
                    
            # 3. Fallback to just the recipe name without 'tarifi'
            query2 = f"{recipe_name} yemek fotograflari"
            results2 = list(ddgs.images(query2, max_results=10))
            for r in results2:
                url = r.get('image', '')
                if not is_banned(url):
                    return url
                    
            if results:
                return results[0]['image']
    except Exception as e:
        print(f"Error fetching {query}: {e}")
    return None

def main():
    files = glob.glob('assets/recipes/*.json')
    for file_path in files:
        with open(file_path, 'r', encoding='utf-8') as f:
            try:
                data = json.load(f)
            except:
                continue
                
        if 'recipes' not in data:
            continue
            
        updated_count = 0
        for i, r in enumerate(data['recipes']):
            name = r['name']
            current_img = r.get("imageUrl", "")
            
            # Let's ALWAYS replace if it's from unsplash, nefisyemektarifleri, or empty
            # Actually, to make sure 100% of images are accurate & pro, let's replace all that are banned
            # or if the user thinks 95% are wrong, it means even yemek.com images might be mismatched.
            # But wait, yemek.com is usually accurate if fetched correctly. 
            # Let's force replace everything that is unsplash or banned. 
            # User says "yüzde 95 i yanlış... nefis, unsplash". Let's aggressively replace.
            
            needs_update = False
            if not current_img or is_banned(current_img) or "unsplash.com" in current_img:
                needs_update = True
            
            if needs_update:
                print(f"[{file_path}] Fixing: {name} (Current: {current_img})")
                new_img = fetch_pro_image(name)
                if new_img:
                    print(f"  => NEW: {new_img}")
                    r["imageUrl"] = new_img
                    updated_count += 1
                    time.sleep(1) # rate limit
                else:
                    print(f"  => FAILED to find image")
        
        if updated_count > 0:
            with open(file_path, 'w', encoding='utf-8') as f:
                json.dump(data, f, ensure_ascii=False, indent=2)
            print(f"Updated {updated_count} recipes in {file_path}")

if __name__ == '__main__':
    main()
