import '../models/recipe.dart';

const List<Recipe> demoRecipes = <Recipe>[
  Recipe(
    name: 'Klasik Menemen',
    baseServings: 2,
    rating: 4.8,
    type: 'Ana Yemek',
    mealType: 'Kahvaltılık',
    prepTimeMinutes: 15,
    healthLabels: <String>['Yüksek Protein', 'Düşük Kalorili'],
    imageUrl: 'https://images.unsplash.com/photo-1625944525533-473f1a3d54e7?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=80',
    ingredients: <String, IngredientMeasure>{
      'yumurta': IngredientMeasure(3, 'adet'),
      'domates': IngredientMeasure(3, 'adet'),
      'sivri biber': IngredientMeasure(2, 'adet'),
      'kuru soğan': IngredientMeasure(0.5, 'adet'),
      'zeytinyağı': IngredientMeasure(2, 'yemek kaşığı'),
      'tereyağı': IngredientMeasure(1, 'tatlı kaşığı'),
      'tuz': IngredientMeasure(1, 'tatlı kaşığı'),
      'karabiber': IngredientMeasure(0.5, 'tatlı kaşığı'),
    },
    steps: <RecipeStep>[
      RecipeStep(
        description: 'İnce doğranmış kuru soğan ve ince dilimlenmiş sivri biberleri zeytinyağında yumuşayana kadar orta ateşte kavurun.',
        actionType: 'fry',
        durationInSeconds: 180, // 3 mins
      ),
      RecipeStep(
        description: 'Kabukları soyulmuş ve küp küp doğranmış domatesleri ekleyin. Kısık ateşte domatesler iyice suyunu çekip ezilene kadar pişirin.',
        actionType: 'boil',
        durationInSeconds: 300, // 5 mins
      ),
      RecipeStep(
        description: 'Tereyağını, tuzu ve karabiberi ekleyip karıştırın.',
        actionType: 'mix',
      ),
      RecipeStep(
        description: 'Yumurtaları doğrudan tavaya kırın ve çok fazla ezmeden, sarılarını hafifçe dağıtarak sulu kalacak şekilde pişirin.',
        actionType: 'fry',
        durationInSeconds: 120, // 2 mins
      ),
    ],
    tips: <String>[
      'Domatesleri doğrarken çekirdekli sulu kısımlarını çok fazla koymamaya dikkat edin, menemeniniz fazla sulanmaz.',
      'Yumurtaları eklemeden hemen önce tavaya atacağınız bir parça tereyağı menemene inanılmaz bir lezzet ve parlaklık katar.',
      'Yumurtaların tamamen katılaşmasını beklemeyin, hafif sulu kalması lezzetini artırır.',
    ],
  ),
  Recipe(
    name: 'Penne Arabiata',
    baseServings: 2,
    rating: 4.7,
    type: 'Ana Yemek',
    mealType: 'Öğle Yemeği',
    prepTimeMinutes: 20,
    healthLabels: <String>[],
    imageUrl: 'https://images.unsplash.com/photo-1552611052-33e04de081de?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=80',
    ingredients: <String, IngredientMeasure>{
      'penne makarna': IngredientMeasure(250, 'gram'),
      'domates sosu': IngredientMeasure(1.5, 'su bardağı'),
      'acı kuru biber': IngredientMeasure(3, 'adet'),
      'sarımsak': IngredientMeasure(3, 'diş'),
      'zeytinyağı': IngredientMeasure(3, 'yemek kaşığı'),
      'taze fesleğen': IngredientMeasure(4, 'yaprak'),
      'parmesan peyniri': IngredientMeasure(2, 'yemek kaşığı'),
      'tuz': IngredientMeasure(1, 'tatlı kaşığı'),
    },
    steps: <RecipeStep>[
      RecipeStep(
        description: 'Makarnayı bol tuzlu kaynar suda, paket üzerindeki süreye uygun şekilde "al dente" (hafif diri) olacak şekilde haşlayın.',
        actionType: 'boil',
        durationInSeconds: 600, // 10 mins
      ),
      RecipeStep(
        description: 'Geniş bir tavada zeytinyağını ısıtın. İnce dilimlenmiş sarımsakları ve ufalanmış acı kuru biberleri hafifçe soteleyin.',
        actionType: 'fry',
        durationInSeconds: 120,
      ),
      RecipeStep(
        description: 'Sarımsaklar pembeleşince domates sosunu ilave edin. Sos koyulaşana kadar orta ateşte kaynatın.',
        actionType: 'boil',
        durationInSeconds: 300, // 5 mins
      ),
      RecipeStep(
        description: 'Haşlanmış makarnayı süzüp sosa ekleyin, birkaç dakika sosla birlikte çevirin.',
        actionType: 'mix',
        durationInSeconds: 120,
      ),
      RecipeStep(
        description: 'Üzerine taze fesleğen yaprakları ve rendelenmiş parmesan serpiştirerek sıcak servis yapın.',
        actionType: 'sprinkle',
      ),
    ],
    tips: <String>[
      'Makarnayı haşladığınız sudan yarım kepçe ayırıp sosun içine eklerseniz, makarna sosu çok daha iyi tutacaktır.',
      'Sarımsakları kavururken ateşin çok harlı olmamasına dikkat edin, yanık sarımsak sosa acı bir tat verir.',
      'Taze fesleğeni makarnayı ocaktan aldıktan sonra ekleyin, pişerken eklenirse kararıp aromasını kaybeder.',
    ],
  ),
  Recipe(
    name: 'Çikolatalı Sufle',
    baseServings: 2,
    rating: 4.9,
    type: 'Tatlı',
    mealType: 'Ara Öğün',
    prepTimeMinutes: 25,
    healthLabels: <String>[],
    imageUrl: 'https://images.unsplash.com/photo-1624353365286-3f8d62daad51?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=80',
    ingredients: <String, IngredientMeasure>{
      'bitter çikolata': IngredientMeasure(120, 'gram'),
      'tereyağı': IngredientMeasure(50, 'gram'),
      'yumurta': IngredientMeasure(3, 'adet'),
      'toz şeker': IngredientMeasure(3, 'yemek kaşığı'),
      'un': IngredientMeasure(2.5, 'yemek kaşığı'),
      'tuz': IngredientMeasure(0.25, 'tatlı kaşığı'),
      'pudra şekeri': IngredientMeasure(1, 'yemek kaşığı'),
    },
    steps: <RecipeStep>[
      RecipeStep(
        description: 'Fırını önceden 200 dereceye ısıtın. Sufle kaplarının içini tereyağı ile yağlayıp hafifçe kakao veya un serpin.',
        actionType: 'oil',
      ),
      RecipeStep(
        description: 'Bitter çikolata ve tereyağını cam bir kaseye alın, kaynayan suyun üzerine oturtarak benmari usulü tamamen eritin.',
        actionType: 'melt',
        durationInSeconds: 300,
      ),
      RecipeStep(
        description: 'Ayrı bir kapta yumurtaları ve toz şekeri krema kıvamına gelip rengi açılana kadar mikserle çırpın.',
        actionType: 'whisk',
        durationInSeconds: 180, // 3 mins
      ),
      RecipeStep(
        description: 'Erimiş ve ilk sıcağı çıkmış çikolata karışımını yumurtalı karışıma yavaşça ekleyerek spatula ile alttan üste doğru nazikçe karıştırın.',
        actionType: 'whisk',
      ),
      RecipeStep(
        description: 'Elenmiş unu ve çok az tuzu ilave edip hamuru söndürmeden pürüzsüz olana kadar karıştırın.',
        actionType: 'mix',
      ),
      RecipeStep(
        description: 'Hamuru sufle kaplarına paylaştırın. Önceden ısıtılmış fırında tam 11 dakika pişirin. Üzerine pudra şekeri serpip bekletmeden servis yapın.',
        actionType: 'bake',
        durationInSeconds: 660, // 11 mins
      ),
    ],
    tips: <String>[
      'Yumurta ve şekeri ne kadar iyi çırparsanız, sufleniz fırında o kadar güzel kabaracaktır.',
      'Suflenin içinin akışkan kalmasını istiyorsanız fırın süresini kesinlikle geçirmeyin. Fırından çıktığında ortası hafif sallanıyor olmalıdır.',
      'Sufle kaplarını yağladıktan sonra içlerine kakao serpmek, pişerken kenarlara tutunup daha eşit kabarmasını sağlar.',
    ],
  ),
  Recipe(
    name: 'Fırında Sarımsaklı Somon',
    baseServings: 2,
    rating: 4.6,
    type: 'Ana Yemek',
    mealType: 'Akşam Yemeği',
    prepTimeMinutes: 30,
    healthLabels: <String>['Yüksek Protein', 'Düşük Kalorili', 'Diyet'],
    imageUrl: 'https://images.unsplash.com/photo-1467003909585-2f8a72700288?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=80',
    ingredients: <String, IngredientMeasure>{
      'somon fileto': IngredientMeasure(2, 'dilim'),
      'zeytinyağı': IngredientMeasure(3, 'yemek kaşığı'),
      'taze limon suyu': IngredientMeasure(2, 'yemek kaşığı'),
      'sarımsak': IngredientMeasure(2, 'diş'),
      'tuz': IngredientMeasure(1, 'tatlı kaşığı'),
      'karabiber': IngredientMeasure(0.5, 'tatlı kaşığı'),
      'biberiye': IngredientMeasure(1, 'dal'),
    },
    steps: <RecipeStep>[
      RecipeStep(
        description: 'Fırını önceden 190 derecede ısıtmaya başlayın.',
        actionType: 'bake',
      ),
      RecipeStep(
        description: 'Küçük bir kasede zeytinyağı, limon suyu, ezilmiş sarımsaklar, tuz ve karabiberi çırparak homojen bir marinasyon sosu hazırlayın.',
        actionType: 'whisk',
      ),
      RecipeStep(
        description: 'Somon filetolarını fırın tepsisine serdiğiniz yağlı kağıdın üzerine yerleştirin. Hazırladığınız sosu fırçayla her tarafına yedirin.',
        actionType: 'arrange',
      ),
      RecipeStep(
        description: 'Taze biberiye yapraklarını filetoların üzerine serpiştirin.',
        actionType: 'sprinkle',
      ),
      RecipeStep(
        description: 'Fırında balığın kalınlığına göre yaklaşık 15 dakika pişirin.',
        actionType: 'bake',
        durationInSeconds: 900, // 15 mins
      ),
    ],
    tips: <String>[
      'Somon çabuk kuruyan bir balıktır, fırında 20 dakikadan fazla tutmamaya özen gösterin.',
      'Limon asidiktir, balığı sosta 15 dakikadan fazla bekletirseniz asit balığın dokusunu bozar, sosu sürüp hemen pişirmek en iyisidir.',
      'Servis yaparken yanına ekstra limon dilimleri ekleyerek sunumu zenginleştirebilirsiniz.',
    ],
  ),
  Recipe(
    name: 'Mercimek Çorbası',
    baseServings: 4,
    rating: 4.8,
    type: 'Ana Yemek',
    mealType: 'Akşam Yemeği',
    prepTimeMinutes: 40,
    healthLabels: <String>['Düşük Kalorili'],
    imageUrl: 'https://images.unsplash.com/photo-1547592180-85f173990554?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=80',
    ingredients: <String, IngredientMeasure>{
      'kırmızı mercimek': IngredientMeasure(1.5, 'su bardağı'),
      'kuru soğan': IngredientMeasure(1, 'adet'),
      'havuç': IngredientMeasure(1, 'adet'),
      'patates': IngredientMeasure(1, 'adet'),
      'tereyağı': IngredientMeasure(2, 'yemek kaşığı'),
      'sıvı yağ': IngredientMeasure(2, 'yemek kaşığı'),
      'un': IngredientMeasure(1, 'yemek kaşığı'),
      'et veya tavuk suyu': IngredientMeasure(2, 'su bardağı'),
      'sıcak su': IngredientMeasure(4, 'su bardağı'),
      'tuz': IngredientMeasure(1.5, 'tatlı kaşığı'),
      'kimyon': IngredientMeasure(0.5, 'tatlı kaşığı'),
    },
    steps: <RecipeStep>[
      RecipeStep(
        description: 'Geniş bir tencerede sıvı yağı ve 1 yemek kaşığı tereyağını eritin. İri iri doğradığınız kuru soğanı hafif pembeleşene kadar kavurun.',
        actionType: 'fry',
        durationInSeconds: 180,
      ),
      RecipeStep(
        description: 'Unu ekleyip kokusu çıkana kadar yaklaşık 2 dakika kavurmaya devam edin.',
        actionType: 'fry',
        durationInSeconds: 120, // 2 mins
      ),
      RecipeStep(
        description: 'İri doğranmış havuç ve patatesi ilave edip 3 dakika daha soteleyin.',
        actionType: 'fry',
        durationInSeconds: 180, // 3 mins
      ),
      RecipeStep(
        description: 'Bol suda yıkayıp süzdüğünüz kırmızı mercimekleri tencereye alın. Et suyunu ve sıcak suyu ekleyin.',
        actionType: 'boil',
      ),
      RecipeStep(
        description: 'Tuz ve kimyonu ilave ettikten sonra kapağını kapatıp, sebzeler ve mercimekler tamamen yumuşayana kadar kısık ateşte pişirin.',
        actionType: 'boil',
        durationInSeconds: 1200, // 20 mins
      ),
      RecipeStep(
        description: 'Pürüzsüz bir kıvam alana kadar blenderdan geçirin. İsteğe göre üzerine kalan tereyağında kızdırılmış toz biber gezdirin.',
        actionType: 'mix',
      ),
    ],
    tips: <String>[
      'Lokanta usulü kıvamın sırrı un kavurmaktır. Unu kavururken yakmamaya özen gösterin.',
      'Tavuk suyu veya et suyu kullanmak çorbanın lezzetini tamamen değiştirir.',
      'Kimyon mercimeğin gazını alır ve çorbaya çok yakışır, ancak fazla koyarsanız tadı acılaşabilir.',
    ],
  ),
  Recipe(
    name: 'Tuzlu Pankek',
    baseServings: 3,
    rating: 4.4,
    type: 'Tuzlu',
    mealType: 'Kahvaltılık',
    prepTimeMinutes: 20,
    healthLabels: <String>[],
    imageUrl: 'https://images.unsplash.com/photo-1504113886839-0c29e1a49ec3?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=80',
    ingredients: <String, IngredientMeasure>{
      'un': IngredientMeasure(1.5, 'su bardağı'),
      'süt': IngredientMeasure(1, 'su bardağı'),
      'yumurta': IngredientMeasure(2, 'adet'),
      'beyaz peynir': IngredientMeasure(80, 'gram'),
      'taze kaşar peyniri': IngredientMeasure(40, 'gram'),
      'taze soğan': IngredientMeasure(2, 'dal'),
      'maydanoz': IngredientMeasure(0.25, 'demet'),
      'kabartma tozu': IngredientMeasure(1, 'paket'),
      'sıvı yağ': IngredientMeasure(2, 'yemek kaşığı'),
      'tuz': IngredientMeasure(0.5, 'tatlı kaşığı'),
    },
    steps: <RecipeStep>[
      RecipeStep(
        description: 'Yumurtaları geniş bir çırpma kabına kırın.',
        actionType: 'crack_egg',
      ),
      RecipeStep(
        description: 'Üzerine sütü ilave edip pürüzsüz olana kadar tel çırpıcı ile çırpın.',
        actionType: 'whisk',
      ),
      RecipeStep(
        description: 'Un, kabartma tozu ve tuzu ekleyerek topak kalmayacak şekilde karıştırın. Hamur, kek hamurundan biraz daha akışkan olmalıdır.',
        actionType: 'mix',
      ),
      RecipeStep(
        description: 'İçerisine çatalla ezilmiş beyaz peynir, rendelenmiş kaşar peyniri, ince doğranmış maydanoz ve taze soğanı ilave edin.',
        actionType: 'add',
      ),
      RecipeStep(
        description: 'Yapışmaz yüzeyli bir tavayı ocağa alın ve peçete yardımıyla çok hafif yağlayın.',
        actionType: 'oil',
      ),
      RecipeStep(
        description: 'Hamurdan bir kepçe alarak tavaya dökün. Üzeri göz göz olunca spatulayla ters çevirip diğer yüzünü de kızartın.',
        actionType: 'fry',
        durationInSeconds: 180, // roughly 3 mins per batch
      ),
    ],
    tips: <String>[
      'Hamuru çırparken çok fazla çırpmamaya özen gösterin, un eklendikten sonra sadece malzemeler karışana kadar çırpmak pankeklerin yumuşak kalmasını sağlar.',
      'Tavayı her seferinde bolca yağlarsanız pankek değil krep veya mücver gibi kızarır. Yağı sadece tavayı nemlendirmek için kullanın.',
      'Peynirlerin tuzu yüksekse, ekstra tuz eklerken dikkatli olun.',
    ],
  ),
  Recipe(
    name: 'Meyveli Yulaf Kasesi',
    baseServings: 1,
    rating: 4.7,
    type: 'Tatlı',
    mealType: 'Kahvaltılık',
    prepTimeMinutes: 5,
    healthLabels: <String>['Diyet', 'Düşük Kalorili'],
    imageUrl: 'https://images.unsplash.com/photo-1517673132405-a56a62b18caf?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=80',
    ingredients: <String, IngredientMeasure>{
      'yulaf ezmesi': IngredientMeasure(4, 'yemek kaşığı'),
      'süt veya badem sütü': IngredientMeasure(1, 'su bardağı'),
      'muz': IngredientMeasure(1, 'adet'),
      'taze çilek': IngredientMeasure(4, 'adet'),
      'bal veya akçaağaç şurubu': IngredientMeasure(1, 'tatlı kaşığı'),
      'chia tohumu': IngredientMeasure(1, 'tatlı kaşığı'),
      'tarçın': IngredientMeasure(0.5, 'tatlı kaşığı'),
    },
    steps: <RecipeStep>[
      RecipeStep(
        description: 'Küçük bir sos tenceresine yulaf ezmesi ve sütü alın. Orta ateşte sürekli karıştırarak yulaflar sütü çekene kadar pişirin.',
        actionType: 'boil',
        durationInSeconds: 180,
      ),
      RecipeStep(
        description: 'Pişerken içine tarçını ve ezilmiş yarım muzu ilave edin.',
        actionType: 'mix',
      ),
      RecipeStep(
        description: 'Kıvam alan yulaf lamasını servis kasesine aktarın.',
        actionType: 'pour',
      ),
      RecipeStep(
        description: 'Üzerini dilimlenmiş kalan yarım muz, doğranmış çilekler ve chia tohumu ile süsleyin.',
        actionType: 'arrange',
      ),
      RecipeStep(
        description: 'Son dokunuş olarak balı gezdirip sıcak veya ılık servis yapın.',
        actionType: 'pour',
      ),
    ],
    tips: <String>[
      'Eğer vaktiniz yoksa yulafı pişirmek yerine geceden sütün içine koyup dolapta bekleterek de hazırlayabilirsiniz (Overnight oats).',
      'Yulafı pişirirken bir çimdik tuz atmak yulafın ve meyvelerin doğal şeker tadını ortaya çıkarır.',
      'İsteğe göre üzerini fıstık ezmesi veya kırılmış cevizle zenginleştirebilirsiniz.',
    ],
  ),
  Recipe(
    name: 'Taze Akdeniz Salatası',
    baseServings: 2,
    rating: 4.5,
    type: 'Tuzlu',
    mealType: 'Ara Öğün',
    prepTimeMinutes: 10,
    healthLabels: <String>['Düşük Kalorili', 'Diyet'],
    imageUrl: 'https://images.unsplash.com/photo-1512621776951-a57141f2eefd?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=80',
    ingredients: <String, IngredientMeasure>{
      'kıvırcık marul veya akdeniz yeşilliği': IngredientMeasure(0.5, 'demet'),
      'cherry domates': IngredientMeasure(10, 'adet'),
      'çengelköy salatalık': IngredientMeasure(2, 'adet'),
      'kırmızı soğan': IngredientMeasure(0.5, 'adet'),
      'siyah zeytin': IngredientMeasure(10, 'adet'),
      'beyaz peynir': IngredientMeasure(100, 'gram'),
      'sızma zeytinyağı': IngredientMeasure(3, 'yemek kaşığı'),
      'taze sıkılmış limon suyu': IngredientMeasure(2, 'yemek kaşığı'),
      'tuz': IngredientMeasure(1, 'tatlı kaşığı'),
      'kuru kekik': IngredientMeasure(1, 'tatlı kaşığı'),
    },
    steps: <RecipeStep>[
      RecipeStep(
        description: 'Yeşillikleri bol suyla yıkayıp kurutucudan geçirin ve iri parçalar halinde elinizle kopararak salata kasesine alın.',
        actionType: 'chop',
      ),
      RecipeStep(
        description: 'Cherry domatesleri ortadan ikiye, salatalıkları halka şeklinde doğrayın.',
        actionType: 'chop',
      ),
      RecipeStep(
        description: 'Kırmızı soğanı piyazlık ince ince doğrayıp yeşilliklerin üzerine serpiştirin.',
        actionType: 'chop',
      ),
      RecipeStep(
        description: 'Zeytinleri ve küp küp doğranmış beyaz peyniri ekleyin.',
        actionType: 'add',
      ),
      RecipeStep(
        description: 'Küçük bir kavanozda zeytinyağı, limon suyu, tuz ve kekiği iyice çalkalayarak sos hazırlayın.',
        actionType: 'mix',
      ),
      RecipeStep(
        description: 'Servis yapmadan hemen önce sosu salatanın üzerinde gezdirip narince harmanlayın.',
        actionType: 'mix',
      ),
    ],
    tips: <String>[
      'Salata yeşilliklerini bıçakla kesmek yerine elinizle koparmak, yeşilliklerin vitaminlerini korumasını ve daha geç kararmasını sağlar.',
      'Salata sosunu her zaman en son, servise çıkmadan hemen önce dökün, böylece yeşillikler sönüp pörsümez.',
      'Kırmızı soğanın acısını almak için doğradıktan sonra 5 dakika tuzlu soğuk suda bekletebilirsiniz.',
    ],
  ),
  Recipe(
    name: 'Fırında Baharatlı Patates',
    baseServings: 3,
    rating: 4.8,
    type: 'Ana Yemek',
    mealType: 'Öğle Yemeği',
    prepTimeMinutes: 45,
    healthLabels: <String>[],
    imageUrl: 'https://images.unsplash.com/photo-1573080496219-bb080dd4f877?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=80',
    ingredients: <String, IngredientMeasure>{
      'orta boy patates': IngredientMeasure(4, 'adet'),
      'zeytinyağı': IngredientMeasure(4, 'yemek kaşığı'),
      'kırmızı toz biber': IngredientMeasure(1.5, 'tatlı kaşığı'),
      'acı pul biber': IngredientMeasure(1, 'tatlı kaşığı'),
      'kuru kekik': IngredientMeasure(1.5, 'tatlı kaşığı'),
      'tuz': IngredientMeasure(1.5, 'tatlı kaşığı'),
      'sarımsak tozu': IngredientMeasure(1, 'tatlı kaşığı'),
    },
    steps: <RecipeStep>[
      RecipeStep(
        description: 'Patateslerin kabuklarını iyice fırçalayarak yıkayın ve soymadan iri elma dilimleri şeklinde kesin.',
        actionType: 'chop',
      ),
      RecipeStep(
        description: 'Kestiğiniz patatesleri soğuk suda 15 dakika bekletip fazla nişastasını salmasını sağlayın ve ardından kağıt havluyla iyice kurulayın.',
        actionType: 'rest',
        durationInSeconds: 900, // 15 mins
      ),
      RecipeStep(
        description: 'Geniş bir kasede zeytinyağı, toz biber, pul biber, kekik, tuz ve sarımsak tozunu karıştırın.',
        actionType: 'mix',
      ),
      RecipeStep(
        description: 'Kuruladığınız patatesleri bu baharatlı sosa ilave edip, her tarafına eşit şekilde bulanmasını sağlayın.',
        actionType: 'mix',
      ),
      RecipeStep(
        description: 'Patatesleri yağlı kağıt serilmiş fırın tepsisine üst üste gelmeyecek şekilde dizin.',
        actionType: 'arrange',
      ),
      RecipeStep(
        description: 'Önceden ısıtılmış 210 derece fırında yaklaşık 35 dakika, dışı çıtır içi yumuşak olana kadar pişirin.',
        actionType: 'bake',
        durationInSeconds: 2100, // 35 mins
      ),
    ],
    tips: <String>[
      'Patatesleri soğuk suda bekletmek ve kurulamak, dışlarının çok daha çıtır olmasının en önemli sırrıdır.',
      'Fırın tepsisine dizerken patateslerin birbirine değmemesine özen gösterin, yoksa çıtırlaşmak yerine buharda haşlanırlar.',
      'Taze ezilmiş sarımsak fırında çabuk yanıp acılaşacağı için, fırın patateslerde her zaman sarımsak tozu kullanmak daha iyi sonuç verir.',
    ],
  ),
  Recipe(
    name: 'Limonata',
    baseServings: 4,
    rating: 4.9,
    type: 'İçecek',
    mealType: 'Ara Öğün',
    prepTimeMinutes: 10,
    healthLabels: <String>['Düşük Kalorili'],
    imageUrl: 'https://images.unsplash.com/photo-1513558161293-cdaf765ed2fd?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=80',
    ingredients: <String, IngredientMeasure>{
      'limon': IngredientMeasure(4, 'adet'),
      'toz şeker': IngredientMeasure(4, 'yemek kaşığı'),
      'su': IngredientMeasure(1, 'litre'),
      'taze nane': IngredientMeasure(5, 'yaprak'),
    },
    steps: <RecipeStep>[
      RecipeStep(
        description: 'Limonların kabuklarını beyaz kısımlarına girmeden rendeleyin.',
        actionType: 'grate',
      ),
      RecipeStep(
        description: 'Rendelenmiş limon kabuklarını ve şekeri bir kasede elinizle iyice ovarak aromanın çıkmasını sağlayın.',
        actionType: 'mix',
        durationInSeconds: 120,
      ),
      RecipeStep(
        description: 'Limonların suyunu sıkın ve şekerli kabuk karışımına ekleyin.',
        actionType: 'squeeze',
      ),
      RecipeStep(
        description: 'Üzerine soğuk suyu ilave edip şeker tamamen eriyene kadar karıştırın.',
        actionType: 'pour',
      ),
      RecipeStep(
        description: 'Karışımı ince bir süzgeçten geçirerek sürahiye alın ve taze nane yapraklarıyla servis yapın.',
        actionType: 'strain',
      ),
    ],
    tips: <String>[
      'Limon kabuklarını şekerle ovalamak, limonatanın aromasını iki katına çıkarır.',
      'Beyaz kısımları rendelerseniz limonatanız acı olur.',
      'Şeker miktarını damak zevkinize veya limonların ekşiliğine göre ayarlayabilirsiniz.',
    ],
  ),
];
