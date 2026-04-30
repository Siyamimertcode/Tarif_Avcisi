# Tarif Avcısı

Tarif Avcısı, tarif keşfi ve mutfak akışını destekleyen Flutter tabanlı bir mobil uygulamadır. Proje; Supabase destekli kimlik doğrulama, tarif içerikleri, yerel tercih yönetimi ve platformlar arası çalışma hedefiyle hazırlanmıştır.

## Özellikler

- E-posta/şifre ile giriş
- Google ile giriş
- Apple ile giriş
- Yerel kullanıcı tercihleri
- Tarif ve mutfak akışları için yeniden kullanılabilir servis katmanı
- Android, iOS, macOS, Linux, Windows ve web desteği

## Gereksinimler

- Flutter SDK
- Dart 3.11 veya uyumlu bir Flutter sürümü
- Supabase projesi
- Apple ve Google oturum açma sağlayıcıları için ilgili platform ayarları

## Kurulum

1. `config/supabase.example.json` dosyasını referans alarak `config/supabase.local.json` oluştur.
2. Dosyanın içine kendi `SUPABASE_URL` ve `SUPABASE_ANON_KEY` değerlerini yaz.
3. Bağımlılıkları yükle:

```bash
flutter pub get
```

4. Uygulamayı çalıştır:

```bash
flutter run --dart-define-from-file=config/supabase.local.json
```

## Supabase Ayarları

- `Authentication -> URL Configuration` altında redirect URL olarak `tarifavcisi://auth-callback/` ekli olmalı.
- `Authentication -> Providers -> Google` etkin olmalı.
- `Authentication -> Providers -> Apple` etkin olmalı.
- iOS ve macOS bundle ID değerlerini kendi üretim kimliğinle güncellemen önerilir.

## Apple Sign In Notları

- iOS için `Runner.entitlements` içinde Sign in with Apple capability tanımlıdır.
- iOS tarafı native Apple Sign In kullanır.
- macOS, Android ve web tarafında Apple girişi Supabase OAuth akışıyla çalışır.
- Supabase tarafında Apple provider kurulumunun tamamlanması gerekir.

## Geliştirme

Temel kontroller:

```bash
flutter analyze
flutter test
```

## Proje Yapısı

- `lib/`: Uygulama kodu
- `assets/`: Görseller ve tarif verileri
- `config/`: Yerel Supabase yapılandırması
- `test/`: Widget testleri
- `scripts/`: Yardımcı otomasyon betikleri

## Lisans

Bu proje MIT lisansı ile dağıtılmaktadır. Ayrıntılar için [LICENSE](LICENSE) dosyasına bakın.
