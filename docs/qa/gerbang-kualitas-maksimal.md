# Gerbang Kualitas Maksimal — Journey of Light Vertical Slice

Penulis: Agen 5 (QA Tester, Audio & Integrator), audit standar maksimal
2026-12-19 WITA. Acuan: perintah pemilik **“Intinya harus maksimal
semuanya bro”** di `TUGAS.md` dan `docs/MASTER_SPEC.md`, kriteria terukur
di `docs/qa/vertical-slice-acceptance.md`, tangga bukti APK di
`docs/qa/godot-android-build-route.md`.

Dokumen ini adalah daftar gerbang yang harus dilewati **sebelum integrasi
dinyatakan lulus**. Sekadar berfungsi belum lulus. Placeholder belum lulus.
Bagus di screenshot tetapi kaku saat dimainkan belum lulus. Halus di editor
tetapi berat di HP pemilik belum lulus.

## 1. Audit diri Agen 5 pada audit ini

Bagian terlemah hasil Agen 5 sendiri yang ditemukan dan ditindaklanjuti:

| Temuan audit | Tindakan | Bukti |
|---|---|---|
| Kriteria lulus awal kuat di bug teknis, lemah menangkap visual/animasi/game feel/level/cerita sebagai kualitas | Ditambah §13 standar maksimal di dokumen acceptance + gerbang G1–G10 di dokumen ini | Kedua dokumen QA |
| Momen aksi slice bisu: tidak ada bunyi pedang, penjaga pingsan, percik air, gerbang, checkpoint, kurma, dialog | Dibuat 7 SFX prosedural orisinal dan dimasukkan ke pemetaan mode | `game/assets/audio/*.wav`, `audio_modes.json` v2 |
| Ukuran ujung loop awal menyesatkan untuk bunyi noise (air melonjak 0,033, tetapi langkah sampel normalnya sendiri bermedian 0,055) | Crossfade air diperpanjang dan uji loop diperbaiki membandingkan loncatan titik loop terhadap langkah median file; semua loop kini di bawah langkah mediannya | `tests/check_audio_assets.py` |
| Bunyi sekali-main berpotensi klik dan membawa DC offset | DC dibuang, fade 6 ms di kedua ujung | Uji DC + tepi bunyi di skrip uji |
| Petikan oud masih berdengung kasar khas sintesis mentah | Dilembutkan sebelum envelope | `generate_audio.py`, regenerasi identik |
| Ney terlalu dominan dibanding oud/dialog | Peak dan napas ney diturunkan; volume pemetaan tetap lebih rendah dari oud | README audio, `audio_modes.json` |
| `.import` keempat loop belum mengaktifkan loop | Diset `edit/loop_mode=1` sebagai pengaman kedua selain kode Agen 3 | File `.import` di folder audio |
| Dokumen QA menyebut proyek Godot belum ada, padahal Agen 3 sudah membuatnya (Godot 4.3, GL Compatibility) | Status di dokumen acceptance dan build route diperbarui; komponen SDK disesuaikan ke Godot 4.3 | Kedua dokumen QA |
| Tangga bukti APK belum memisahkan “boleh mengklaim apa” di tiap tingkat | Ditambah tabel tingkat bukti dan klaim yang diizinkan | `godot-android-build-route.md` §9 |

Yang **tidak** bisa diperbaiki Agen 5 dari foldernya: memicu SFX baru dari
kode gameplay (Agen 3), memasang preset/workflow (koordinator/pemilik),
dan menilai rasa akhir (pemilik di HP-nya). Itu dicatat sebagai hambatan,
bukan ditutupi.

## 2. Aturan gerbang

1. Semua gerbang G0–G10 termasuk G2B harus lulus. Satu gerbang gagal = integrasi belum
   lulus, walau gerbang lain sempurna.
2. Setiap gerbang butuh **bukti yang dapat diperiksa ulang**: rekaman,
   GIF/video, screenshot perbandingan, log angka, link run, atau catatan
   uji bertanggal. Kesan lisan saja bukan bukti, kecuali penilaian rasa
   pemilik pada G10 yang memang hak pemilik.
3. Bukti terkuat adalah APK di HP pemilik. Bukti editor/simulasi hanya
   membuka jalan ke uji HP, tidak menggantikannya.
4. Placeholder apa pun yang terlihat/terdengar pemain pada hasil yang
   dinyatakan lulus = G0 gagal otomatis.
5. Skor kualitas per aspek memakai skala §3. Tidak ada aspek di bawah 2;
   aspek inti (visual, animasi, kontrol/game feel, Layl, audio, rasa
   keseluruhan) harus 3 menurut penilaian pemilik.
6. Bug P0/P1 terbuka = gagal, apa pun skornya. Definisi di dokumen
   acceptance §10.
7. Perbaikan diarahkan ke aspek terlemah lebih dulu, lalu diuji ulang pada
   bukti yang sama agar kemajuannya terlihat, bukan berpindah patokan.

## 3. Skala skor kualitas

| Skor | Arti | Contoh |
|---|---|---|
| 0 | Placeholder | Kotak warna, sprite datar sementara, bunyi asal, teks contoh |
| 1 | Berfungsi tetapi kasar | Bisa dimainkan, tetapi kaku, sepi, atau jauh dari referensi |
| 2 | Bagus | Rapi, terbaca, enak; masih ada bagian yang terasa belum hidup |
| 3 | Maksimal | Mendekati referensi/rasa yang dikunci pemilik; terasa hidup dan menyentuh saat dimainkan di HP |

Skor diberikan koordinator bersama pemilik dari bukti, bukan oleh agen
pembuatnya sendiri. Agen boleh mengusulkan skor; pemilik yang mengunci
aspek inti.

## 4. Gerbang G0 — Tanpa placeholder, siap diuji sebagai karya

- Tidak ada sprite, latar, bunyi, teks, atau tombol placeholder yang
  terlihat/terdengar dalam slice.
- Semua aset yang dipakai orisinal atau berlisensi bebas jelas; tidak ada
  aset Metal Slug/Contra/Roblox/game lain, tidak ada musik berhak cipta.
- Nama, ikon, dan tampilan awal sudah Journey of Light, bukan bawaan Godot.
- Bukti: daftar aset terintegrasi + rekaman playthrough; peninjau menandai
  setiap placeholder yang masih terlihat.

## 5. Gerbang G1 — Visual mendekati referensi pemilik

- Adegan oasis dibandingkan berdampingan dengan referensi Mission 1
  pemilik: cahaya fajar hangat, pasar tenda, kurma, bangunan batu pasir,
  saluran air, kedalaman latar. Kaya dan hidup, bukan datar.
- Hamza ramping alami, tidak chibi/anime berlebihan; sorban, wajah profil
  tenang, pakaian dan ransel terbaca pada ukuran tampil di HP.
- Layl terbaca sebagai unta sahabat: leher, punuk, selimut, muatan, tali,
  pose duduk/berdiri hidup; bukan bentuk generik.
- Jalur jalan side-view tetap tegas: pemain tahu mana tanah, platform,
  panjatan, dan jurang tanpa menebak, walau latar kaya.
- Parallax berlapis bergerak halus tanpa tepi kosong, sobekan, atau
  pengulangan yang mencolok selama menyusuri slice.
- HUD tetap sangat minimal; kekayaan visual tidak dibayar dengan
  WATER/SCORE/CREDIT memenuhi layar.
- Bukti: gambar perbandingan referensi vs hasil pada resolusi tampil,
  rekaman menyusuri slice, penilaian pemilik. Skor visual harus 3.

## 6. Gerbang G2 — Animasi hidup dan halus

- Jalan Hamza dan Layl minimal 8 frame yang konsisten, tanpa kaki meluncur
  (foot sliding) yang terlihat, tanpa anggota tubuh berubah bentuk.
- Idle bernapas, lompat, panjat, ayunan pedang, dan duduk/berdiri Layl
  terbaca jelas dan menyambung tanpa patah.
- Warga/anak/tawanan/penjaga tidak membeku seperti patung di adegan yang
  seharusnya hidup; gerakan kecil latar (kain, kurma, debu, cahaya) ada
  secukupnya tanpa mengganggu keterbacaan.
- Animasi selaras dengan bunyi langkah/lonceng dan dengan kecepatan gerak
  sebenarnya di tanah.
- Bukti: GIF/video animasi jalan Hamza + Layl, rekaman gameplay di HP,
  pemeriksaan frame/baseline oleh Agen 4. Skor animasi harus 3.

## 6B. Gerbang G2B — Environment hidup dan audio selaras gerak

Permintaan pemilik: pohon, awan, api, orang-orang, dan environment
bergerak agar terasa hidup. Gerbang ini menilai geraknya **dan**
kesesuaian bunyinya sebagai satu kesatuan; visual bergerak dengan bunyi
yang salah tempat tetap gagal, begitu pula sebaliknya.

### Gerak visual yang wajib hidup

- **Pohon kurma/tanaman:** pelepah bergoyang pelan tidak serempak antar
  pohon, sesekali daun/debu kecil jatuh; batang tidak ikut melentur
  mustahil dan goyangan tidak mengaburkan jalur jalan.
- **Awan/langit:** awan bergeser sangat pelan mengikuti parallax-nya,
  burung jauh sesekali melintas; langit tidak membeku dan tidak pula
  bergerak secepat latar depan.
- **Api unggun/lentera:** nyala berkelap-kelip tidak berirama mesin,
  cahaya hangat berdenyut halus di tanah dan wajah terdekat, percikan
  kecil naik lalu padam; tidak ada kedipan keras yang melelahkan mata.
- **Orang-orang:** warga pasar bergerak/beraktivitas kecil (menawar,
  mengangkat kendi, berjalan pendek), anak dan tawanan bernapas/bergerak
  sesuai keadaan; tidak ada kerumunan patung dan tidak ada warga menembus
  Hamza/Layl/platform.
- **Air:** permukaan sumur/saluran berkilau dan bergerak; percik saat air
  diambil/diberikan; warga yang kembali mengambil air setelah gerbang
  terbuka terlihat hidup.
- **Kain/debu/cahaya:** tenda dan pakaian berkibar kecil, debu langkah
  muncul saat kaki menyentuh tanah, bayangan kontak mengikuti gerak.
- Semua gerak lingkungan berputar tanpa lompatan terlihat, tanpa pola
  pengulangan yang mudah ditebak dalam 2 menit menatap satu adegan.

### Kesesuaian audio dengan gerak

Lapisan bunyi environment Agen 5 (`angin_daun_loop.wav`,
`burung_jauh_loop.wav`, `api_unggun_loop.wav`, `pasar_warga_loop.wav`,
`kain_angin_loop.wav`, `napas_layl_loop.wav`, langkah pasir dan batu
Hamza, langkah/lonceng Layl, ditambah angin dan air yang sudah ada)
wajib:

- **Angin daun** menguat saat hembusan visual menggerakkan pelepah dan
  melemah saat pohon tenang; bukan desis rata tanpa hubungan.
- **Burung jauh** terdengar jarang dan jauh, idealnya saat burung terlihat
  melintas; tidak berbunyi terus-menerus dan tidak sedekat telinga.
- **Api** hanya menonjol di dekat api; letupannya acak selaras kelap-kelip,
  memudar halus saat Hamza menjauh.
- **Pasar/warga** berupa gumaman tanpa kata yang dimengerti, menonjol di
  area pasar dan memudar di sumur/jalur penjaga agar ketegangan dan dialog
  tetap terbaca.
- **Air** menonjol dekat sumur/saluran dan saat percik ambil/beri air.
- **Langkah** Hamza/Layl tepat pada kontak kaki dan debu langkahnya;
  berhenti saat berhenti. Langkah Hamza mengikuti permukaan: pasir di
  pasir, batu di atap/saluran/batu.
- **Kain tertiup angin** berkibar sefase kain tenda/pakaian visual dan
  menonjol dekat pasar/tenda.
- **Napas dan lonceng Layl** hanya terdengar saat Layl dekat/menunggu,
  sangat pelan, dan ikut turun saat dialog agar dialog tetap jelas.
- Semua lapisan mengikuti **mode suara pilihan pemain**: Alam saja dan
  Oud/ney + alam memuat environment; Musik saja mematikannya. Ganti mode
  tidak mereset gerak visual dan tidak menimbulkan bunyi letup.
- Perpindahan antar area memakai fade halus 500–1000 ms; tidak ada bunyi
  yang muncul/hilang mendadak di batas tak terlihat.

### Batas partikel dan frame agar HP lemah tetap halus

Anggaran awal QA untuk adegan tersibuk (pasar + api + warga + parallax +
Hamza/Layl bersamaan), diuji pada HP pemilik:

| Unsur | Batas awal |
|---|---|
| Total partikel aktif bersamaan | ≤ 250 |
| Percikan api | ≤ 80 |
| Debu langkah/lingkungan | ≤ 60 |
| Daun/debu jatuh | ≤ 40 |
| Percik air | ≤ 50 |
| Burung visual bersamaan | ≤ 6 |
| Warga bergerak bersamaan di layar | Dicatat; target ≤ 12 tanpa penurunan frame |

- Partikel memakai tekstur kecil dan tidak ada skrip per partikel yang
  berjalan tiap frame; gerak lingkungan yang jauh dari kamera boleh
  diperlambat/dihentikan di luar layar.
- Dengan semua environment menyala, target performa G8 tetap berlaku:
  median ≥30 FPS, 1% terendah ≥24 FPS, tanpa freeze >500 ms. Environment
  hidup tidak boleh dibayar dengan permainan patah-patah.
- Bila anggaran terlampaui, yang dikurangi adalah jumlah partikel/jarak
  tampil, bukan menghilangkan kehidupan adegan sama sekali; pengurangan
  dicatat dan dinilai pemilik.
- Bukti: rekaman 2 menit adegan tersibuk bersuara pada ketiga mode suara,
  hitungan partikel aktif, angka FPS/frame time di HP pemilik, dan
  penilaian pemilik. Skor environment hidup harus 3.

## 7. Gerbang G3 — Game feel dan kontrol enak

- Jalan, lompat (termasuk coyote time/jump buffer bila ada), panjat, dan
  pedang terasa responsif; tidak ada jeda, meluncur, atau tersangkut yang
  membuat pemain menyalahkan kontrol.
- Tombol HP besar, sederhana, multi-touch bekerja, tombol aksi kontekstual
  selalu benar konteksnya, dan tidak menutupi jalur penting.
- Kena penjaga, membebaskan tawanan, membuka gerbang, dan mengambil air
  memberi umpan balik visual + bunyi yang memuaskan tetapi tetap tenang.
- Uji terukur VS-CTRL-01..10 lulus; pemain pertama kali tidak perlu
  diajari tombol satu per satu.
- Bukti: rekaman playthrough di HP pemilik + catatan uji kontrol.
  Skor kontrol/game feel harus 3.

## 8. Gerbang G4 — Layl terasa sebagai sahabat

- Layl mengikuti alami, menunggu aman, datang saat dipanggil, dan bereaksi
  kecil yang hidup; tidak terseret, menembus platform, menghalangi, atau
  hilang setelah checkpoint.
- Momen bersama Layl (berangkat, menunggu, kurma, akhir slice) terasa
  hangat; Layl bukan sekadar pengikut atau kendaraan.
- Uji VS-LAYL-01..08 lulus berulang, bukan sekali kebetulan.
- Bukti: rekaman khusus Layl menyusuri slice + penilaian pemilik.
  Skor Layl harus 3.

## 9. Gerbang G5 — Level adil, jelas, dan memuaskan

- Dua jalur melewati penjaga benar-benar ada dan sama-sama memuaskan:
  menyusup tanpa ketahuan, dan melawan langsung dengan pedang ringan.
- Tujuan setiap langkah terbaca dari level/dialog tanpa penjelasan panjang;
  pemain tidak tersesat lebih dari 30 detik.
- Checkpoint dekat, kegagalan adil, kesulitan Tenang/Biasa/Berani terasa
  berbeda nyata.
- Ritme slice 3–5 menit untuk yang tahu jalan: pembuka tenang, bantuan
  pertama menyentuh, ketegangan sumur, pelepasan saat warga mengambil air,
  penutup berangkat. Tidak ada bagian kosong yang terasa diulur.
- Bukti: catatan jalur Agen 2, dua rekaman playthrough (menyusup dan
  melawan), waktu penyelesaian. Skor level minimal 2, target 3.

## 10. Gerbang G6 — Cerita dan dialog menyentuh, adab terjaga

- Amanah Tetua Aka, anak kehausan, tawanan, sumur, dan kurma tersampaikan
  singkat tetapi membekas; dialog tidak menggurui dan tidak bertele-tele.
- Surat ibu tidak dibaca; benih dan lentera dipakai sesuai kunci cerita.
- Tidak ada sosok/wajah Nabi, dialog tidak mengatasnamakan Nabi, materi
  sejarah ditandai fakta/inspirasi/fiksi.
- Musuh pingsan/kabur tanpa darah; penyelamatan terasa lebih penting dari
  pertarungan.
- Bukti: naskah dialog terintegrasi + rekaman playthrough; pemilik menilai
  rasa ceritanya. Skor cerita minimal 2, target 3.

## 11. Gerbang G7 — Audio menyatu dengan adegan

- Tiga mode suara bekerja persis seperti pilihan pemilik: Alam saja,
  Oud/ney + alam, Musik saja; ganti mode mulus dan tersimpan.
- Angin/air memberi rasa oasis; oud/ney lembut dan tidak menutupi dialog;
  langkah/lonceng selaras gerak; SFX aksi (pedang, pingsan, percik,
  gerbang, checkpoint, kurma, dialog) terpicu tepat pada momennya.
- Loop tanpa klik/jeda, tidak ada bunyi mengejutkan, tidak ada suara dobel
  setelah jeda/latar, enak di speaker HP dan earphone.
- Uji VS-SND-01..13 dan VS-ENV-01..13 lulus pada HP pemilik, bukan hanya
  uji file. Bukti dengar awal `preview_soundscape_oasis.mp3` (36 detik,
  tiga mode) boleh dipakai menilai rasa lapisan, tetapi tidak mengganti
  uji dengar dalam permainan di HP.
- Bukti: rekaman layar bersuara pada ketiga mode + catatan uji dengar.
  Skor audio harus 3.

## 12. Gerbang G8 — Performa halus di HP lemah

- Target terukur dokumen acceptance §3 tercapai di HP pemilik: median
  ≥30 FPS, 1% terendah ≥24 FPS, tanpa freeze >500 ms saat bermain, muat
  awal ≤5 detik, checkpoint ≤3 detik.
- Tiga playthrough berturut-turut dan sesi 15 menit tanpa crash, suara
  hilang, atau keadaan rusak; panas/baterai dicatat.
- Kekayaan visual/animasi/audio tidak dibayar dengan penurunan performa di
  bawah target; bila harus memilih, koordinator mencatat pengorbanan apa
  yang diambil dan pemilik menyetujuinya.
- Bukti: angka FPS/frame time, model HP + versi Android, versi APK yang
  diukur. Skor performa minimal 2, target 3.

## 13. Gerbang G9 — APK terbukti, bukan diklaim

- Tangga bukti APK di `godot-android-build-route.md` §9 naik sampai
  tingkat tertinggi: run Actions hijau, artifact + SHA-256 terverifikasi,
  tanda tangan valid, APK yang sama terpasang dan dimainkan di HP pemilik.
- Tidak ada keystore/rahasia di repo publik; langkah manual pemilik
  sekecil mungkin dan tertulis jelas.
- Klaim laporan tidak melebihi tingkat bukti yang benar-benar dicapai.
- Bukti: link run, nama/ukuran/SHA-256 artifact, catatan pasang + main.

## 14. Gerbang G10 — Pemilik memainkan dan merasakan

Gerbang terakhir dan tertinggi. Pemilik memainkan slice dari awal sampai
akhir di HP-nya sendiri, tanpa dibantu, lalu menjawab dengan kata-katanya
sendiri:

- Apakah ini terasa seperti Journey of Light dari referensinya?
- Apakah rasanya tenang dan menyentuh?
- Apakah Layl terasa sebagai sahabat?
- Apakah kontrolnya enak dan tujuannya jelas?
- Apakah ingin melanjutkan perjalanan?

Bila pemilik menjawab belum pada salah satu yang inti, integrasi **belum
lulus** walau semua angka hijau. Bagian terlemah menurut pemilik menjadi
tugas poles berikutnya, bukan bahan perdebatan.

## 15. Lembar pengesahan integrasi

Diisi koordinator bersama pemilik saat bukti terkumpul. Kosong berarti
belum lulus.

| Gerbang | Skor 0–3 | Bukti (link/file/tanggal) | Penilai | Lulus? |
|---|---|---|---|---|
| G0 Tanpa placeholder |  |  |  |  |
| G1 Visual |  |  |  |  |
| G2 Animasi |  |  |  |  |
| G2B Environment hidup + audio selaras |  |  |  |  |
| G3 Game feel/kontrol |  |  |  |  |
| G4 Layl |  |  |  |  |
| G5 Level |  |  |  |  |
| G6 Cerita/dialog |  |  |  |  |
| G7 Audio |  |  |  |  |
| G8 Performa HP lemah |  |  |  |  |
| G9 APK terbukti |  |  |  |  |
| G10 Pemilik memainkan |  |  |  |  |

Kesimpulan integrasi hanya boleh ditulis **LULUS** bila semua baris terisi,
tidak ada skor di bawah 2, aspek inti berskor 3, dan tidak ada bug P0/P1
terbuka.

## 16. Status jujur saat dokumen ini ditulis

- Audio Agen 5 sudah dipoles, termasuk lapisan environment daun, burung,
  api, dan pasar, dan lulus uji file; belum lulus uji dengar HP dan SFX
  serta lapisan environment belum tentu terpicu/mengikuti jarak di
  gameplay. G2B dan G7 belum lulus.
- Visual v3 dan fondasi gameplay dilaporkan agen lain sudah maju, tetapi
  Agen 5 belum mengujinya sebagai APK di HP pemilik. G1–G6 dan G8 belum
  dapat dinyatakan lulus dari folder QA.
- Belum ada preset ekspor, workflow, run Actions, atau APK. G9 belum
  lulus dan tidak ada klaim APK berhasil.
- Pemilik belum memainkan slice terintegrasi di HP. G10 belum lulus.
- Kesimpulan saat ini: **integrasi belum lulus standar maksimal.** Itu
  bukan kegagalan tim; itu patokan agar kata “lulus” nanti berarti.
