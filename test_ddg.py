import urllib.request
import urllib.parse
import re

def search_ddg(query):
    q = urllib.parse.quote_plus(query)
    url = f"https://html.duckduckgo.com/html/?q={q}"
    req = urllib.request.Request(url, headers={'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64)'})
    try:
        html = urllib.request.urlopen(req).read().decode('utf-8')
        matches = re.findall(r'href="([^"]+nefisyemektarifleri\.com/[^/]+-tarifi/?[^"]*)"', html)
        if matches:
            # DuckDuckGo uses redirect URLs like /l/?uddg=https://...
            link = urllib.parse.unquote(matches[0].split('uddg=')[1].split('&')[0])
            print("Link:", link)
            req2 = urllib.request.Request(link, headers={'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64)'})
            html2 = urllib.request.urlopen(req2).read().decode('utf-8')
            img_match = re.search(r'<meta property="og:image" content="([^"]+)"', html2)
            if img_match:
                print("Img:", img_match.group(1))
    except Exception as e:
        print("Error:", e)

search_ddg("site:nefisyemektarifleri.com kuru fasulye")
