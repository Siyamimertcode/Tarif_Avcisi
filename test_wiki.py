import urllib.request
import urllib.parse
import json

def fetch_wiki_image(recipe_name):
    query = urllib.parse.quote(recipe_name)
    search_url = f"https://tr.wikipedia.org/w/api.php?action=query&list=search&srsearch={query}&utf8=&format=json"
    
    try:
        req = urllib.request.Request(search_url, headers={'User-Agent': 'Mozilla/5.0'})
        res = urllib.request.urlopen(req, timeout=10).read().decode('utf-8')
        data = json.loads(res)
        
        if data['query']['search']:
            title = data['query']['search'][0]['title']
            
            # Fetch image
            title_quoted = urllib.parse.quote(title)
            img_url = f"https://tr.wikipedia.org/w/api.php?action=query&prop=pageimages&format=json&piprop=original&titles={title_quoted}"
            req2 = urllib.request.Request(img_url, headers={'User-Agent': 'Mozilla/5.0'})
            res2 = urllib.request.urlopen(req2, timeout=10).read().decode('utf-8')
            data2 = json.loads(res2)
            
            pages = data2['query']['pages']
            for page_id in pages:
                if 'original' in pages[page_id]:
                    return pages[page_id]['original']['source']
    except Exception as e:
        print(f"Error: {e}")
    return None

print("Sütlü İrmik Tatlısı:", fetch_wiki_image("Sütlü İrmik Tatlısı"))
print("Spoonful:", fetch_wiki_image("Spoonful"))
print("Bisküvili Pasta:", fetch_wiki_image("Bisküvili Pasta"))
print("Tavuklu Pilav:", fetch_wiki_image("Tavuklu Pilav"))
