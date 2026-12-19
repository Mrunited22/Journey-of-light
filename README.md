# Journey of Light

Petualangan di Zaman Para Nabi — game Android 2D side-scrolling
action-adventure & platformer bertema edukasi sejarah Islam dan Ramadan.

> Status: **rencana / pra-produksi.** Belum ada game yang dibangun.
> Papan tugas tim ada di `TUGAS.md` dan statusnya masih `BELUM AKTIF`.

## Konsep

Pemain mengendalikan pengembara muda fiktif bersorban yang ditemani unta
pembawa perbekalan. Sosok/wajah para Nabi **tidak digambarkan**; pemain
belajar dari masyarakat, peristiwa, dan hikmah di sekitarnya melalui misi
sosial dan penyelamatan: membebaskan warga tertindas, membawa air dan
perbekalan, mengendap melewati patroli, memanjat, dan menyeberangi jembatan
rusak.

## Misi yang direncanakan

1. **Oasis Journey** — kota oasis di senja keemasan: pasar tenda kain,
   pohon kurma, bangunan bata batu pasir.
2. **Canyon Passage** — ngarai malam berbintang dan bulan sabit: jembatan
   kayu, gua berlentera hangat.
3. **Valley of Life** — lembah hijau, sungai jernih, kincir air kuno,
   bertransisi ke ngarai air terjun dan jembatan gantung rusak.

Referensi arah visual ada di `references/` (key art, bukan aset siap pakai).

## Arah teknis

- Godot 4.x / GDScript, data level dan dialog dari JSON
  (kontraknya: `docs/KONTRAK_JSON.md`)
- APK Android lewat GitHub Actions — jalur build ini **belum terbukti**
  untuk proyek ini dan harus dibuktikan pada prototipe kecil, bukan
  dijanjikan
- Langkah pertama nanti bukan peta 6.000–10.000 piksel, melainkan potongan
  kecil Mission 1 (vertical slice) yang membuktikan gerak, tombol sentuh,
  unta, dialog, penyelamatan, parallax, dan build APK

## Dokumen

- `PROJECT_BRIEF.md` — brief awal pemilik proyek
- `PETA_RENCANA.md` — peta rencana dan keputusan yang sudah dicatat
- `docs/MASTER_SPEC.md` — spesifikasi utama (draf, ada keputusan terbuka)
- `docs/KONTRAK_JSON.md` — kontrak data level & dialog antar-agen
- `docs/SPESIFIKASI_VISUAL.md` — usulan ukuran sprite, palet, dan frame
- `TUGAS.md` — papan tugas tim 5 agen

## Aturan aset & adab

- Hanya aset orisinal atau berlisensi bebas yang jelas. Jangan menyalin
  aset Metal Slug, Contra, atau game lain.
- Dialog tidak mengatasnamakan Nabi. Bedakan fakta sejarah, inspirasi,
  dan fiksi.
- Repo ini publik: jangan pernah menaruh password, keystore, token, atau
  file rahasia apa pun di sini.
