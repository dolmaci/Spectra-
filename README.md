# SPECTRA

Java AR Analiz ve Duzenleme Platformu

> **Gelistirici: dolmaci**

---

## Ozellikler

### Analiz
- **Statik Analiz**: Bytecode, string, import, kaynak, manifest analizi
- **Dinamik Analiz**: Cagri grafigi, kontrol akisi, davranis kombinasyonlari
- **Tehdit Tespiti**: 40+ tehdit turu, imza tabanli + heuristic + davranissal
- **False Positive Onleme**: Whitelist sistemi, baglamsal analiz, guven skoru
- **Raporlama**: HTML, JSON, Markdown, PDF formatlarinda detayli rapor

### Duzenleme
- **JAR Gezgini**: IDE benzeri dosya agaci ile JAR icerigi goruntuleme
- **Kod Duzenleyici**: CFR ile decompile edilmis Java kodu duzenleme ve yeniden derleme
- **Bayt Kodu Goruntuleyici**: ASM tabanli opcode goruntuleme
- **Kaynak Duzenleyici**: plugin.yml, JSON, XML, Properties dogrudan duzenleme
- **JAR Disa Aktar**: Degisikliklerle yeni JAR olusturma, otomatik derleme dogrulama
- **Yedekleme**: Snapshot sistemi, geri alma, otomatik yedek

### Guvenlik
- **Baglamsal Analiz**: Tek basina supheli API kullanimi degil, davranis kombinasyonlari
- **Whitelist**: 200+ normal yazilim terimi, Minecraft API'leri, acik kaynak projeler
- **Guven Skoru**: Her bulguda confidence%, false positive probability%
- **Derleme Dogrulama**: Export oncesi tum degisiklikler derlenir, hatalar gosterilir

---

## Kullanim

### Portable JAR
```bash
java --module-path <javafx-libs> --add-modules javafx.controls,javafx.fxml,javafx.web,javafx.graphics,javafx.media -jar dist/spectra-fat.jar
```

### EXE (JRE Dahil)
```
dist/Spectra/Spectra.exe
```

---

## Proje Yapisi

```
spectraopencode/
├── build.ps1                    # Build script
├── dist/                        # Ciktilari (gitignore)
│   ├── spectra-fat.jar
│   └── Spectra/                 # EXE + JRE
├── spectra/
│   ├── build/classes/           # Derlenmis classlar
│   └── src/main/
│       ├── java/com/spectra/    # Kaynak kod
│       │   ├── config/          # Yapilandirma
│       │   ├── db/              # SQLite veritabani
│       │   ├── editor/          # JAR Editor modulu
│       │   │   ├── model/       # JarEntry, EditorSnapshot
│       │   │   ├── controller/  # JarFileSystem, Compilation, Decompilation, Bytecode, Backup, Export
│       │   │   └── view/        # EditorTabView
│       │   ├── engine/          # Analiz motoru
│       │   ├── model/           # ThreatFinding, ThreatType vb.
│       │   ├── report/          # HTML/JSON/MD/PDF rapor
│       │   ├── service/         # Servis katmani
│       │   ├── ui/              # JavaFX arayuz
│       │   └── util/            # Whitelist, yardimcilar
│       └── resources/
│           ├── logback.xml
│           └── css/spectra.css
```

---

## Build

Gereksinimler: JDK 21+, bagimli kutuphaneler `%TEMP%\spectra-deps\` altinda

```powershell
# Sadece JAR
.\build.ps1

# JAR + EXE
.\build.ps1 -exe
```

---

## Tehdit Tespit Yaklasimi

| Seviye | Aciklama | Ornek |
|--------|----------|-------|
| Bilgi | Tek basina normal API kullanimi | Reflection, Unsafe, Netty |
| Dusuk | Supheli desen, dusuk guven | Base64 string, kisa sinif adi |
| Orta | Davranis kombinasyonu | Komut + HTTP, dosya + ag |
| Yuksek | Kotu amacli desen | Webhook + token, pano okuma |
| Kritik | Kesin zararli | RCE backdoor, dropper, C2 |

---

## Lisans

Bu proje egitim ve guvenlik arastirmalari icin gelistirilmistir.
