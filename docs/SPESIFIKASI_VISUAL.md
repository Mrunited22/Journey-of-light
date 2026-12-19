# Spesifikasi Visual — Vertical Slice

Patokan rasa adalah empat referensi visual pemilik. Aset produksi harus
mendekati kekayaan detail, pencahayaan hangat, tekstur batu/pasir, dan
proporsi Hamza–Layl pada referensi, sambil tetap terbaca sebagai game
side-view yang dapat dimainkan.

## Koreksi kualitas 2026-12-19 WITA

Aset Gelombang 1 32×48 yang digambar prosedural dari bentuk datar hanya
fondasi/placeholder. Pemilik menilai hasilnya belum seperti referensi.
Aset itu tidak boleh dianggap visual final.

Target Gelombang 1.5:

- Tampilan dasar 1280×720 untuk detail visual; koordinat gameplay lama
  boleh dipertahankan dan dirender dengan skala 2× agar level tidak rusak.
- Hamza dan manusia tampil sekitar 64×96; Layl sekitar 128×96.
- Wajah, sorban, pakaian, ransel, kantong benih, bulu/tali/selimut Layl,
  bayangan, dan highlight harus terbaca pada layar HP.
- Latar oasis 1280×720 berlapis dengan awan bertekstur, gunung, kastel,
  akuaduk, bangunan batu pasir, kios pasar, kurma, properti, tanah
  berbatu, dan pencahayaan fajar/senja hangat seperti referensi.
- Platform dan jalur pijak tetap side-view jelas; kedalaman gambar tidak
  boleh membuat collision membingungkan.
- HUD referensi tidak disalin: HUD game tetap sangat minimal sesuai
  keputusan pemilik.
- Animasi harus konsisten antar-frame. Bila sprite sheet hasil generasi
  gambar tidak konsisten, gunakan pose kunci yang dibersihkan dan
  dianimasikan terkendali, bukan frame acak yang berubah wajah/pakaian.

## Koreksi kedua 2026-12-19 WITA

Pemilik menilai bukti Gelombang 1.5 masih belum cukup mirip dan meminta
dinaikkan lagi. Target v3 bukan sekadar memperbesar aset v2:

- Proporsi Hamza lebih ramping dan alami seperti referensi, kepala tidak
  terlalu besar/chibi, wajah tidak terlalu anime, langkah terasa ringan.
- Layl mengikuti siluet referensi: leher/kepala, punuk, muatan, selimut,
  tali, dan pose duduk terasa hidup; tidak kaku seperti patung.
- Animasi dibuktikan sebagai GIF/video pendek: Hamza berjalan minimal
  8 frame, Layl berjalan minimal 8 frame, idle bernapas, lompat, panjat,
  Layl duduk-berdiri. Frame harus konsisten dan geraknya halus.
- Latar dibuat lebih hidup dan dalam: warga kecil, bayangan kontak,
  debu/cahaya, tekstur tanah dan bangunan, foreground, serta komposisi
  mendekati referensi tanpa menyalin HUD.
- Bukti akhir berupa adegan 1280×720, perbandingan berdampingan, sheet
  sprite, dan animasi pendek yang dapat dinilai pemilik sebelum integrasi.

## Koreksi animasi jalan

Pemilik menilai jalan pada bukti v3.1 belum natural dan belum smooth.
Animasi final harus memakai siklus jalan yang benar-benar terbaca:
kontak tumit, tumpuan, dorongan ujung kaki, ayunan lengan berlawanan,
putaran bahu/pinggul halus, naik-turun badan, gerak syal/ransel, dan
kecepatan tanah yang cocok dengan panjang langkah agar kaki tidak
meluncur. Layl memakai gait unta yang tenang dengan ayunan leher/kepala,
badan, telinga, tali, selimut, dan muatan. Target bukti berikutnya
12–16 frame per siklus atau interpolasi terkendali yang setara, diputar
sebagai video pendek dan kemudian dibuktikan di Godot/HP.

## Lingkungan hidup

Pemilik meminta environment terasa hidup seperti dunia yang benar-benar
bernapas. Gerak lingkungan harus lembut dan menyatu dengan rasa tenang:

- daun kurma dan tanaman bergoyang tertiup angin dengan fase berbeda;
- awan bergerak pelan, burung melintas sesekali, debu cahaya beterbangan;
- api unggun menyala, asap naik, percikan kecil, dan cahaya berdenyut;
- air sumur/oasis berkilau dan beriak;
- kain kios, tirai, bendera kecil, dan tali bergerak tertiup angin;
- warga bernapas, berbicara, membawa kendi, menimbang dagangan, berjalan
  pendek, anak kecil bergerak, penjaga berpatroli, tawanan bereaksi;
- bayangan dan cahaya berubah halus mengikuti api/lentera;
- gerak latar tidak boleh mengganggu jalur pijak atau membuat HP lemah
  berat. Gunakan lapisan, sprite animasi hemat, partikel terbatas, dan
  fase gerak berbeda agar tidak terlihat serempak seperti mesin.
- **Semua elemen harus menyatu seperti satu lukisan.** Pemilik menolak
  elemen bergerak yang ketara pisah/tempelan, terutama pohon kurma tinggi
  yang bergoyang sebagai sprite utuh di depan latar diam. Batang dan akar
  pohon stabil menyatu dengan tanah/bangunan; hanya pelepah/daun bergerak
  sangat halus. Palet, cahaya, tekstur, ketajaman, skala, dan bayangan
  elemen animasi harus sama dengan latarnya.
- Karakter juga tidak boleh terlihat seperti stiker/tempelan. Hamza, Layl,
  dan NPC memakai palet/cahaya/tekstur/ketajaman yang sama dengan latar,
  skala konsisten, bayangan kontak tepat di kaki, debu saat menapak, tepi
  bersih tanpa halo, dan cahaya tempat (api/lentera/air) yang memengaruhi
  tubuh mereka secara halus.

## Parallax

1. Langit, awan, matahari/bulan
2. Gunung, kastel, dan bangunan jauh
3. Bangunan, pasar, akuaduk, dan pohon tengah
4. Tanah/platform dan properti tempat berpijak
5. Foreground tipis yang tidak menutupi jalur

## Palet

Satu palet bersama untuk semua misi (pasir, batu pasir, kayu, hijau kurma,
langit hangat), tiap misi menggeser suhu warna: Mission 1 fajar/senja
keemasan, Mission 2 biru malam + lentera hangat, Mission 3 hijau segar.
