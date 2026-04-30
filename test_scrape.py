import urllib.request
import urllib.parse
import re

def search_nefis(recipe_name):
    query = urllib.parse.quote_plus(recipe_name)
    url = f"https://www.nefisyemektarifleri.com/?s={query}"
    req = urllib.request.Request(url, headers={'User-Agent': 'Mozilla/5.0'})
    try:
        html = urllib.request.urlopen(req).read().decode('utf-8')
        # Find first recipe link: <a href="https://www.nefisyemektarifleri.com/kuru-fasulye-tarifi/"
        matches = re.findall(r'href="(https://www\.nefisyemektarifleri\.com/[^/]+-tarifi/?[^"]*)"', html)
        if matches:
            recipe_url = matches[0]
            print(f"Found recipe URL: {recipe_url}")
            req2 = urllib.request.Request(recipe_url, headers={'User-Agent': 'Mozilla/5.0'})
            html2 = urllib.request.urlopen(req2).read().decode('utf-8')
            # Find og:image
            img_match = re.search(r'<meta property="og:image" content="([^"]+)"', html2)
            if img_match:
                print(f"Found image: {img_match.group(1)}")
                return img_match.group(1)
    except Exception as e:
        print(f"Error: {e}")
    return None

search_nefis("kuru fasulye")
search_nefis("yaprak sarma")
