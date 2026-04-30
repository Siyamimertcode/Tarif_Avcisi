import json
import time
from duckduckgo_search import DDGS

def get_image(recipe_name):
    # Try nefis yemek tarifleri first
    queries = [
        f"site:nefisyemektarifleri.com {recipe_name}",
        f"site:yemek.com {recipe_name}",
        f"{recipe_name} yemeği tarifi"
    ]
    
    with DDGS() as ddgs:
        for query in queries:
            try:
                results = list(ddgs.images(query, max_results=3))
                for r in results:
                    img_url = r.get('image')
                    if img_url:
                        # Avoid avatars or weird icons
                        if "avatar" not in img_url and "icon" not in img_url:
                            return img_url, query.split(' ')[0]
            except Exception as e:
                print(f"Error searching {query}: {e}")
                time.sleep(1)
                
    return None, None

def main():
    # Read the JSON
    with open('assets/recipes/recipes.json', 'r') as f:
        data = json.load(f)
    
    updated = 0
    for i, r in enumerate(data['recipes']):
        print(f"[{i+1}/{len(data['recipes'])}] Searching for: {r['name']}")
        new_url, source = get_image(r['name'])
        if new_url:
            print(f"  => Found ({source}): {new_url}")
            r["imageUrl"] = new_url
            updated += 1
        else:
            print("  => NOT FOUND")
        time.sleep(1.5) # Be nice to DDG
        
    # Write back
    if updated > 0:
        with open('assets/recipes/recipes.json', 'w') as f:
            json.dump(data, f, ensure_ascii=False, indent=2)
        print(f"\\nSuccessfully updated {updated} recipes with new images.")

if __name__ == "__main__":
    main()
