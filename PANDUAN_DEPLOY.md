# 🚀 Panduan Deploy Pinjem Apa ke Google Play Store

## Prasyarat
- Flutter SDK 3.x terinstall
- Android Studio terinstall
- Akun Google Play Console (biaya pendaftaran $25 sekali)

---

## Langkah 1: Buka Proyek di Android Studio

1. Buka Android Studio
2. Klik **"Open"** → pilih folder `BalikinId_Deploy`
3. Tunggu Gradle sync selesai

---

## Langkah 2: Install Dependencies

Buka Terminal di Android Studio, jalankan:
```bash
flutter pub get
```

---

## Langkah 3: Buat Keystore (WAJIB untuk Play Store)

Jalankan perintah ini di terminal (simpan password-nya!):
```bash
keytool -genkey -v -keystore ~/upload-keystore.jks \
  -keyalg RSA -keysize 2048 -validity 10000 \
  -alias upload
```

Isi informasi yang diminta (nama, kota, negara, dll).

---

## Langkah 4: Konfigurasi Signing di Android Studio

### 4a. Buat file `android/key.properties`:
```
storePassword=PASSWORD_ANDA
keyPassword=PASSWORD_ANDA
keyAlias=upload
storeFile=/Users/NAMA_USER/upload-keystore.jks
```
⚠️ Jangan commit file ini ke Git!

### 4b. Update `android/app/build.gradle.kts`:
Tambahkan di bagian atas setelah `plugins { ... }`:
```kotlin
val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
}
```

Di dalam blok `android { ... }`, tambahkan sebelum `defaultConfig`:
```kotlin
signingConfigs {
    create("release") {
        keyAlias = keystoreProperties["keyAlias"] as String
        keyPassword = keystoreProperties["keyPassword"] as String
        storeFile = keystoreProperties["storeFile"]?.let { file(it) }
        storePassword = keystoreProperties["storePassword"] as String
    }
}
```

Ubah bagian `buildTypes.release`:
```kotlin
release {
    signingConfig = signingConfigs.getByName("release")
    isMinifyEnabled = false
}
```

---

## Langkah 5: Build App Bundle (AAB)

```bash
flutter build appbundle --release
```

File output: `build/app/outputs/bundle/release/app-release.aab`

---

## Langkah 6: Upload ke Google Play Console

1. Buka https://play.google.com/console
2. Klik **"Create app"**
3. Isi nama aplikasi: **"Pinjem Apa"**
4. Pilih **"App"** dan bahasa **Bahasa Indonesia**
5. Setujui kebijakan
6. Di bagian **"Release"** → **"Production"** → **"Create new release"**
7. Upload file `.aab` dari Langkah 5
8. Isi release notes
9. Lengkapi semua informasi di **"Store presence"**:
   - Ikon app (512x512 px)
   - Screenshot (min. 2 screenshot)
   - Deskripsi singkat & panjang
10. Submit untuk review

---

## Test Sebelum Upload

```bash
# Test di emulator/device
flutter run --release

# Atau build APK untuk test
flutter build apk --release
# File: build/app/outputs/flutter-apk/app-release.apk
```

---

## Checklist Sebelum Publish

- [ ] Ganti applicationId di `build.gradle.kts` (sudah: `id.balikin.pinjemin_apa`)
- [ ] Keystore sudah dibuat dan dikonfigurasi
- [ ] Sudah test di device fisik
- [ ] Ikon app sudah disiapkan (512x512 PNG)
- [ ] Screenshot sudah disiapkan
- [ ] Deskripsi app sudah dibuat
- [ ] Privacy Policy URL sudah disiapkan (wajib untuk Play Store)

---

## Troubleshooting

**Error: "Gradle build failed"**
→ Jalankan `flutter clean` lalu `flutter pub get` lagi

**Error: "minSdk version"**
→ Sudah diset ke 21 (Android 5.0+) di `build.gradle.kts`

**Error: "Missing provider"**
→ Pastikan sudah `flutter pub get`
