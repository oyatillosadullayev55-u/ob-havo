# Ob-havo

[![GitHub Actions](https://github.com/oyatillosadullayev55-u/ob-havo/actions/workflows/weather-checks.yml/badge.svg)](https://github.com/oyatillosadullayev55-u/ob-havo/actions/workflows/weather-checks.yml)

Shaharni qidirib yoki GPS orqali tanlang. Ilova joriy ob-havo, keyingi 24 soatgacha bo‘lgan prognoz va 14 kunlik ob-havoni ko‘rsatadi. Interfeys o‘zbek, rus va ingliz tillarida ishlaydi.

## Foydalanish

- **Soatlik tafsilotlar.** Biror soatni bosing. Ochilgan oynada sana, harorat, ob-havo holati, shamol va yog‘in ehtimolini ko‘rasiz.
- **Shaharlar.** Tez-tez tekshiradigan shaharlarni sevimlilarga qo‘shing. GPS ruxsatisiz ham shaharni qo‘lda tanlash mumkin.
- **Vaqt.** Prognoz tanlangan shahar vaqtida ko‘rsatiladi. Yangilash muvaffaqiyatsiz tugasa, xabardagi oxirgi yangilanish vaqti qurilma vaqtiga mos keladi.

## Mahalliy ishga tushirish

Dart `^3.13.4` bilan mos Flutter SDK kerak. Versiya talablari [pubspec.yaml](pubspec.yaml) faylida. Android uchun SDK va emulyator yoki USB orqali ulangan telefon tayyorlang.

```bash
git clone https://github.com/oyatillosadullayev55-u/ob-havo.git
cd ob-havo
flutter doctor
flutter pub get
flutter run
```

## Ma’lumotlar qanday yangilanadi?

| Bosqich | Kod va vazifa |
| --- | --- |
| Ochilish | [StorageService](lib/services/storage_service.dart) sozlamalar, shaharlar va oxirgi prognozni qurilmadan o‘qiydi. |
| Joylashuv | [WeatherService](lib/services/weather_service.dart) GPS koordinatalaridan shahar nomini olish uchun BigDataCloud’ga murojaat qiladi. Shahar qidiruvi va prognoz uchun Open-Meteo ishlatiladi. API kaliti kerak emas. |
| Tekshiruv | [Forecast](lib/models/weather_models.dart) joriy harorat yoki ob-havo kodi yetishmagan va soatlari eskirgan javoblarni rad etadi. |
| Ekran | [WeatherController](lib/controllers/weather_controller.dart) so‘nggi tanlovdan oldin boshlangan so‘rovlarning kechikkan javoblarini e’tiborsiz qoldiradi. |

**Oflayn rejimda faqat bitta prognoz saqlanadi.** Sevimli shaharlar ro‘yxati har bir shahar uchun alohida prognoz saqlamaydi.

## Internet uzilishini tekshirish

1. Farg‘onani sevimlilarga qo‘shing, keyin Toshkent prognozini yuklang.
2. Internetni o‘chiring va Farg‘onani tanlang. Toshkent ma’lumotlari o‘z nomi bilan qolishi, xabarda Farg‘ona uchun prognoz yuklanmagani ko‘rsatilishi kerak.
3. Internetni yoqing va **Qayta urinish** tugmasini bosing. Farg‘ona prognozi kelgach, shahar nomi va ko‘rsatkichlar birga yangilanadi.

## Test va Android APK

Loyiha papkasida quyidagi buyruqlarni bajaring.

```bash
flutter test
flutter analyze --no-fatal-infos
flutter build apk --debug
```

Lokal APK `build/app/outputs/flutter-apk/app-debug.apk` manziliga yoziladi. [GitHub Actions](https://github.com/oyatillosadullayev55-u/ob-havo/actions/workflows/weather-checks.yml) sahifasida muvaffaqiyatli yakunlangan ishni oching. **Artifacts** bo‘limidagi `ob-havo-debug` arxivini yuklab, ichidagi APK’ni ajrating. GitHub sinov arxivini 14 kun saqlaydi.

Avtomatik sinovlar [shahar almashtirish va qayta urinish](test/city_refresh_test.dart) hamda [prognoz ma’lumotlarini tekshirish](test/forecast_validation_test.dart) holatlarini qamrab oladi.
