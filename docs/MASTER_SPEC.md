# MASTER_SPEC — Journey of Light

Status: AKTIF untuk vertical slice Mission 1, diperbarui 2026-12-19 WITA.
Keputusan pemilik di dokumen ini dan `TUGAS.md` adalah patokan tim.

## 1. Identitas

- Judul dikunci pemilik: Journey of Light
- Genre: 2D side-scrolling action-adventure & platformer, rasa arcade 16-bit
- Platform: Android; Godot 4.x / GDScript; data level & dialog JSON
- Ikon: Hamza, pengembara muda fiktif bersorban + Layl, unta pembawa perbekalan
- Arah pemilik (2026-12-19 WITA): karya impian, kualitas dulu; bukan
  mengejar rilis publik atau penghasilan sebagai tujuan pertama.
- Rasa inti pilihan pemilik: lebih tenang dan menyentuh, bukan penuh aksi.
- Cerita inti dikunci pemilik: pengembara mengantar amanah dan bertemu
  kakak laki-lakinya, Qinan, yang lama terpisah di akhir perjalanan. Amanah utama adalah
  surat keluarga dan benih kehidupan; lentera adalah ikon perjalanan yang
  hanya dinyalakan saat gelap; obat dipakai pada misi penyelamatan tertentu.
  Kakaknya orang baik, berpengalaman, dan suka menolong; mereka terpisah
  sejak kecil dan kakaknya dikira sudah hilang. Amanah diberikan oleh
  Tetua Aka, tetua kafilah yang hanya menduga penerima amanah adalah kakaknya.
- Unta sahabat perjalanan bersifat tenang dan bijak, dengan momen lucu
  sesekali agar tetap hidup tanpa merusak rasa damai.

## Standar maksimal semuanya

Pemilik menegaskan hasil harus maksimal di semua aspek, bukan hanya
visual. Vertical slice hanya lulus bila:

- visual dan animasi mendekati referensi serta terasa hidup;
- gerak, lompat, panjat, pedang, dan tombol sentuh terasa enak;
- Layl terasa sebagai sahabat, bukan pengikut kaku;
- level memberi pilihan menyusup/melawan yang adil dan memuaskan;
- cerita/dialog singkat tetapi menyentuh;
- audio alam/oud/ney menyatu dengan adegan;
- performa halus di HP lemah;
- APK benar-benar ter-build, terpasang, dan dimainkan pemilik.

Bagian yang sekadar berfungsi tetapi terasa kasar harus dipoles sebelum
misi diperpanjang.

## 2. Adab (tidak bisa ditawar)

- Sosok/wajah Nabi tidak digambarkan secara visual.
- Pemain adalah karakter fiktif; misi bersifat sosial/penyelamatan.
- Dialog tidak mengatasnamakan Nabi. Setiap materi sejarah ditandai:
  fakta / inspirasi / fiksi.

## 3. Mekanik inti

Jalan, lompat, memanjat, stealth melewati patroli penjaga, membebaskan
tawanan/warga, mengumpulkan air (WATER) & perbekalan/skor, menunggang
unta/kuda, dialog awal/akhir misi + chatter pada titik pemicu.

- **Nada aksi pilihan pemilik:** pedang ringan saja, menyatu dengan rasa
  tenang dan menyentuh; bukan tembak arcade. Musuh pingsan atau kabur,
  tanpa darah.
- **HUD pilihan pemilik:** sangat minimal. Hati dan air hanya tampil
  seperlunya; tanpa CREDIT dan tanpa SCORE arcade yang memenuhi layar.
- **Kontrol pilihan pemilik:** tombol besar dan sederhana, dengan tombol
  aksi kontekstual.
- **Kesulitan pilihan pemilik:** pemain dapat memilih tingkat kesulitan.
- **Suara pilihan pemilik:** suara alam saja, musik oud/ney bersama suara
  alam, atau musik saja.
- **Visual pilihan pemilik:** empat gambar referensi dikunci sebagai
  patokan warna dan suasana, lalu dibuat ulang menjadi aset yang dapat
  dimainkan.
- **Misi pilihan pemilik:** Mission 1 membebaskan sumur dan tawanan;
  Mission 2 mengantar obat kepada penggembala di ngarai malam; Mission 3
  memperbaiki jembatan bersama warga. Akhirnya Hamza dan Qinan menanam
  benih pertama bersama saat fajar di Desa Safa.
- **Detail cerita pilihan pemilik:** surat ditulis ibu Hamza; Hamza dan
  Qinan terpisah karena badai pasir, yang menjadi kenangan yang dapat
  dimainkan; edukasi disampaikan melalui catatan singkat setelah misi.
- Rincian keputusan briefing ada di `docs/BRIEFING_CERITA.md`.

## 4. Struktur folder (usulan, dikunci saat papan tugas AKTIF)

```
game/            proyek Godot (project.godot, scenes, scripts)
  scripts/       GDScript modular (Agen 3)
  data/levels/   mission_X_layout.json (Agen 2)
  data/dialog/   dialog per misi (Agen 1 menulis, Agen 3 membaca)
  assets/sprites/    sprite sheet (Agen 4)
  assets/backgrounds/ lapisan parallax (Agen 4)
  assets/audio/      SFX & musik (Agen 5)
docs/            spesifikasi & kontrak
references/      key art arah visual (bukan aset produksi)
```

Aturan anti-tabrakan: tiap agen hanya mengedit foldernya; perubahan
kontrak JSON hanya lewat koordinator.

## 5. Vertical slice pertama (bukan peta penuh)

Potongan kecil Mission 1 yang membuktikan, berurutan:

1. Gerak + lompat + tombol sentuh Android terasa enak di HP lemah
2. Unta mengikuti pemain
3. Satu dialog pemicu dan satu penyelamatan tawanan
4. Parallax berlapis berjalan mulus
5. APK ter-build lewat GitHub Actions dan terpasang di HP pemilik

Kriteria lulus tiap poin ditulis Agen 5 sebelum slice dimulai.
Peta misi 6.000–10.000 piksel adalah tujuan akhir, bukan langkah pertama.

## 6. Katalog entitas awal

Pengembara (pemain), unta perbekalan, warga, tawanan, penjaga patroli,
sumber air, perbekalan, checkpoint, pemicu dialog, jembatan rusak,
platform panjat. Detail perilaku menunggu keputusan nada aksi.
