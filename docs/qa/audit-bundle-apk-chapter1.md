# Audit Bundle/Export APK Chapter 1 Berikutnya — Journey of Light

Penulis: Agen 5 (QA Tester, Audio & Integrator), 2026-12-19 WITA.
Pemilik berkata GAS untuk APK Chapter 1 berikutnya. Dokumen ini mengaudit
bundle, kompresi, impor Godot, workflow yang sudah ada, daftar aset wajib,
dan risiko ukuran/performa HP lemah. Tidak ada push dari Agen 5.

## 1. Temuan utama

1. **Lapis yang benar-benar dipakai kode adalah `layer_tajam_soft_*.png`**
   (standar tajam-lembut yang disetujui pemilik), bukan `layer_01..05`.
   `main.gd` memprioritaskan tajam_soft dan menyaring lapis lain keluar.
   Ukurannya bukan ±7,5 MB melainkan **8,94 MiB** untuk 5 lapis
   3200×720 RGBA.
2. **Folder `game/assets/oasis_original/` totalnya 46 MB.** Selain 5 lapis
   tajam_soft ada lapis generasi lama, plat peta 3200, dan segmen yang
   tidak dipakai permainan. Bila bundle menyalin folder ini utuh dan
   preset mengekspor semua resource, APK membengkak puluhan MB oleh aset
   mati. Bundle harus memilih file, dan preset kini menjadi pengaman
   kedua (lihat §5).
3. **Bundle yang ada sekarang adalah bundle APK pertama** (47 entri,
   tar.gz 7,8 MB, SHA-256 cocok): audio, props lama, sprites_v4, dan plat
   `environment_v1/oasis_plate_v4_unified.png`. Belum ada oasis_original
   di dalamnya. Bundle berikutnya harus dibuat ulang, bukan ditambal
   diam-diam.
4. Plat referensi `environment_v1` kini dikecualikan dari ekspor: pemilik
   menolak APK pertama karena memakai ulang gambar kirimannya, jadi plat
   itu tidak boleh ikut APK berikutnya walau hanya sebagai fallback.

## 2. Ukuran dan kompresi aman 5 lapis tajam_soft

Diukur Agen 5 dari file aktual (total asli 8,94 MiB):

| Pilihan | Total 5 lapis | Risiko |
|---|---:|---|
| PNG asli / PNG optimize | 8,94 / 8,93 MiB | Paling aman visual; optimize hampir tidak membantu |
| PNG kuantisasi 256 warna | 2,10 MiB | Banding langit/gradasi fajar mungkin terlihat |
| **WebP kualitas 90, resolusi penuh** | **1,62 MiB** | Kecil; perlu perbandingan visual tajam-lembut sebelum dikunci |
| WebP kualitas 85, resolusi penuh | 1,31 MiB | Lebih berisiko menghaluskan detail batu/daun |
| PNG 2400×540 | 5,12 MiB | Turun resolusi 25%; memori tekstur turun |
| WebP 88 pada 2400×540 | 0,88 MiB | Sangat kecil; ketajaman di HP besar perlu dinilai |
| PNG 1600×360 | 2,25 MiB | Setengah resolusi; berisiko buram di layar HP tajam |
| WebP 88 pada 1600×360 | 0,41 MiB | Paling ringan; hanya bila uji HP membuktikan tetap tajam |

Rekomendasi bertahap:

- **APK berikutnya (gas sekarang):** pakai PNG tajam_soft asli 8,94 MiB
  bila koordinator ingin tanpa perubahan kode/nama file. Ukuran itu masih
  masuk akal untuk bukti Chapter 1 dan menjaga standar tajam-lembut yang
  baru disetujui pemilik.
- **Penghematan berikutnya:** konversi WebP q90 resolusi penuh menjadi
  1,62 MiB (hemat ±7,3 MiB di bundle dan APK), dengan syarat Agen 4
  membandingkan berdampingan dan Agen 3 mengubah nama file yang dicari
  kode dari `.png` ke `.webp`. Godot 4.3 mengimpor WebP sebagai tekstur.
- Jangan kuantisasi PNG untuk langit fajar tanpa bukti visual; banding
  adalah musuh rasa lembut yang diminta pemilik.
- Audio WAV game ±5,8 MiB adalah kandidat penghematan sesudahnya
  (loop environment ke OGG), bukan penghalang APK ini.

Catatan bundle base64: ukuran teks bundle naik ±33% dari tar.gz-nya.
Tar.gz sendiri mengompresi PNG yang sudah terkompresi hanya sedikit;
WebP mengecilkan bundle jauh lebih efektif daripada gzip.

## 3. Impor Godot dan memori tekstur

- `.import` lapis yang ada: `compress/mode=0` (lossless),
  `mipmaps/generate=true`. Itu benar untuk latar yang diskala 0,5 dengan
  filter linear mipmap anisotropik di kode.
- **File `.import` wajib ikut bundle** untuk lapis dan sprite penting.
  Tanpa `.import`, impor ulang di runner memakai bawaan Godot dan
  pengaturan mipmap dapat hilang, membuat latar berkilau saat bergerak.
- ETC2/ASTC kini sudah aktif di `game/project.godot`
  (`import_etc2_astc=true`), dan workflow juga memastikannya di checkout.
- Memori tekstur 5 lapis 3200×720 RGBA: ±9,2 MiB per lapis, total
  ±46 MiB, ditambah mipmap ±33% menjadi **±61 MiB** hanya untuk latar.
  Ini risiko performa terbesar di HP lemah, lebih besar daripada ukuran
  file-nya. Pilihan penurunannya, urut dari paling aman:
  1. Tetap resolusi penuh untuk APK bukti ini, ukur FPS/panas/RAM di HP
     pemilik, baru putuskan.
  2. Turun ke 2400×540: memori latar ±34 MiB dengan mipmap.
  3. Uji impor VRAM ETC2/ASTC khusus lapis latar; hemat memori besar
     tetapi artefak/alpha harus dinilai visual dulu.
- Lima lapis layar-penuh berarti overdraw besar di GPU HP lemah.
  Anggaran partikel gerbang G2B tetap berlaku; bila FPS jatuh, kurangi
  partikel dan resolusi lapis jauh (sky/far) lebih dulu daripada lapis
  platform yang menentukan keterbacaan jalur.

## 4. Daftar aset wajib bundle berikutnya

Bundle tar.gz berisi path relatif akar repo. Yang wajib:

```text
game/assets/oasis_original/layer_tajam_soft_sky.png        (+ .import)
game/assets/oasis_original/layer_tajam_soft_far.png        (+ .import)
game/assets/oasis_original/layer_tajam_soft_mid.png        (+ .import)
game/assets/oasis_original/layer_tajam_soft_platform.png   (+ .import)
game/assets/oasis_original/layer_tajam_soft_foreground.png
game/assets/oasis_original/oasis_original_manifest.json
game/assets/oasis_original/prop_*.png                      (8 props orisinal + .import)
game/assets/sprites_v4/hamza_v4.png, hamza_idle_v4.png,
  hamza_walk8key_sheet.png, layl_v4.png, layl_walk8key_sheet.png,
  tetua_aka_v4.png, anak_kecil_v4.png, warga_v4.png,
  penjaga_v4.png, tawanan_v4.png, walk_timing_v5.json      (+ .import)
game/assets/audio/*.wav                                    (23 WAV game)
game/assets/audio/audio_modes.json
game/assets/props/prop_gate.png, prop_lantern.png, prop_well.png
game/assets/tiles/tile_*.png
game/assets/sprites/*_sheet.png                            (fallback kecil)
```

Yang **tidak** masuk bundle berikutnya:

- `oasis_original/layer_01..05`, `layer_v3_*`, `oasis_map_3200_*`,
  `segment_*.png` (generasi lama/plat/segmen, ±37 MB)
- `environment_v1/oasis_plate_v4_unified.png` (plat referensi ditolak
  pemilik sebagai latar final)
- `parallax_v2/`, `parallax_v3/`, `sprites_v2/`, `sprites_v3/`,
  `sprites_npc/`, `sprites_npc_scaled/` kecuali Agen 3 menyatakan kode
  memakainya pada build ini
- `preview_soundscape_oasis.wav/.mp3`, `art-source/`, cache `.godot/`,
  keystore/rahasia apa pun

Catatan kejujuran aset: kode masih menunjuk `assets/sprites_v5/*` dan
`assets/parallax_v4/` yang belum ada; fallback v4 yang dipakai. Itu tidak
menghalangi APK, tetapi gait/visual yang dinilai pemilik adalah fallback
itu sampai aset v5 benar-benar masuk.

## 5. Workflow dan preset yang sudah ada

- Workflow `.github/workflows/godot-android.yml` sudah ada dan sesuai:
  manual `workflow_dispatch`, decode bundle base64 + verifikasi SHA-256,
  ETC2/ASTC, JDK 17, SDK Godot 4.3, Godot 4.3-stable + template resmi,
  debug keystore sesaat, impor headless, ekspor debug, verifikasi
  SHA-256/apksigner/aapt2, artifact, Release asset. Tidak perlu workflow
  baru untuk APK Chapter 1 ini.
- Preset `game/export_presets.cfg` diperbarui Agen 5 pada audit ini:
  `exclude_filter` kini juga mengecualikan `parallax_v3`, `sprites_v3`,
  `environment_v1`, dan file oasis_original generasi lama/plat/segmen,
  sebagai pengaman kedua bila bundle menyalin terlalu banyak. Salinan di
  `docs/qa/rancangan-apk/export_presets.cfg` disamakan.
- Perkiraan sumbangan aset ke APK: lapis PNG 8,9 MiB + audio 5,8 MiB +
  sprite/props ±1 MiB, di luar mesin Godot dua arsitektur. Angka APK
  akhir hanya boleh disebut dari artifact run hijau, bukan perkiraan ini.
- Dua arsitektur (armeabi-v7a + arm64-v8a) menjaga HP lemah lama tetap
  bisa memasang, dengan harga ukuran. Bila APK terasa terlalu besar untuk
  kuota pemilik, pilihan arm64 saja adalah keputusan pemilik/koordinator.

## 6. Risiko dan gerbang sebelum dinyatakan bagus

- Ukuran: bundle base64 PNG penuh ±12 MB teks untuk lapis saja; WebP q90
  menurunkannya ke ±2,2 MB teks. Push snapshot teks besar dapat lambat
  atau ditolak; pecah part tetap seperti konvensi bundle.
- Performa: memori latar ±61 MiB + overdraw 5 lapis + partikel
  environment + audio WAV. Uji wajib di HP pemilik: FPS median/1%
  terendah, freeze, panas, baterai, RAM, mengikuti gerbang G2B/G8.
- Visual: kompresi apa pun sesudah PNG asli harus dibandingkan terhadap
  standar tajam-lembut yang disetujui pemilik, bukan hanya angka ukuran.
- Keselarasan: landmark lukisan (sumur/pasar/gerbang) terhadap collision
  JSON dan ghosting depth-band adalah risiko yang sudah dicatat Agen 3;
  APK ini adalah alat pemilik menilainya, bukan bukti sudah selaras.
- Belum terbukti: run hijau bundle baru, ukuran APK nyata, FPS HP,
  dan penilaian pemilik atas Chapter 1 ini.
