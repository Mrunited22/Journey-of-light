# TUGAS — Journey of Light

STATUS: AKTIF

Diaktifkan pemilik pada 2026-12-19 WITA untuk membuat vertical slice
Mission 1. Pembaruan dilakukan bertahap selama perjalanan; kualitas dan
rasa inti lebih penting daripada kecepatan menambah misi.

## Standar pemilik: maksimal semuanya

Pemilik menegaskan pada 2026-12-19 WITA: **“Intinya harus maksimal
semuanya bro.”** Standar ini berlaku untuk visual, animasi, gameplay,
kontrol, level, cerita/dialog, Layl, penjaga, audio, performa HP lemah,
dan build APK. Hasil yang sekadar “berfungsi” belum lulus. Setiap agen
wajib mengaudit hasil sendiri, mencari bagian paling lemah, memperbaikinya,
dan membuktikan kualitasnya dengan preview, simulasi, atau pengujian.
Placeholder hanya alat sementara dan tidak boleh diserahkan sebagai hasil
akhir. Kualitas didahulukan daripada menambah misi atau fitur.

## Aturan bersama

- Pemilik proyek adalah pengambil keputusan akhir. Ide dan perubahan arah
  masuk melalui Agen 1 Koordinator, lalu koordinator memperbarui papan ini.
- Baca `docs/BRIEFING_CERITA.md`, `docs/MASTER_SPEC.md`,
  `docs/VERTICAL_SLICE.md`, dan kontrak yang ditunjuk tugasmu.
- Kerjakan hanya folder tugasmu. Jangan mengedit folder agen lain dan
  jangan push; koordinator memeriksa serta menggabungkan hasil.
- Adab: sosok/wajah Nabi tidak digambarkan. Pemain adalah Hamza, karakter
  fiktif bersama Layl. Dialog tidak mengatasnamakan Nabi. Bedakan fakta
  sejarah, inspirasi, dan fiksi.
- Gunakan aset orisinal atau berlisensi bebas yang jelas. Jangan menyalin
  aset Metal Slug, Contra, Roblox, atau game lain.
- Nada aksi terkunci: pedang ringan; musuh pingsan atau kabur, tanpa darah.
  Pemain bebas menyusup atau melawan langsung.
- HUD sangat minimal. Kontrol HP besar dan sederhana dengan tombol aksi
  kontekstual. Kesulitan dan mode suara dapat dipilih pemain.
- Laporkan: selesai apa, file apa, cara memeriksa, yang belum terbukti,
  dan hambatan. Jangan mengklaim build/APK berhasil tanpa bukti run dan
  file hasil yang terverifikasi.

## Gelombang 1 — fondasi vertical slice

### Agen 1 — Koordinator

- Mengunci kontrak JSON v1, dialog Mission 1, katalog entitas, dan
  kriteria integrasi.
- Menggabungkan hasil agen satu per satu dan melaporkan status tunggal
  kepada pemilik.

### Agen 2 — Level

- Folder: `game/data/levels/` dan `docs/level-notes/`.
- Buat `mission_1_layout.json` untuk oasis pendek 3–5 menit: spawn,
  platform, panjatan pendek, Tetua Aka, Layl, anak kecil, air, dua jalur
  melewati penjaga, tawanan, sumur, gerbang, checkpoint, pemicu dialog,
  dan tujuan keluar.
- Tulis catatan jalur menyusup dan jalur melawan.

### Agen 3 — Gameplay

- Folder: `game/scripts/` dan `game/scenes/gameplay/`.
- Buat fondasi Godot/GDScript modular: gerak, lompat, panjat, tombol
  sentuh, tombol aksi kontekstual, Layl mengikuti/menunggu, dialog,
  air, penjaga, pedang ringan, tawanan, gerbang, checkpoint, HUD minimal,
  dan pembaca JSON sesuai kontrak v1.
- Gunakan placeholder bentuk/warna bila aset Agen 4 belum siap; jangan
  menunggu aset final untuk membuktikan gerak.

### Agen 4 — Pixel Art

- Folder: `game/assets/` dan `art-source/`.
- Kunci palet oasis dari referensi pemilik dan buat sprite awal Hamza,
  Layl, Tetua Aka, anak kecil, tawanan, warga, penjaga, serta lapisan
  parallax oasis yang terpisah dan terbaca side-view.
- Sertakan daftar nama aset, ukuran, frame, dan cara memeriksa.

### Agen 5 — QA, Audio & Integrator

- Folder: `game/assets/audio/`, `tests/`, dan `docs/qa/`.
- Tulis kriteria lulus vertical slice dan daftar uji HP lemah.
- Siapkan suara alam dasar serta pilihan oud/ney dan musik saja.
- Teliti dan buktikan jalur build APK Godot melalui GitHub Actions;
  pisahkan yang terbukti, belum terbukti, dan langkah manual pemilik.
  Jangan menaruh rahasia/keystore di repo publik.

## Gelombang 1.5 — koreksi visual mendekati referensi

Pemilik menilai aset Gelombang 1 belum seperti gambar referensi. Agen 4
menaikkan visual oasis, Hamza, dan Layl ke target
`docs/SPESIFIKASI_VISUAL.md` terbaru: detail 1280×720, karakter tampil
sekitar 64×96 dan Layl 128×96, tekstur serta pencahayaan hangat, tanpa
menyalin HUD referensi. Hasil pertama adalah bukti satu adegan oasis yang
dapat dibandingkan langsung dengan referensi sebelum seluruh aset diganti.
Agen 3 mengintegrasikan skala/aset baru setelah bukti visual diterima
koordinator.

## Gelombang 1.6 — visual v3 dan animasi terbukti

Pemilik menilai Gelombang 1.5 belum cukup mirip. Agen 4 menaikkan lagi
proporsi Hamza/Layl, kehidupan latar, dan membuktikan animasi jalan
Hamza serta Layl dalam GIF/video pendek sesuai koreksi kedua di
`docs/SPESIFIKASI_VISUAL.md`. Integrasi final menunggu penilaian pemilik.

## Gerbang gelombang berikutnya

Tidak memperpanjang misi sebelum vertical slice dapat dimainkan pemilik
dari awal sampai akhir di HP, Layl terasa sebagai sahabat, kontrol enak,
visual terbaca, dan jalur APK terbukti.
