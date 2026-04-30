from duckduckgo_search import DDGS

try:
    with DDGS() as ddgs:
        results = list(ddgs.images("Kuru Fasulye tarifi", max_results=3))
        for r in results:
            print(r['image'])
except Exception as e:
    print("Error:", e)
