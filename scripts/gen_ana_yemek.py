#!/usr/bin/env python3
import json
R = []
def a(id,nm,bs,rt,mt,cat,df,pt,hl,img,ing,st,tp):
    ingredients = {k:{"amount":v[0],"unit":v[1]} for k,v in ing.items()}
    steps = [{"description":s[0],"actionType":s[1],**({"durationInSeconds":s[2]} if len(s)>2 and s[2] else {})} for s in st]
    R.append({"id":id,"name":nm,"baseServings":bs,"rating":rt,"type":"Ana Yemek","mealType":mt,"category":cat,"difficulty":df,"prepTimeMinutes":pt,"healthLabels":hl,"imageUrl":img,"ingredients":ingredients,"steps":steps,"tips":tp})

a("penne-arabiata","Penne Arabiata",2,4.7,"Öğle Yemeği","Makarna","Orta",20,[],
  "https://images.unsplash.com/photo-1563379926898-05f4575a45d8?auto=format&fit=crop&w=800&q=80",
  {"penne makarna":(250,"gram"),"domates sosu":(1.5,"su bardağı"),"sarımsak":(3,"diş"),"zeytinyağı":(3,"yemek kaşığı"),"pul biber":(1,"tatlı kaşığı"),"taze fesleğen":(4,"yaprak"),"parmesan":(2,"yemek kaşığı"),"tuz":(1,"tatlı kaşığı")},
  [("Makarnayı bol tuzlu kaynar suda al dente olacak şekilde haşlayın.","boil",600),("Zeytinyağında dilimlenmiş sarımsakları ve pul biberi hafifçe soteleyin.","fry",120),("Sarımsaklar pembeleşince domates sosunu ekleyin. Koyulaşana kadar kaynatın.","boil",300),("Süzülen makarnayı sosa ekleyin, birkaç dakika çevirin.","mix",120),("Taze fesleğen ve parmesan ile servis yapın.","sprinkle")],
  ["Makarna suyundan yarım kepçe ayırıp sosa eklerseniz makarna sosu çok daha iyi tutar.","Sarımsakları kavururken ateş harlı olmasın, yanık sarımsak acı tat verir.","Fesleğeni ocaktan aldıktan sonra ekleyin, pişerse kararıp aromasını kaybeder."])

a("firinda-somon","Fırında Sarımsaklı Somon",2,4.6,"Akşam Yemeği","Balık","Orta",30,["Yüksek Protein","Düşük Kalorili","Diyet"],
  "https://images.unsplash.com/photo-1519708227418-c8fd9a32b7a2?auto=format&fit=crop&w=800&q=80",
  {"somon fileto":(2,"dilim"),"zeytinyağı":(3,"yemek kaşığı"),"limon suyu":(2,"yemek kaşığı"),"sarımsak":(2,"diş"),"tuz":(1,"tatlı kaşığı"),"karabiber":(0.5,"tatlı kaşığı"),"biberiye":(1,"dal")},
  [("Fırını 190 dereceye ısıtın.","bake"),("Zeytinyağı, limon suyu, ezilmiş sarımsak, tuz ve karabiberi karıştırarak marinasyon hazırlayın.","mix"),("Somon filetolarını yağlı kağıt üzerine yerleştirip sosu her tarafına sürün.","arrange"),("Biberiye yapraklarını üzerine serpin.","sprinkle"),("Fırında 15 dakika pişirin.","bake",900)],
  ["Somon çabuk kurur, 20 dakikadan fazla tutmayın.","Balığı sosta 15 dakikadan fazla bekletmeyin, asit dokuyu bozar.","Yanına limon dilimleri ile servis edin."])

a("firinda-patates","Fırında Baharatlı Patates",3,4.8,"Öğle Yemeği","Sebze","Kolay",45,[],
  "https://images.unsplash.com/photo-1573080496219-bb080dd4f877?auto=format&fit=crop&w=800&q=80",
  {"patates":(4,"adet"),"zeytinyağı":(4,"yemek kaşığı"),"kırmızı toz biber":(1.5,"tatlı kaşığı"),"pul biber":(1,"tatlı kaşığı"),"kuru kekik":(1.5,"tatlı kaşığı"),"tuz":(1.5,"tatlı kaşığı"),"sarımsak tozu":(1,"tatlı kaşığı")},
  [("Patatesleri soymadan iri dilimler halinde kesin.","chop"),("Soğuk suda 15 dakika bekletip nişastasını alın, kurulayın.","rest",900),("Zeytinyağı ve tüm baharatları karıştırın.","mix"),("Patatesleri baharat sosuna bulayın.","mix"),("Yağlı kağıt serili tepsiye üst üste gelmeyecek şekilde dizin.","arrange"),("210 derece fırında 35 dakika, dışı çıtır olana kadar pişirin.","bake",2100)],
  ["Soğuk suda bekletmek ve kurulamak çıtırlığın sırrıdır.","Tepsiye dizerken birbirine değmesin, yoksa buharda haşlanır.","Taze sarımsak fırında yanar, sarımsak tozu kullanın."])

a("tavuk-sote","Tavuk Sote",4,4.6,"Akşam Yemeği","Tavuk","Kolay",35,[],
  "https://images.unsplash.com/photo-1604908176997-125f25cc6f3d?auto=format&fit=crop&w=800&q=80",
  {"tavuk göğsü":(500,"gram"),"kuru soğan":(1,"adet"),"domates":(2,"adet"),"sivri biber":(3,"adet"),"sarımsak":(2,"diş"),"zeytinyağı":(3,"yemek kaşığı"),"domates salçası":(1,"yemek kaşığı"),"tuz":(1.5,"tatlı kaşığı"),"karabiber":(0.5,"tatlı kaşığı"),"pul biber":(0.5,"tatlı kaşığı")},
  [("Tavuk göğsünü kuşbaşı doğrayın. Zeytinyağında yüksek ateşte mühürleyin.","fry",300),("Tavukları kenara alın. Aynı tavada soğan ve biberleri kavurun.","fry",180),("Sarımsak ve salçayı ekleyip 1 dakika kavurun.","fry",60),("Doğranmış domatesleri ekleyip 5 dakika pişirin.","boil",300),("Tavukları geri ekleyin, baharatları ilave edin. Kısık ateşte 10 dakika pişirin.","boil",600)],
  ["Tavuğu önce yüksek ateşte mühürlemek suyunun içinde kalmasını sağlar.","Salçayı kavurmak acılığını alır ve rengini koyulaştırır.","Tavuk soteyi pilavla veya ekmek ile servis edin."])

a("etli-kuru-fasulye","Etli Kuru Fasulye",6,4.8,"Akşam Yemeği","Et Yemekleri","Orta",90,["Yüksek Protein"],
  "https://images.unsplash.com/photo-1534939561126-855b8675edd7?auto=format&fit=crop&w=800&q=80",
  {"kuru fasulye":(2,"su bardağı"),"kuşbaşı et":(300,"gram"),"kuru soğan":(1,"adet"),"domates salçası":(2,"yemek kaşığı"),"biber salçası":(1,"yemek kaşığı"),"sıvı yağ":(3,"yemek kaşığı"),"sıcak su":(5,"su bardağı"),"tuz":(2,"tatlı kaşığı"),"karabiber":(0.5,"tatlı kaşığı"),"pul biber":(0.5,"tatlı kaşığı")},
  [("Kuru fasulyeleri bir gece önceden bol suda ıslatın.","rest"),("Eti sıvı yağda yüksek ateşte mühürleyip suyunu çekene kadar kavurun.","fry",480),("Doğranmış soğanı ekleyip pembeleşene kadar kavurun.","fry",180),("Salçaları ekleyip 2 dakika kavurun.","fry",120),("Süzülen fasulyeleri ve sıcak suyu ekleyin. Kaynayınca kısık ateşte 1 saat pişirin.","boil",3600),("Tuz ve baharatları ekleyip 10 dakika daha pişirin.","mix",600)],
  ["Fasulyeleri mutlaka bir gece ıslatın, yoksa saatlerce pişseniz bile sert kalır.","Sıcak su kullanmak pişme süresini kısaltır, soğuk su eti sertleştirir.","Pilav ile servis klasik ve en lezzetli kombinasyondur."])

a("izmir-kofte","İzmir Köfte",4,4.7,"Akşam Yemeği","Et Yemekleri","Orta",50,[],
  "https://images.unsplash.com/photo-1529042410759-befb1204b468?auto=format&fit=crop&w=800&q=80",
  {"kıyma":(400,"gram"),"patates":(3,"adet"),"domates":(3,"adet"),"sivri biber":(3,"adet"),"kuru soğan":(1,"adet"),"galeta unu":(3,"yemek kaşığı"),"yumurta":(1,"adet"),"domates salçası":(1,"yemek kaşığı"),"sıcak su":(1,"su bardağı"),"zeytinyağı":(3,"yemek kaşığı"),"tuz":(1.5,"tatlı kaşığı"),"karabiber":(0.5,"tatlı kaşığı"),"kimyon":(0.5,"tatlı kaşığı")},
  [("Kıyma, rendelenmiş soğan, galeta unu, yumurta ve baharatları yoğurup köfteler şekillendirin.","mix",180),("Köfteleri zeytinyağında her tarafı kızarana kadar pişirin.","fry",300),("Patatesleri kalın dilimleyin, biberleri halka kesin. Domatesleri dilimleyin.","chop"),("Fırın tepsisine patatesleri dizin, üzerine köfteleri ve sebzeleri yerleştirin.","arrange"),("Salçayı sıcak suda eritip üzerine dökün. 200 derece fırında 30 dakika pişirin.","bake",1800)],
  ["Köfteleri önceden tavada kızartmak fırında dağılmasını önler.","Patatesleri kalın kesmek fırında erimesini engeller.","Sıcak su ile salça karışımı sebzelerin güzelce pişmesini sağlar."])

a("tavuklu-pilav","Tavuklu Pilav",4,4.5,"Öğle Yemeği","Tavuk","Kolay",40,[],
  "https://images.unsplash.com/photo-1596797038530-2c107229654b?auto=format&fit=crop&w=800&q=80",
  {"pirinç":(2,"su bardağı"),"tavuk göğsü":(300,"gram"),"tereyağı":(2,"yemek kaşığı"),"sıvı yağ":(1,"yemek kaşığı"),"şehriye":(1,"yemek kaşığı"),"tavuk suyu":(3.5,"su bardağı"),"tuz":(1.5,"tatlı kaşığı"),"karabiber":(0.5,"tatlı kaşığı")},
  [("Pirinci bol suda yıkayıp 20 dakika ılık tuzlu suda bekletin.","rest",1200),("Tavuk göğsünü haşlayıp didikleyin. Suyunu ayırın.","boil",1200),("Tencerede tereyağı ve sıvı yağda şehriyeleri kavurun.","fry",120),("Süzülen pirinci ekleyip 2 dakika kavurun. Tavuk suyunu ekleyin.","boil"),("Kaynayınca kısık ateşte 15 dakika pişirin. Didiklenmiş tavuğu karıştırıp 5 dakika dinlendirin.","rest",900)],
  ["Pirinci ılık tuzlu suda bekletmek nişastasını alır, pilavın tane tane olmasını sağlar.","Tavuk suyu kullanmak pilava inanılmaz bir lezzet katar.","Pişirdikten sonra kağıt havlu koyup kapağı kapatıp 5 dakika dinlendirin."])

a("kori-soslu-tavuk","Köri Soslu Tavuk",4,4.6,"Akşam Yemeği","Tavuk","Orta",35,["Yüksek Protein"],
  "https://images.unsplash.com/photo-1565557623262-b51c2513a641?auto=format&fit=crop&w=800&q=80",
  {"tavuk göğsü":(500,"gram"),"kuru soğan":(1,"adet"),"sarımsak":(2,"diş"),"krema":(1,"su bardağı"),"köri tozu":(2,"tatlı kaşığı"),"zerdeçal":(0.5,"tatlı kaşığı"),"domates salçası":(1,"yemek kaşığı"),"zeytinyağı":(2,"yemek kaşığı"),"tuz":(1,"tatlı kaşığı")},
  [("Tavuğu kuşbaşı doğrayıp zeytinyağında yüksek ateşte her tarafını mühürleyin.","fry",300),("Tavukları çıkarın. Aynı tavada soğan ve sarımsağı kavurun.","fry",180),("Köri, zerdeçal ve salçayı ekleyip 1 dakika kavurun.","fry",60),("Kremayı ekleyip karıştırın. Tavukları geri koyun.","pour"),("Kısık ateşte sos koyulaşana kadar 15 dakika pişirin.","boil",900)],
  ["Köri tozunu yağda kavurmak aromasının açılmasını sağlar, direkt kremaya eklemeyin.","Tavuğu önceden mühürlemek suyunu içinde tutar, yumuşak ve sulu kalır.","Basmati pilavı ile servis edin, köri sosu pilavla harika uyum sağlar."])

a("karniyarik","Karnıyarık",4,4.8,"Akşam Yemeği","Et Yemekleri","Orta",60,[],
  "https://images.unsplash.com/photo-1583224874284-3309c4b01411?auto=format&fit=crop&w=800&q=80",
  {"patlıcan":(4,"adet"),"kıyma":(300,"gram"),"kuru soğan":(1,"adet"),"domates":(3,"adet"),"sivri biber":(2,"adet"),"sarımsak":(2,"diş"),"domates salçası":(1,"yemek kaşığı"),"sıvı yağ":(1,"su bardağı"),"tuz":(1.5,"tatlı kaşığı"),"karabiber":(0.5,"tatlı kaşığı")},
  [("Patlıcanları alacalı soyup tuzlu suda 20 dakika bekletin.","rest",1200),("Patlıcanları kurulayıp kızgın yağda kızartın. Kağıt havluya alın.","fry",600),("İç harç: Soğanı kavurun, kıymayı ekleyip suyunu çekene kadar pişirin.","fry",480),("Salça, doğranmış domates ve baharatları ekleyip 5 dakika pişirin.","boil",300),("Patlıcanları ortadan yarın, iç harcı doldurun. Üzerine domates ve biber dizin.","arrange"),("Tepsiye yerleştirip 180 derece fırında 25 dakika pişirin.","bake",1500)],
  ["Patlıcanları tuzlu suda bekletmek hem acılığını alır hem yağ emmesini azaltır.","Kıymalı harcın suyunu tamamen çekmesi gerekir, sulu kalırsa patlıcan yumuşar.","Fırına vermeden üzerine biraz sıcak su eklemek patlıcanların kurumadan pişmesini sağlar."])

a("sebzeli-makarna","Sebzeli Makarna",4,4.4,"Öğle Yemeği","Makarna","Kolay",25,[],
  "https://images.unsplash.com/photo-1473093295043-cdd812d0e601?auto=format&fit=crop&w=800&q=80",
  {"spagetti":(300,"gram"),"kabak":(1,"adet"),"kırmızı biber":(1,"adet"),"mantar":(6,"adet"),"sarımsak":(2,"diş"),"zeytinyağı":(3,"yemek kaşığı"),"tuz":(1,"tatlı kaşığı"),"karabiber":(0.5,"tatlı kaşığı"),"parmesan":(2,"yemek kaşığı")},
  [("Makarnayı tuzlu kaynar suda al dente haşlayın. 1 kepçe makarna suyu ayırın.","boil",600),("Sebzeleri julyen doğrayın. Zeytinyağında sarımsak ve mantarları kavurun.","fry",180),("Kabak ve biberi ekleyip 3-4 dakika soteleyin.","fry",240),("Makarnayı süzüp sebzeli tavaya ekleyin. Makarna suyundan ekleyip harmanlayın.","mix",120),("Parmesan ve karabiber ile servis yapın.","sprinkle")],
  ["Sebzeleri çok pişirmeyin, hafif çıtır kalmaları hem lezzet hem doku açısından önemlidir.","Makarna suyu nişasta içerir, sosun makarnaya yapışmasını sağlar.","Parmesan yerine lor veya ricotta peyniri de kullanabilirsiniz."])

a("karnabahar-graten","Karnabahar Graten",4,4.5,"Akşam Yemeği","Sebze","Orta",40,[],
  "https://images.unsplash.com/photo-1588165171080-c89acfa5ee83?auto=format&fit=crop&w=800&q=80",
  {"karnabahar":(1,"adet"),"süt":(2,"su bardağı"),"un":(2,"yemek kaşığı"),"tereyağı":(2,"yemek kaşığı"),"kaşar peyniri":(100,"gram"),"tuz":(1,"tatlı kaşığı"),"karabiber":(0.5,"tatlı kaşığı"),"muskat":(0.25,"tatlı kaşığı")},
  [("Karnabaharı çiçeklere ayırıp tuzlu suda 5 dakika haşlayın. Sert kalmalı.","boil",300),("Beşamel: Tereyağında unu kavurun, sütü azar azar ekleyerek koyulaşana kadar pişirin.","mix",300),("Tuz, karabiber ve muskat ekleyin. Yarısı kaşarı ilave edin.","mix"),("Karnabaharları fırın kabına dizin, üzerine beşamel dökün.","pour"),("Kalan kaşarı serpin. 200 derece fırında 20 dakika kızarana kadar pişirin.","bake",1200)],
  ["Karnabaharı çok haşlamayın, fırında da pişeceği için yarı pişmiş bırakın.","Beşamel yaparken sütü soğuk ekleyin ve sürekli çırpın, topaklanmaz.","Üzerine galeta unu serpmek ekstra çıtırlık katar."])

a("etli-nohut","Etli Nohut Yemeği",6,4.5,"Akşam Yemeği","Et Yemekleri","Orta",80,["Yüksek Protein"],
  "https://images.unsplash.com/photo-1547592180-85f173990554?auto=format&fit=crop&w=800&q=80",
  {"nohut":(2,"su bardağı"),"kuşbaşı et":(300,"gram"),"kuru soğan":(1,"adet"),"domates salçası":(1,"yemek kaşığı"),"tereyağı":(2,"yemek kaşığı"),"sıcak su":(5,"su bardağı"),"tuz":(2,"tatlı kaşığı"),"karabiber":(0.5,"tatlı kaşığı")},
  [("Nohutu bir gece önceden ıslatın.","rest"),("Eti tereyağında yüksek ateşte mühürleyip kavurun.","fry",480),("Doğranmış soğanı ekleyip kavurun. Salçayı ilave edip 1 dakika kavurun.","fry",180),("Süzülen nohutu ve sıcak suyu ekleyin. Kaynayınca kısık ateşte yumuşayana kadar pişirin.","boil",3600),("Tuz ve baharatları ekleyip 10 dakika daha pişirin.","mix",600)],
  ["Nohutu mutlaka bir gece ıslatın, pişme süresini yarıya indirir.","Etin suyunu tamamen çekmesi gerekir, su çekmeden nohut eklemeyin.","Pilavla veya ekmek ile servis edin."])

a("sebzeli-levrek","Fırında Sebzeli Levrek",2,4.7,"Akşam Yemeği","Balık","Orta",35,["Yüksek Protein","Düşük Kalorili","Diyet"],
  "https://images.unsplash.com/photo-1534604973900-c43ab4c2e0ab?auto=format&fit=crop&w=800&q=80",
  {"levrek":(1,"adet"),"patates":(2,"adet"),"domates":(2,"adet"),"sivri biber":(2,"adet"),"limon":(1,"adet"),"zeytinyağı":(3,"yemek kaşığı"),"sarımsak":(2,"diş"),"tuz":(1,"tatlı kaşığı"),"karabiber":(0.5,"tatlı kaşığı"),"kekik":(1,"tatlı kaşığı")},
  [("Fırını 190 dereceye ısıtın. Patatesleri ince dilimleyin, fırın kabının tabanına dizin.","arrange"),("Levreği temizleyip karın boşluğuna limon dilimleri ve sarımsak koyun.","arrange"),("Balığı patateslerin üzerine yerleştirin. Etrafına domates ve biber dilimlerini dizin.","arrange"),("Zeytinyağı, tuz, karabiber ve kekik ile her yeri gezdirin.","sprinkle"),("Fırında 25-30 dakika pişirin.","bake",1800)],
  ["Balığın gözü beyazlaşmışsa piştir demektir, fazla pişirmeyin kurutur.","Patatesleri ince kesmek balıkla aynı anda pişmesini sağlar.","Fırından çıkınca üzerine taze limon sıkarak servis edin."])

a("firinda-tavuk-baget","Fırında Soslu Tavuk Baget",4,4.7,"Akşam Yemeği","Tavuk","Kolay",50,["Yüksek Protein"],
  "https://images.unsplash.com/photo-1598103442097-8b74394b95c6?auto=format&fit=crop&w=800&q=80",
  {"tavuk baget":(8,"adet"),"zeytinyağı":(3,"yemek kaşığı"),"soya sosu":(2,"yemek kaşığı"),"bal":(2,"yemek kaşığı"),"sarımsak":(3,"diş"),"tuz":(1,"tatlı kaşığı"),"karabiber":(0.5,"tatlı kaşığı"),"kekik":(1,"tatlı kaşığı")},
  [("Zeytinyağı, soya sosu, bal, ezilmiş sarımsak ve baharatları karıştırarak marinasyon hazırlayın.","mix"),("Bagetleri marine edip en az 30 dakika buzdolabında dinlendirin.","rest",1800),("Fırın tepsisine yağlı kağıt serin, bagetleri dizin.","arrange"),("200 derece fırında 20 dakika pişirin, çevirip 15 dakika daha pişirin.","bake",2100),("Son 5 dakika ızgaraya alıp üstünü kızartın.","bake",300)],
  ["Marine etme süresi ne kadar uzun olursa tavuk o kadar lezzetli olur, ideal 2-4 saattir.","Pişirme sırasında bagetleri bir kez çevirmek her tarafının eşit kızarmasını sağlar.","Bal yanmaya meyillidir, fırının son 10 dakikasında kontrol edin."])

with open("/Users/siyamimertatak/tarifavcisi/assets/recipes/ana_yemek.json","w",encoding="utf-8") as f:
    json.dump({"category":"Ana Yemek","recipes":R},f,ensure_ascii=False,indent=2)
print(f"Generated {len(R)} recipes")
