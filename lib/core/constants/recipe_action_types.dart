class RecipeActionTypes {
  static const String general = 'general';
  static const String chop = 'chop';
  static const String mix = 'mix';
  static const String add = 'add';
  static const String pour = 'pour';
  static const String cook = 'cook';
  static const String boil = 'boil';
  static const String fry = 'fry';
  static const String bake = 'bake';
  static const String rest = 'rest';
  static const String serve = 'serve';
  static const String oil = 'oil';
  static const String sprinkle = 'sprinkle';
  static const String melt = 'melt';
  static const String squeeze = 'squeeze';
  static const String strain = 'strain';
  static const String arrange = 'arrange';
  static const String whisk = 'whisk';
  static const String grate = 'grate';
  static const String crackEgg = 'crack_egg';

  static final Map<String, String> allActions = {
    general: '1. Genel İşlemler (Kitap)',
    chop: '2. Doğrama İşlemi (Bıçak ve Kesme Tahtası)',
    mix: '3. Karıştırma İşlemi (Kase ve Kaşık)',
    whisk: '4. Çırpma İşlemi (Kase ve Çırpıcı)',
    add: '5. İlave Etme / Dökme (Kase ve Sürahi)',
    pour: '6. Sıvı Dökme (Kase ve Sürahi)',
    cook: '7. Tencerede Pişirme / Kaynatma (Ateş ve Tencere)',
    boil: '8. Haşlama / Kaynatma (Ateş ve Tencere)',
    fry: '9. Tavada Kızartma / Soteleme (Ateş ve Tava)',
    bake: '10. Fırınlama (Fırın)',
    rest: '11. Dinlendirme / Bekletme (Kum Saati)',
    serve: '12. Servis Etme (Tabak, Çatal ve Bıçak)',
    oil: '13. Yağlama (Tava ve Yağ Fırçası)',
    sprinkle: '14. Serpiştirme (Tuzluk/Baharatlık)',
    melt: '15. Eritme / Benmari (Ateş, Tencere ve Kase İçinde Çikolata)',
    squeeze: '16. Sıkma İşlemi (Sıkılan Limon)',
    strain: '17. Süzme İşlemi (Delikli Süzgeç)',
    arrange: '18. Tepsiye Dizme (Fırın Tepsisi)',
    grate: '19. Rendeleme (Rende ve Havuç/Peynir)',
    crackEgg: '20. Yumurta Kırma (Kırılan Yumurta Kabuğu ve Kase)',
  };
}
