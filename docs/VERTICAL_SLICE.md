# VERTICAL SLICE MAKSIMAL — Journey of Light

Status: rencana pemilik pada 2026-12-19 WITA.
Proyek masih pra-produksi dan papan tugas tetap BELUM AKTIF.
Dokumen ini adalah rencana, bukan izin untuk mulai membangun.

## Tujuan

Membuat potongan kecil Mission 1 selama sekitar 3–5 menit yang sudah
mewakili kualitas game penuh: cerita, gerak, Layl, visual, suara, kontrol
HP, penyelamatan, dan APK. Jika potongan ini belum terasa indah, tenang,
dan menyentuh, perbaiki dulu sebelum memperpanjang misi.

## Alur yang dimainkan

1. Fajar di oasis. Hamza menerima surat ibu dan benih kehidupan dari
   Tetua Aka.
2. Pemain belajar berjalan, melompat, memanjat pendek, dan memanggil Layl.
3. Hamza mengambil air dan memberikannya kepada anak kecil yang kehausan.
4. Pemain mengetahui penjaga menguasai sumur dan menahan seorang tawanan.
5. Layl menunggu di tempat aman. Pemain memilih menyusup dan mengalihkan
   penjaga, kabur bila ketahuan, atau melawan langsung dengan pedang ringan.
6. Hamza membebaskan tawanan dan membuka gerbang sumur.
7. Warga kembali mengambil air. Anak kecil tersenyum dan memberi kurma.
8. Hamza dan Layl berangkat. Catatan singkat setelah misi dapat dibaca
   atau dilewati.

## Yang wajib terbukti

- Gerak Hamza halus; lompat dan mendarat terasa tepat.
- Tombol HP besar, sederhana, dan tidak menutupi jalur penting.
- Tombol aksi berubah sesuai keadaan: bicara, ambil air, beri air,
  bebaskan, buka gerbang, atau pedang.
- Layl mengikuti secara alami, berhenti di tempat aman, dan bereaksi
  kecil saat dipanggil; ia tidak terseret atau menembus platform.
- Oasis memakai parallax berlapis dengan platform side-view yang jelas.
- Sprite Hamza, Layl, Tetua Aka, anak kecil, tawanan, warga, dan penjaga
  konsisten dengan patokan visual pemilik.
- HUD sangat minimal; hati dan air hanya muncul seperlunya.
- Suara alam menjadi dasar; pilihan oud/ney dan musik saja disiapkan
  dalam pengaturan.
- Penjaga dapat dilewati dengan menyusup atau dilawan. Musuh pingsan
  atau kabur, tanpa darah.
- Checkpoint dekat dan kegagalan tidak memaksa pemain mengulang jauh.
- Dialog singkat, hangat, dan tidak menggurui.
- APK benar-benar ter-build, terpasang, dan dimainkan di HP pemilik.
  Jalur Godot dan GitHub Actions harus dibuktikan, bukan diasumsikan.

## Di luar cakupan slice

- Mission 2, Mission 3, Desa Safa, dan kenangan badai pasir penuh.
- Peta 6.000–10.000 piksel.
- Menunggang kuda, inventaris besar, toko, skor arcade, dan fitur lain
  yang tidak membuktikan rasa inti game.
- Rilis publik atau Play Store.

## Urutan kerja setelah pemilik mengaktifkan

1. **Agen 1 — Koordinator:** mengunci kontrak JSON, dialog slice,
   katalog entitas, dan kriteria lulus.
2. **Agen 4 — Pixel Art:** mengajukan palet dan ukuran sprite, lalu
   membuat Hamza, Layl, oasis berlapis, dan karakter slice.
3. **Agen 2 — Level:** membuat layout oasis pendek dengan dua jalur
   melewati penjaga, checkpoint, tawanan, sumur, dan pemicu dialog.
4. **Agen 3 — Gameplay:** gerak, tombol sentuh, Layl, dialog, air,
   penjaga, pedang ringan, pembebasan tawanan, dan HUD minimal.
5. **Agen 5 — QA/Audio/Integrator:** suara alam, pengujian HP lemah,
   daftar bug, dan pembuktian jalur build APK.
6. **Agen 1 — Koordinator:** menggabungkan hasil satu per satu,
   memeriksa build, dan menyerahkan APK untuk dimainkan pemilik.

Tugas yang saling bergantung dikerjakan berurutan. Tugas mandiri dapat
berjalan paralel hanya pada folder masing-masing.

## Gerbang kualitas

Slice dianggap lulus hanya jika pemilik dapat memainkannya dari awal
sampai akhir di HP, memahami tujuan tanpa penjelasan panjang, merasakan
Layl sebagai sahabat, dan ingin melanjutkan perjalanan. Bug yang membuat
pemain tersangkut, tombol sulit ditekan, Layl berperilaku aneh, atau
visual tidak terbaca harus diperbaiki sebelum misi diperpanjang.
