# Audit Jalur Bukti APK — Journey of Light

Penulis: Agen 5 (QA Tester, Audio & Integrator), 2026-12-19 WITA, sejajar
pekerjaan gait v5. Pemilik bertanya kapan game bisa jadi APK; dokumen ini
menyiapkan jalurnya sekarang tanpa mengklaim APK sebelum run hijau dan
file terverifikasi. Rancangan siap salin ada di `docs/qa/rancangan-apk/`.
Tangga bukti dan klaim yang diizinkan: `godot-android-build-route.md` §9.

**Jawaban jujur soal kapan:** APK pertama bisa dicoba build segera setelah
file proyek + preset + workflow masuk repo (langkah §5). Berapa lama run
pertama sampai hijau tidak dijanjikan: kegagalan pertama pada jalur ekspor
baru itu lazim, dan setiap kegagalan dibaca dari log lalu diperbaiki.
APK hanya disebut jadi setelah tangga bukti tingkat 3 (run hijau +
artifact + SHA-256 + tanda tangan valid), dan disebut dapat dimainkan
setelah pemilik memasang dan memainkannya di HP.

## 1. Hasil audit proyek Godot 4.3 (baca-saja, 2026-12-19 WITA)

| Hal | Keadaan | Arti untuk APK |
|---|---|---|
| Versi proyek | Godot 4.3, GL Compatibility, viewport 640×360 landscape, main scene `scenes/gameplay/main.tscn` | Workflow dan template dikunci 4.3-stable |
| Preset ekspor | Belum ada; `.gitignore` mengabaikan `export_presets.cfg` | Rancangan preset siap di `rancangan-apk/`; koordinator menghapus baris itu dari `.gitignore` agar preset ikut repo |
| Workflow | Belum ada `.github/workflows/` | Rancangan workflow siap; mungkin harus ditempel pemilik (§5) |
| ETC2/ASTC | `textures/vram_compression/import_etc2_astc` belum ada di `project.godot` | **Penghalang nyata:** ekspor Android Godot 4 dapat gagal tanpa ini. Agen 3/koordinator menambahkan `import_etc2_astc=true` di bagian `[rendering]` sebelum run pertama |
| Ikon launcher | Belum ada `config/icon` dan ikon preset kosong | APK bukti tetap bisa dibuat dengan ikon bawaan Godot, tetapi belum maksimal; ikon Journey of Light pekerjaan Agen 4/koordinator sebelum dinyatakan lulus |
| Aset v5 | Script sudah menunjuk `assets/sprites_v5/*` dan `assets/parallax_v4/`, tetapi folder itu belum ada di `game/`; kode memakai `ResourceLoader.exists` dan jatuh ke v4/v3 | APK yang dibuild hari ini memakai visual fallback, bukan gait v5. Tunggu integrasi v5 selesai atau terima fallback untuk bukti jalur saja |
| Nama sheet v4 | Script menunjuk `sprites_v4/*_v4_sheet.png`, file di disk bernama `*_v4.png` dan frame terpisah | Fallback yang sama; koordinator/Agen 3 menyelaraskan nama agar v4 benar-benar terpakai |
| Ukuran aset | `game/` ±39 MB termasuk cache `.godot/` 11 MB; di luar cache 384 file ±27 MB, termasuk generasi lama parallax_v2/sprites_v2 dan preview soundscape | Preset rancangan mengecualikan generasi lama + preview dari APK; cache `.godot/` tidak boleh masuk repo |
| Rahasia | Tidak ditemukan kata sandi/token/keystore pada script, JSON, scene, atau `project.godot` | Aman untuk repo publik sejauh audit ini; tetap periksa ulang sebelum push |
| Izin Android | Game tidak butuh internet/lokasi/kamera | Preset rancangan mematikan semua izin, termasuk internet |

## 2. File nyata yang sudah disiapkan

Keputusan pemilik 2026-12-19 WITA: jadikan APK dulu, lihat di HP, lalu
koreksi. File nyata sekarang ada di lokasi yang koordinator bisa push
(belum di-push Agen 5), dengan salinan sama di `docs/qa/rancangan-apk/`:

- `game/export_presets.cfg`
- `.github/workflows/godot-android.yml`

Isinya:

- `export_presets.cfg` — preset Android non-Gradle untuk bukti slice:
  nama preset `Android`, paket `com.mrunited.journeyoflight`, versi
  `0.1.0-slice` (code 1), arsitektur armeabi-v7a + arm64-v8a (HP lemah
  32-bit dan 64-bit), layar immersive, semua izin mati, kolom keystore
  kosong, pengecualian aset generasi lama dan preview soundscape.
  Aman di-commit: tidak ada rahasia di dalamnya.
- `godot-android.yml` — workflow GitHub Actions aman repo publik:
  hanya `workflow_dispatch` manual, decode bundle base64 bila ada,
  memastikan ETC2/ASTC aktif di checkout CI, OpenJDK 17, komponen Android
  SDK Godot 4.3 (platform-tools, build-tools 34.0.0, platform 34,
  cmdline-tools), unduh Godot 4.3-stable + export template resmi, debug
  keystore dibuat sesaat di runner, editor settings 4.3 ditulis di
  runner, impor headless, ekspor debug, verifikasi ukuran + SHA-256 +
  `apksigner verify` + `aapt2 dump badging`, upload artifact 14 hari, dan
  publish Release asset debug (input `publish_release`, bawaan menyala;
  karena itu `permissions: contents: write`, tetap hanya jalan manual).
  Tidak ada secret dan tidak ada release keystore. Release asset bersifat
  publik seperti repo-nya; isinya debug APK tanpa rahasia.

Konvensi bundle untuk koordinator:

```text
bundle/assets.tar.gz.b64.part-000
bundle/assets.tar.gz.b64.part-001
...
bundle/SHA256.txt        (opsional: sha256 tar.gz sebelum base64)
```

Tar.gz berisi path relatif akar repo, misalnya `game/assets/...`.
Workflow menggabungkan part berurutan, memverifikasi SHA-256 bila ada,
menolak path absolut/`../`, lalu mengekstrak ke akar repo. Logika decode
sudah diuji lokal dengan bundle contoh.

Catatan pilihan:

- Jalur non-Gradle dipilih untuk bukti slice: lebih sedikit komponen dan
  kegagalan. Gradle/AAB disiapkan nanti bila perlu Play Store atau plugin.
- Debug keystore dibuat ulang tiap run, jadi tanda tangan dapat berubah
  antar run dan pasang-menimpa bisa ditolak Android. Untuk bukti pertama
  itu diterima; bila mengganggu uji upgrade, koordinator memutuskan debug
  keystore tetap sebagai Actions secret — keputusan sadar, bukan sekarang.
- Dua arsitektur membuat APK lebih besar. Bila ukuran mengganggu, turunkan
  ke arm64-v8a saja dengan keputusan koordinator/pemilik, dicatat.

## 3. Daftar persis yang harus masuk repo

Struktur repo yang dibutuhkan workflow (akar repo = `repo-awal/`):

```text
.github/workflows/godot-android.yml   <- dari rancangan-apk/godot-android.yml
game/project.godot
game/export_presets.cfg               <- dari rancangan-apk/export_presets.cfg
game/scenes/gameplay/main.tscn
game/scripts/*.gd                     (20 file)
game/data/dialog/mission_1_dialog.json
game/data/levels/mission_1_layout.json
game/assets/**/*.png                  (215 file biner)
game/assets/audio/*.wav               (23 file game; preview boleh ikut repo, dikecualikan dari APK)
game/assets/**/*.json                 (data animasi/audio)
docs/  TUGAS.md  README.md            (dokumen tim, sudah sebagian di repo)
```

Angka audit saat ini di luar cache: 384 file ±27 MB, di antaranya 239 file
biner PNG/WAV ±26 MB. Angka berubah saat gait v5 dan ikon masuk; yang
penting jenisnya, bukan angka persisnya.

Yang **tidak boleh** masuk repo:

- `game/.godot/` (cache impor 11 MB; dibuat ulang di runner)
- `*.apk`, `*.aab`, `*.keystore`, `*.jks`, `.env`, token, kata sandi,
  `.godot/export_credentials.cfg`
- `art-source/` dan file bukti besar (MP4/GIF/preview) tidak dibutuhkan
  workflow; boleh tetap lokal atau masuk repo hanya bila koordinator
  memutuskan, dengan sadar ukuran repo publik membengkak.

Catatan `*.import`: `.gitignore` saat ini mengabaikannya. Godot membuat
ulang file `.import` saat impor di runner, jadi build tetap jalan, tetapi
pengaturan impor khusus (mis. loop audio) tidak ikut; kode Agen 3 sudah
mengatur loop di kode. Bila nanti ada pengaturan impor yang penting,
koordinator mempertimbangkan meng-commit `.import`.

**Penghalang biner yang nyata:** push snapshot Muse yang dipakai selama
ini hanya membawa teks; PNG/WAV tidak ikut (itu sebabnya JPG referensi
dulu tidak ter-push). Jadi memasukkan 239 file biner ke repo butuh jalur
lain: pemilik mengunggah folder lewat web GitHub, atau koordinator
menemukan jalur push biner yang terbukti. Ini hambatan terbesar menuju
run pertama, bukan workflow-nya.

## 4. Urutan menuju run pertama

1. Agen 3/koordinator: tambahkan ETC2/ASTC, selesaikan integrasi gait v5
   dan nama sheet, siapkan ikon bila ingin sekalian maksimal.
2. Koordinator: hapus `export_presets.cfg` dari `.gitignore`, salin preset
   rancangan ke `game/export_presets.cfg`, periksa nama paket.
3. Masukkan seluruh `game/` (tanpa `.godot/`) ke repo, termasuk biner.
4. Pasang workflow ke `.github/workflows/godot-android.yml` (§5 bila harus
   ditempel pemilik).
5. Jalankan workflow manual dari tab Actions; baca log apa adanya.
6. Bila hijau: catat link run, nama/ukuran/SHA-256 artifact, hasil
   `apksigner verify`. Itu tangga bukti tingkat 3.
7. Pemilik mengunduh artifact, memasang di HP, memainkan slice. Itu
   tingkat 4–5. Lulus maksimal tetap menunggu gerbang G0–G10 + G2B.

## 5. Langkah manual pemilik bila workflow harus ditempel sendiri

Izin aplikasi GitHub Muse mungkin menolak push file workflow. Bila itu
terjadi, pemilik menempel sendiri — tanpa kata sandi apa pun ke Muse:

1. Buka repo `Mrunited22/Journey-of-light` di browser/HP, masuk sebagai
   pemilik.
2. Tab **Actions** → **New workflow** → **set up a workflow yourself**,
   atau **Add file → Create new file** dengan nama persis
   `.github/workflows/godot-android.yml`.
3. Hapus isi contoh, tempel seluruh isi
   `docs/qa/rancangan-apk/godot-android.yml`, lalu **Commit changes**.
4. Untuk file biner: **Add file → Upload files**, seret folder `game/`
   (tanpa `.godot/`) dari laptop; GitHub web menerima unggahan folder.
   Bila terlalu besar sekali jalan, unggah per subfolder `assets/`.
5. Tab **Actions** → **Godot Android APK (bukti slice)** →
   **Run workflow** → tunggu, lalu buka run-nya.
6. Bila hijau, unduh artifact `journey-of-light-apk-debug` di bagian
   bawah halaman run, pasang APK di HP (izinkan pasang dari sumber itu
   bila Android bertanya), mainkan, dan laporkan hasilnya.
7. Bila merah, kirim tangkapan layar/log langkah yang gagal ke koordinator;
   jangan mengubah workflow sendiri dulu agar kegagalannya terbaca bersih.

Pemilik tidak perlu memasang Godot/JDK/Android SDK di laptop dan tidak
perlu membuat keystore untuk bukti slice ini.

## 6. Hambatan nyata dan yang belum terbukti

- Belum ada preset/workflow terpasang, run, artifact, atau APK. Rancangan
  ini belum terbukti jalan; kegagalan run pertama masih mungkin, terutama
  ETC2/ASTC, editor settings, dan nama aset.
- File biner belum masuk repo dan jalur push biner Muse belum terbukti.
- Ikon launcher belum ada; APK bukti akan memakai ikon bawaan.
- Visual APK hari ini akan memakai fallback v4/v3, bukan gait v5, sampai
  integrasi v5 dan nama sheet selaras.
- Nama paket `com.mrunited.journeyoflight` adalah usulan mengikuti pola
  aplikasi pemilik lain; koordinator/pemilik mengunci sebelum rilis apa
  pun, karena menggantinya nanti berarti aplikasi berbeda di HP.
- Performa dan rasa di HP pemilik tetap belum ada datanya sampai APK
  terpasang dan dimainkan.
