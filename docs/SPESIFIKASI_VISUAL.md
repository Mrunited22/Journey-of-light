# Spesifikasi Visual (USULAN — menunggu dikunci)

Usulan koordinator agar Agen 4 punya angka konkret untuk dinilai, bukan
keputusan final. Dikunci bersama pemilik sebelum produksi aset dimulai.
Patokan rasa: 4 key art di `references/`.

## Angka usulan

- Resolusi dasar (viewport): 640×360, diskalakan ke layar HP
  (stretch mode Godot, jaga rasio)
- Tile dunia: 32×32 piksel
- Pengembara: sprite 32×48, tinggi tampil ±48 piksel
- Unta: sprite 64×48
- Warga/tawanan/penjaga: 32×48, siluet dibedakan pakaian & postur
- Frame animasi awal: jalan 6, lompat 2 (naik/turun), panjat 4,
  unta jalan 6, idle 2. Tambahan frame hanya bila slice pertama terasa kaku

## Parallax (lapisan terpisah, dari belakang)

1. Langit + matahari/bulan
2. Gunung/bangunan jauh
3. Bangunan/pohon tengah
4. Platform & properti tempat berpijak (side-view tegas)
5. Foreground tipis (opsional, jangan menutupi jalur)

Catatan dari key art: perspektif referensi agak miring/dalam. Versi game
harus side-view datar supaya jalur pijakan selalu terbaca pemain.

## Palet

Satu palet bersama untuk semua misi (pasir, batu pasir, kayu, hijau kurma,
langit hangat), tiap misi menggeser suhu warna: Mission 1 senja keemasan,
Mission 2 biru malam + lentera hangat, Mission 3 hijau segar.
Palet final diekstrak Agen 4 dari referensi dan diajukan sebagai swatch
sebelum sprite pertama dibuat.
