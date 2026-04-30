import json
import time
from duckduckgo_search import DDGS

def fetch_image_ddg(recipe_name):
    query = f"{recipe_name} tarifi yemek.com"
    try:
        with DDGS() as ddgs:
            results = list(ddgs.images(query, max_results=5))
            for r in results:
                img_url = r['image']
                # Try to find a yemek.com image first
                if "yemek.com" in img_url:
                    return img_url
            # Fallback to the first result if no yemek.com image
            if results:
                # filter out nefisyemektarifleri to avoid watermarks
                for r in results:
                    if "nefisyemektarifleri" not in r['image']:
                        return r['image']
                return results[0]['image']
    except Exception as e:
        print(f"Error fetching {query}: {e}")
    return None

def main():
    with open('assets/recipes/recipes.json', 'r') as f:
        data = json.load(f)
        
    updated = 0
    for i, r in enumerate(data['recipes']):
        print(f"[{i+1}/{len(data['recipes'])}] Searching for: {r['name']}")
        
        current_img = r.get("imageUrl", "")
        # We want to replace nefisyemektarifleri because it has watermarks
        if "nefisyemektarifleri.com" in current_img or "unsplash.com" in current_img:
            new_url = fetch_image_ddg(r['name'])
            if new_url:
                print(f"  => Found new image: {new_url}")
                r["imageUrl"] = new_url
                updated += 1
                if updated % 5 == 0:
                    with open('assets/recipes/recipes.json', 'w') as f:
                        json.dump(data, f, ensure_ascii=False, indent=2)
            else:
                print("  => NOT FOUND")
            time.sleep(2)  # Delay to avoid rate limit
        else:
            print(f"  => Skipping, already has a valid non-watermarked image: {current_img}")
            
    if updated > 0:
        with open('assets/recipes/recipes.json', 'w') as f:
            json.dump(data, f, ensure_ascii=False, indent=2)
        print(f"\\nSuccessfully updated {updated} recipes with new unwatermarked images.")

if __name__ == "__main__":
    main()
