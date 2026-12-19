# MASTER_SPEC — Journey of Light (DRAF)

Status: draf pra-produksi, disiapkan koordinator 2026-12-19 WITA.
Belum aktif. Keputusan yang belum diambil pemilik ditandai **[TERBUKA]**
dan tidak boleh dikunci agen mana pun sebelum tertulis di `TUGAS.md`.

## 1. Identitas

- Judul sementara: Journey of Light / Petualangan di Zaman Para Nabi
- Genre: 2D side-scrolling action-adventure & platformer, rasa arcade 16-bit
- Platform: Android; Godot 4.x / GDScript; data level & dialog JSON
- Ikon: pengembara muda fiktif bersorban + unta pembawa perbekalan

## 2. Adab (tidak bisa ditawar)

- Sosok/wajah Nabi tidak digambarkan secara visual.
- Pemain adalah karakter fiktif; misi bersifat sosial/penyelamatan.
- Dialog tidak mengatasnamakan Nabi. Setiap materi sejarah ditandai:
  fakta / inspirasi / fiksi.

## 3. Mekanik inti

Jalan, lompat, memanjat, stealth melewati patroli penjaga, membebaskan
tawanan/warga, mengumpulkan air (WATER) & perbekalan/skor, menunggang
unta/kuda, dialog awal/akhir misi + chatter pada titik pemicu.

- **[TERBUKA] Nada aksi:** non-kekerasan (pengalihan, tongkat, lempar batu
  pengalih; rekomendasi koordinator) vs aksi pedang ringan vs tembak
  arcade. Brief menyebut combat, mekaniknya stealth/penyelamatan.
- **[TERBUKA] HUD:** CREDIT dipertahankan sebagai rasa arcade, atau
  diganti nyawa/checkpoint agar ramah pemain mobile.
- HUD dasar: WATER, SCORE, nama misi.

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
