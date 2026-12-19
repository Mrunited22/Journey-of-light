# Mission 1 — Catatan Level Oasis Journey

Status: layout vertical slice Gelombang 1, mengikuti kontrak JSON v1,
sudah diaudit dan dipoles terhadap standar pemilik "maksimal semuanya"
pada 2026-12-19 WITA. Lebar dunia 3200 piksel (5 layar pada viewport
dasar 640×360), tanah utama di y=320. Entitas yang berdiri di tanah
memakai y=288, di atap y=256 memakai y=224, di aqueduct y=176 memakai
y=144, dan di aqueduct y=272 memakai y=240, mengikuti pola contoh
koordinat pada kontrak.

## Alur 3–5 menit

1. **Fajar dan amanah (x 0–320).** Hamza spawn di x=48, Layl di x=112,
   Tetua Aka di x=256. Komposisi layar pertama: Hamza dan Layl di kiri,
   Tetua Aka di tengah, atap pasar terlihat di kanan sebagai undangan
   bergerak. Trigger `intro_oasis` (x 176–304) memutar `m1_intro` saat
   Hamza mendekati Tetua Aka.
2. **Tutorial tanpa teks panjang (x 320–704).** Tangga pendek di x=384
   naik ke atap tenda pasar y=256; perbekalan di x=480 adalah hadiah
   sekaligus penanda jalur yang mengajarkan panjat → jalan di atap →
   lompat turun tanpa satu pun kotak tutorial. Sumber air pertama
   `water_1` di x=672, sebelum bertemu anak kecil, supaya urutan
   ambil air → beri air terbaca tanpa bolak-balik jauh.
3. **Anak kecil (x 704–992).** Anak kecil di x=832, trigger
   `child_thirsty` (x 768–896) memutar `m1_child`. Warga pasar di x=928
   memberi rasa oasis yang hidup. Dialog `m1_child_helped` sengaja tidak
   dijadikan trigger zona; gameplay memutarnya setelah aksi memberi air
   selesai, supaya tidak muncul sebelum anak dibantu.
4. **Titik aman Layl dan checkpoint (x 992–1216).** `checkpoint_1` di
   x=992, lalu `camel_wait` di x=1088: tempat teduh aman sebelum pos
   penjaga. Perbekalan di x=1152 tepat di kaki tangga jalur menyusup
   berfungsi ganda: pemulihan sebelum area penjaga dan penanda visual
   titik keputusan menyusup atau melawan. Dari sini Hamza lanjut
   sendiri; Layl menunggu dan tidak masuk area patroli.
5. **Area penjaga (x 1216–2144).** Dua penjaga berpatroli di tanah:
   `guard_1` x 1312–1504 dan `guard_2` x 1664–1856, dengan kantong aman
   160 piksel di antara kedua patroli sebagai napas. Tawanan di x=2016,
   di belakang patroli, dengan trigger `captive_found` (x 1920–2048)
   memutar `m1_captive`. `checkpoint_2` di x=2144, sesudah tawanan dan
   sebelum gerbang, supaya kegagalan di gerbang tidak mengulang area
   penjaga dari awal.
6. **Gerbang, sumur, dan perayaan warga (x 2144–2720).** `well_gate`
   terkunci di x=2240. Di baliknya ada air sumur `well_water` di x=2400
   di bawah lengkung aqueduct rendah y=272, warga yang berdiri di atas
   aqueduct (x=2464) dan warga lain di tanah (x=2528, x=2656), jadi
   perayaan terbaca berlapis, bukan dua orang berdiri sejajar. Trigger
   `well_opened` (x 2304–2400) berada di balik gerbang dan berhenti
   tepat di sumber air, jadi `m1_well_open` hanya terpicu setelah
   gerbang terbuka dan tidak menimpa interaksi mengambil air.
7. **Keberangkatan yang tenang (x 2720–3200).** Tanpa platforming lagi
   setelah klimaks: warga perpisahan di x=2784, `camel_rest_exit` di
   x=2880 sebagai titik temu kembali dengan Layl, perbekalan kurma di
   x=2976, lalu goal keluar di x=3072. Hamza berjalan bersama Layl
   sekitar 192 piksel terakhir, bukan berpisah sampai garis akhir.
   Goal mensyaratkan `captive_freed` dan `well_open`, jadi pemain tidak
   bisa melewati misi tanpa membebaskan tawanan dan membuka sumur.

## Dua jalur melewati penjaga

- **Jalur menyusup (atas).** Dari samping Layl, Hamza memanjat tangga di
  x=1120 ke atap y=192, berjalan di atas pos penjaga, melompat celah
  64 piksel ke aqueduct y=176 (perbekalan di x=1600 menandai jalur ini
  dan memberi hadiah di tengah), melompat lagi ke atap y=192, lalu turun
  tangga di x=2080 tepat di belakang patroli, dekat tawanan. Jalur ini
  tidak memaksa pertarungan; risikonya adalah timing saat mulai
  memanjat dan saat turun.
- **Jalur melawan (bawah).** Hamza tetap di tanah mengikuti jalur utama,
  menghadapi `guard_1` lalu `guard_2` dengan pedang ringan. Musuh
  pingsan atau kabur, tanpa darah, sesuai nada aksi terkunci. Jalur ini
  lebih langsung dan tidak menuntut lompatan antar-atap, tetapi pemain
  harus melewati dua patroli.

Kedua jalur bertemu di tawanan (x=2016) dan sama-sama lanjut ke gerbang
sumur, jadi pilihan cara bermain tidak mengubah urutan cerita.

Keadilan awal area: `guard_1` mulai di x=1408 menghadap ke timur
(membelakangi pemain yang datang dari barat), memberi jendela pertama
untuk mengamati dan memilih jalur tanpa langsung ketahuan. `guard_2`
mulai di x=1792 menghadap ke barat (ke arah pemain), jadi penjaga kedua
terasa lebih waspada dan menuntut timing atau keberanian melawan.
Kaki tangga menyusup di x=1120 berjarak 192 piksel dari titik patroli
terdekat (x=1312), dan titik turun x=2080 berjarak 224 piksel dari
patroli terjauh (x=1856).

## Checkpoint dan titik aman

- `checkpoint_1` (x=992): sebelum area penjaga; kegagalan di pos penjaga
  mengulang dari titik aman Layl, bukan dari awal oasis.
- `checkpoint_2` (x=2144): sesudah tawanan, sebelum gerbang sumur.
- `camel_wait` (x=1088): Layl menunggu di luar jangkauan patroli
  (patroli terdekat mulai x=1312) dan di tanah datar, jadi Layl tidak
  perlu memanjat atau melompat celah. Tangga menyusup tepat di
  sampingnya, seolah Layl mengantar Hamza sampai titik berangkat.
- `camel_rest_exit` (x=2880): titik temu kembali sebelum goal, supaya
  Hamza dan Layl berangkat bersama sesuai alur vertical slice.

## Audit standar maksimal — titik terlemah yang ditemukan dan diperbaiki

Audit kritis terhadap layout versi pertama menemukan titik-titik berikut;
semuanya sudah diperbaiki di data, bukan hanya dicatat:

1. **Atap keberangkatan tidak bisa dicapai.** Atap terakhir y=256 tidak
   punya tangga dan menuntut lompat 64 piksel ke atas yang belum
   terbukti bisa; platform yang tidak terjangkau terasa seperti bug.
   Atap itu dihapus, perbekalannya dipindah ke tanah, dan
   keberangkatan menjadi jalan tenang bersama Layl tanpa platforming
   setelah klimaks.
2. **Dialog tawanan bisa muncul saat Hamza masih di tangga.** Trigger
   lama (x 1952–2080) menyentuh tangga turun x=2080. Trigger dipersempit
   ke x 1920–2048, jadi dialog muncul saat Hamza sudah di tanah
   mendekati tawanan dari jalur mana pun.
3. **Kaki tangga menyusup terlalu dekat patroli.** Tangga dipindah dari
   x=1184 ke x=1120 dan atapnya diperpanjang ke barat; jarak ke patroli
   terdekat naik dari 128 menjadi 192 piksel, dan tangga kini tepat di
   samping titik aman Layl.
4. **Penjaga pertama langsung menghadap pemain.** `guard_1` kini mulai
   membelakangi pemain agar pilihan menyusup/melawan terasa dipilih,
   bukan dipaksakan oleh ketahuan di detik pertama; `guard_2` menghadap
   pemain agar tantangan naik bertahap.
5. **Perayaan warga terlalu sepi dan sejajar.** Warga sumur ditambah
   menjadi tiga plus satu warga perpisahan, satu di antaranya berdiri di
   atas aqueduct rendah, dan aqueduct sumur diturunkan ke y=272 supaya
   menjadi undakan yang masuk akal, bukan platform melayang.
6. **Trigger sumur menimpa interaksi air.** Trigger dipersempit dari
   x 2304–2464 menjadi x 2304–2400, berhenti tepat di sumber air.
7. **Jalur menyusup tidak punya penanda di tengah.** Perbekalan ditambah
   di aqueduct x=1600 sebagai penanda jalur sekaligus hadiah; total
   perbekalan menjadi empat dan perlu dituning Agen 5 agar jalur
   melawan tidak terasa terlalu mudah.
8. **Komposisi fajar terlalu menumpuk di kiri.** Spawn Hamza/Layl/Tetua
   Aka digeser menyebar (48/112/256) agar layar pertama terbaca sebagai
   adegan, bukan tiga tokoh berdesakan.
9. **Layl baru bertemu lagi 96 piksel sebelum goal.** Titik temu
   dipindah ke x=2880, memberi jalan bersama sekitar 192 piksel sebagai
   penutup emosional misi.

Pacing sesudah poles: tidak ada bentang kosong lebih dari sekitar
256 piksel tanpa kejadian, tokoh, atau keputusan; zona terpanjang yang
sengaja tegang adalah area penjaga, dan sesudah klimaks sumur tempo
melambat menjadi perayaan dan keberangkatan. Durasi nyata 3–5 menit
tetap harus diukur dari kecepatan jalan Hamza di HP.

## Risiko dan hal yang belum terbukti

- **Jarak lompat.** Celah antar-atap jalur menyusup selebar 64 piksel
  (2 tile) dan naik 16 piksel ke aqueduct. Ini asumsi; harus dibuktikan
  dengan gerak Hamza asli. Bila lompatan terasa berat, perlebar atap
  atau tambahkan papan jembatan, bukan memaksa pemain.
- **Garis pandang penjaga.** Kontrak v1 belum punya bidang jarak pandang
  atau titik sembunyi, jadi apakah atap benar-benar aman dari pandangan
  penjaga bergantung pada AI Agen 3. Jarak kaki tangga dan titik turun
  sudah diperlonggar, tetapi keadilan akhirnya hanya terbukti saat
  dimainkan.
- **Keselarasan platform dengan latar lukisan.** Atap x 352–544,
  atap x 1120–1472, aqueduct x 1536–1792, atap x 1856–2112, dan
  aqueduct sumur x 2336–2528 harus ditopang bangunan/tenda/saluran air
  pada lapisan latar Agen 4. Bila latar digambar bebas tanpa mengacu
  koordinat ini, platform akan terlihat melayang. Ini kebutuhan
  koordinasi terpenting dari sisi level: latar mengikuti geometri
  layout, atau layout disesuaikan ulang ke latar final sebelum integrasi.
- **Suara Tetua Aka di dialog sumur.** `m1_well_open` memuat baris Tetua
  Aka, tetapi Tetua Aka berada di x=256, jauh dari sumur. Level tidak
  menggandakan tokohnya agar tidak ada dua Tetua Aka saat pemain
  kembali ke barat; koordinator perlu memutuskan apakah baris itu
  diganti warga, atau Tetua Aka memang datang menyusul secara cerita.
- **Perilaku Layl.** Data level hanya memberi titik istirahat. Cara Layl
  berhenti di `camel_wait`, bereaksi saat dipanggil, dan bertemu lagi
  di `camel_rest_exit` adalah perilaku gameplay yang belum terbukti di
  HP pemilik.
- **Gerbang dan keadaan cerita.** Layout menaruh gerbang terkunci dan
  goal mensyaratkan `captive_freed` + `well_open`, tetapi urutan aksi
  membebaskan tawanan lalu membuka gerbang, serta collision gerbang,
  harus dibuktikan di gameplay.
- **Simulasi ulang.** Koordinat berubah dari versi pertama yang sudah
  disimulasikan Agen 3; simulasi alur penuh perlu dijalankan ulang
  terhadap data hasil poles ini sebelum dinyatakan lulus.
- **Durasi dan keterbacaan visual.** Lebar 3200 piksel ditargetkan
  3–5 menit termasuk dialog, tetapi durasi nyata bergantung pada
  kecepatan jalan Hamza dan belum diukur di HP. Atap dan aqueduct harus
  terbaca jelas sebagai pijakan side-view di atas latar oasis.

## Cara memeriksa

- Validasi JSON: `python3 -m json.tool game/data/levels/mission_1_layout.json`
- Periksa manual: spawn Hamza/Layl, Tetua Aka, air sebelum anak kecil,
  checkpoint sebelum penjaga, dua jalur (atap dan tanah) menuju tawanan,
  gerbang sebelum sumur, perayaan warga, titik temu Layl, dan goal
  dengan `requires` `["captive_freed", "well_open"]`.
