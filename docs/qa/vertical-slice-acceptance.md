# Kriteria Lulus Vertical Slice Mission 1 — Journey of Light

Penulis: Agen 5 (QA Tester, Audio & Integrator), Gelombang 1, 2026-12-19 WITA.
Acuan: `TUGAS.md` (AKTIF), `docs/BRIEFING_CERITA.md`,
`docs/VERTICAL_SLICE.md`, `docs/MASTER_SPEC.md`.

Dokumen ini adalah **alat ukur**, bukan laporan hasil uji. Slice belum
dinyatakan lulus oleh dokumen ini. Setiap kriteria di bawah harus dibuktikan
pada APK yang benar-benar terpasang dan dimainkan di HP pemilik, bukan hanya
di editor atau emulator.

Standar pemilik adalah **maksimal semuanya**: bukan hanya bebas bug
teknis, tetapi visual, animasi, game feel, Layl, level, cerita, audio, dan
performa semuanya harus terasa hidup. Gerbang pengesahannya ada di
`docs/qa/gerbang-kualitas-maksimal.md`; §13 dokumen ini merinci uji
kualitasnya.

## 1. Gerbang lulus (semua harus terpenuhi)

Slice lulus hanya jika **semuanya** benar:

1. Pemilik dapat memainkan slice dari awal sampai akhir di HP-nya sendiri
   tanpa bantuan penjelasan lisan, dalam satu sesi, tanpa tersangkut.
2. Alur 8 langkah di `docs/VERTICAL_SLICE.md` selesai berurutan: amanah dari
   Tetua Aka → belajar gerak + panggil Layl → ambil air → beri air ke anak
   kecil → tahu soal penjaga/sumur/tawanan → lewati penjaga (menyusup **atau**
   melawan) → bebaskan tawanan + buka gerbang sumur → warga mengambil air,
   anak memberi kurma, Hamza dan Layl berangkat.
3. Kedua jalur melewati penjaga terbukti bisa diselesaikan: jalur menyusup
   tanpa ketahuan, dan jalur melawan langsung dengan pedang ringan.
4. Tidak ada bug **P0** atau **P1** yang terbuka (definisi di §10).
5. Target performa HP lemah di §3 tercapai pada HP pemilik.
6. APK berasal dari run GitHub Actions yang hijau, file hasilnya
   terverifikasi (ukuran + SHA-256 dicatat), terpasang, dan dimainkan.
   Lihat `docs/qa/godot-android-build-route.md`.
7. Pemilik menyatakan rasanya tenang/menyentuh dan Layl terasa sebagai
   sahabat. Ini penilaian pemilik, bukan angka; dicatat apa adanya.
   Jika pemilik bilang belum terasa, slice belum lulus walau semua angka
   hijau.
8. Semua gerbang kualitas maksimal G0–G10 termasuk G2B environment hidup
   lulus dengan skor dan bukti
   tercatat; tidak ada placeholder yang terlihat/terdengar pemain.

Di luar gerbang ini: Mission 2/3, peta panjang, menunggang kuda, toko,
skor arcade, rilis publik/Play Store. Menemukan kekurangan fitur di luar
cakupan slice bukan kegagalan slice.

## 2. Bukti yang wajib dicatat setiap sesi uji

Tanpa catatan ini, hasil uji dianggap belum terbukti:

- Tanggal, nama penguji, dan versi APK (version name/code + SHA-256 file).
- Link run GitHub Actions yang menghasilkan APK itu.
- Perangkat: model HP, versi Android, RAM, sisa penyimpanan, arsitektur CPU
  bila diketahui, mode hemat baterai nyala/mati, baterai awal–akhir.
- Tingkat kesulitan dan mode suara yang dipakai.
- Rekaman layar satu playthrough penuh tanpa potong, atau catatan waktu per
  langkah alur bila rekaman tidak memungkinkan.
- Daftar bug dengan format §11, termasuk yang sudah diperbaiki dan diuji
  ulang (tulis versi APK tempat perbaikan terbukti).

## 3. Target performa HP lemah

Diukur pada HP pemilik sebagai perangkat acuan pertama. Jika nanti ada HP
kedua yang lebih lemah, target yang sama berlaku di sana sebelum misi
diperpanjang.

| Ukuran | Target lulus | Cara mengukur |
|---|---|---|
| Frame rate saat bermain | Median ≥ 30 FPS; 1% terendah ≥ 24 FPS | Overlay FPS/debug atau rekaman + hitung frame; ukur di area tersibuk (pasar/sumur + penjaga + Layl) |
| Frame time | p95 ≤ 33 ms | Statistik frame Godot/debug selama playthrough |
| Freeze | Tidak ada freeze > 500 ms selama bermain; tidak ada freeze > 1 detik di mana pun termasuk transisi dialog | Rekaman layar + catatan waktu |
| Waktu muat awal | Dari tap ikon sampai layar pertama bisa disentuh ≤ 5 detik (cold start, aplikasi belum di memori) | Stopwatch, 3 kali, ambil median |
| Muat ulang checkpoint | Dari gagal sampai bisa bergerak lagi ≤ 3 detik | Stopwatch, 3 kali |
| Respons tombol | Umpan balik visual tombol ≤ 100 ms setelah sentuhan | Rekaman layar slow-motion atau uji rasa + tidak ada keluhan "tombol telat" |
| Memori | Tidak ada crash/restart karena memori selama 15 menit bermain; pemakaian RAM dicatat (target awal ≤ 400 MB, ditinjau setelah angka nyata pertama) | Pengaturan Android / profiler Godot |
| Panas & baterai | 15 menit bermain tidak membuat HP panas mengganggu atau baterai turun > 10% | Catatan penguji |
| Ukuran APK | Dicatat; target awal ≤ 80 MB agar ramah HP dan kuota pemilik | Ukuran file artifact |
| Sesi panjang | 3 playthrough berturut-turut tanpa crash, tanpa suara hilang, tanpa Layl/penjaga rusak | Uji ketahanan §9 |

Catatan jujur: angka RAM dan ukuran APK adalah target awal QA, bukan janji.
Jika build pertama melewatinya, yang diubah adalah targetnya secara sadar
oleh koordinator setelah melihat angka nyata — bukan diam-diam dianggap
lulus.

## 4. Uji alur cerita dan tujuan

| ID | Uji | Lulus bila |
|---|---|---|
| VS-ALUR-01 | Playthrough pertama tanpa panduan | Penguji menyelesaikan 8 langkah alur; total waktu 3–8 menit (target rasa 3–5 menit untuk yang sudah tahu jalannya) |
| VS-ALUR-02 | Kejelasan tujuan | Di setiap langkah, penguji dapat menyebut tujuan berikutnya tanpa menebak lebih dari 30 detik |
| VS-ALUR-03 | Urutan terkunci | Pemain tidak bisa membuka gerbang sumur sebelum tawanan bebas, dan tidak bisa melewati pemicu cerita wajib dengan melompat/berlari |
| VS-ALUR-04 | Amanah tidak dibaca | Tidak ada UI/dialog yang membuka isi surat ibu; surat dan benih hanya disebut sebagai amanah |
| VS-ALUR-05 | Adab | Tidak ada sosok/wajah Nabi; dialog tidak mengatasnamakan Nabi; materi sejarah (bila muncul di catatan akhir misi) ditandai fakta/inspirasi/fiksi |
| VS-ALUR-06 | Nada aksi | Musuh hanya pingsan atau kabur; tidak ada darah, tidak ada animasi kematian |
| VS-ALUR-07 | Catatan akhir misi | Catatan singkat setelah misi bisa dibaca **dan** dilewati; melewatinya tidak mengunci hadiah/progres |
| VS-ALUR-08 | Ulang dari awal | Memulai slice baru setelah tamat mengembalikan semua keadaan (air, tawanan, gerbang, penjaga, checkpoint) ke awal |

## 5. Uji kontrol

| ID | Uji | Lulus bila |
|---|---|---|
| VS-CTRL-01 | Jalan kiri/kanan | Hamza bergerak halus, berhenti tanpa meluncur berlebihan, berbalik arah tanpa jeda terasa |
| VS-CTRL-02 | Lompat | Lompat dan mendarat tepat di platform/jembatan slice; 10 kali lompat berurutan di titik tersulit, minimal 9 berhasil tanpa jatuh karena kontrol |
| VS-CTRL-03 | Panjat pendek | Naik dan turun panjatan berhasil dari kedua arah; tidak tersangkut di puncak/dasar |
| VS-CTRL-04 | Ukuran tombol | Semua tombol sentuh ≥ 64 dp sisi terpendeknya, jarak antar tombol cukup agar tidak salah tekan; diuji dengan jempol, bukan mouse |
| VS-CTRL-05 | Tombol tidak menutupi jalur | Tombol tidak menutupi Hamza, Layl, penjaga, tawanan, atau tepi platform yang sedang dituju, pada rasio layar HP pemilik |
| VS-CTRL-06 | Tombol aksi kontekstual | Label/ikon berubah benar: bicara → ambil air → beri air → bebaskan → buka gerbang → pedang; tidak pernah menampilkan aksi yang salah konteks |
| VS-CTRL-07 | Sentuh bersamaan | Jalan + lompat, dan jalan + aksi, bekerja bersamaan (multi-touch); melepas satu jari tidak membatalkan yang lain |
| VS-CTRL-08 | Tekan di luar tombol | Menyentuh area kosong tidak memicu aksi apa pun |
| VS-CTRL-09 | Jeda aplikasi | Tombol Home lalu kembali: permainan lanjut dari keadaan yang sama, tidak ada dialog/checkpoint yang terlewat atau terulang |
| VS-CTRL-10 | Gangguan | Notifikasi/panggilan masuk saat bermain tidak merusak keadaan; setelah kembali, kontrol dan suara normal |

## 6. Uji Layl

Layl adalah gerbang rasa, bukan sekadar pengikut. Semua uji diulang minimal
3 kali; kegagalan sekali yang dapat diulang adalah bug, bukan "kebetulan".

| ID | Uji | Lulus bila |
|---|---|---|
| VS-LAYL-01 | Mengikuti | Layl mengikuti Hamza di tanah datar dengan jarak wajar; tidak menempel, tidak tertinggal lebih dari satu layar |
| VS-LAYL-02 | Platform & panjatan | Layl tidak menembus platform, tidak ikut memanjat secara mustahil, tidak jatuh ke jurang |
| VS-LAYL-03 | Menunggu di tempat aman | Saat Hamza masuk area penjaga, Layl berhenti di titik aman yang ditentukan level dan tetap di sana |
| VS-LAYL-04 | Dipanggil | Tombol/aksi panggil membuat Layl bereaksi (gerakan/suara lonceng) ≤ 1 detik, lalu mendekat atau menunggu sesuai keadaan |
| VS-LAYL-05 | Tidak tersangkut | Dalam 10 kali perjalanan menyusuri seluruh slice, Layl tidak pernah tersangkut > 3 detik; bila ada pemulihan otomatis, ia tidak terlihat teleport di depan pemain |
| VS-LAYL-06 | Tidak menghalangi | Layl tidak menghalangi jalur, tombol, dialog, atau pandangan ke penjaga/tawanan |
| VS-LAYL-07 | Reaksi kecil | Minimal ada reaksi hidup saat dipanggil dan saat momen anak kecil/kurma; tidak berlebihan sampai merusak rasa tenang |
| VS-LAYL-08 | Setelah checkpoint | Muat ulang checkpoint mengembalikan Layl ke posisi yang masuk akal di dekat Hamza/titik aman, bukan hilang atau di dalam tembok |

## 7. Uji penjaga, menyusup, dan pedang ringan

| ID | Uji | Lulus bila |
|---|---|---|
| VS-JAGA-01 | Patroli | Penjaga berpatroli pada jalurnya, berbalik di titik yang benar, tidak menembus platform |
| VS-JAGA-02 | Penglihatan | Penjaga hanya mendeteksi Hamza di arah hadap dan jarak pandang yang wajar; ada tanda visual/suara sebelum ia menyerang, bukan serangan seketika tanpa peringatan |
| VS-JAGA-03 | Jalur menyusup | Slice dapat diselesaikan tanpa ketahuan sama sekali memakai jalur menyusup/pengalihan yang dirancang Agen 2 |
| VS-JAGA-04 | Ketahuan lalu kabur | Setelah ketahuan, pemain dapat kabur dan penjaga kembali ke patroli dalam waktu wajar (dicatat, target ≤ 10 detik setelah kehilangan jejak) |
| VS-JAGA-05 | Jalur melawan | Slice dapat diselesaikan dengan melawan langsung; pedang ringan mengenai penjaga dalam jangkauan yang terbaca, dengan jeda antar ayunan yang adil |
| VS-JAGA-06 | Musuh kalah | Penjaga pingsan atau kabur, tanpa darah; penjaga yang sudah kalah tidak bangun lagi menghalangi tujuan yang sudah selesai |
| VS-JAGA-07 | Hamza kena | Hamza menerima akibat yang jelas (mundur/hati berkurang) dengan jeda kebal singkat; tidak ada kematian seketika dari satu sentuhan biasa |
| VS-JAGA-08 | Kesulitan | Perjalanan Tenang / Biasa / Berani terasa berbeda nyata (mis. kecepatan deteksi, jumlah hati, agresivitas) dan pilihan tersimpan setelah aplikasi ditutup |
| VS-JAGA-09 | Layl aman | Penjaga tidak menyerang Layl dan Layl tidak memicu deteksi saat menunggu |

## 8. Uji dialog, checkpoint, dan HUD

### Dialog

| ID | Uji | Lulus bila |
|---|---|---|
| VS-DLG-01 | Pemicu | Setiap dialog wajib muncul tepat sekali pada pemicunya; berjalan bolak-balik di titik pemicu tidak mengulang dialog yang sudah selesai |
| VS-DLG-02 | Lanjut & lewati | Dialog dapat dilanjutkan dengan tombol besar dan dilewati; melewati tidak melewatkan pemberian item/tujuan |
| VS-DLG-03 | Keterbacaan | Teks terbaca di HP pemilik tanpa zoom; tidak ada teks terpotong/keluar kotak pada rasio layar pemilik dan satu rasio lain (mis. 16:9) |
| VS-DLG-04 | Nada | Dialog singkat dan hangat; tidak ada ceramah panjang; nama Hamza, Layl, Tetua Aka konsisten |
| VS-DLG-05 | Gerak saat dialog | Hamza tidak bisa berjalan/terkena penjaga saat dialog wajib berlangsung, kecuali dirancang sebaliknya dan aman |

### Checkpoint dan kegagalan

| ID | Uji | Lulus bila |
|---|---|---|
| VS-CKP-01 | Jarak checkpoint | Checkpoint sebelum area penjaga dan sebelum gerbang; kegagalan tidak memaksa mengulang lebih dari ±1 menit permainan |
| VS-CKP-02 | Keadaan tersimpan | Setelah muat ulang: air, tawanan yang sudah bebas, gerbang, dan dialog selesai tetap sesuai keadaan saat checkpoint |
| VS-CKP-03 | Gagal berulang | Gagal 5 kali berturut-turut di titik yang sama tidak merusak keadaan, suara, atau Layl |
| VS-CKP-04 | Tutup aplikasi | Menutup paksa aplikasi lalu membuka lagi tidak membuat slice tidak bisa dilanjutkan (lanjut dari checkpoint/awal yang jelas) |

### HUD

| ID | Uji | Lulus bila |
|---|---|---|
| VS-HUD-01 | Sangat minimal | Hanya hati dan air, hanya muncul seperlunya lalu memudar; tidak ada CREDIT, tidak ada SCORE |
| VS-HUD-02 | Nilai benar | Hati dan air selalu sesuai keadaan sebenarnya setelah ambil/beri air dan setelah kena penjaga |
| VS-HUD-03 | Tidak menutupi | HUD tidak menutupi wajah Hamza/Layl, dialog, atau tepi platform |
| VS-HUD-04 | Tujuan | Bila ada penunjuk tujuan, ia singkat dan hilang setelah tujuan tercapai; layar tidak dipenuhi teks |

## 9. Uji suara, perangkat, dan ketahanan

### Suara (aset Agen 5, pemetaan di `game/assets/audio/audio_modes.json`)

| ID | Uji | Lulus bila |
|---|---|---|
| VS-SND-01 | Alam saja | Angin, daun, burung, api, pasar, air, langkah, lonceng, SFX aksi; tidak ada oud/ney |
| VS-SND-02 | Oud/ney + alam | Oud dan ney terdengar lembut di atas environment; environment tetap terdengar, musik tidak menutupi dialog |
| VS-SND-03 | Musik saja | Hanya oud/ney (+ SFX aksi seperlunya); tidak ada angin/daun/burung/api/pasar/air |
| VS-SND-04 | Ganti mode | Beralih mode di pengaturan berlaku ≤ 1 detik tanpa restart adegan atau mereset gerak environment, tanpa bunyi letup/klik keras |
| VS-SND-05 | Loop | Angin, daun, burung, api, pasar, air, oud, ney berputar tanpa klik, jeda, atau lonjakan volume yang terdengar selama 2 menit |
| VS-SND-06 | Langkah & lonceng | Langkah pasir selaras dengan gerak Hamza/Layl (tidak berbunyi saat diam); lonceng terdengar saat Layl dipanggil/bergerak, tidak berdering terus-menerus |
| VS-SND-07 | Volume | Tidak ada suara yang mengejutkan keras; dialog tetap jelas; diuji di speaker HP dan earphone |
| VS-SND-08 | Jeda/latar | Suara berhenti saat aplikasi ke latar dan kembali normal saat dibuka lagi; tidak ada suara dobel setelah kembali |
| VS-SND-09 | Pilihan tersimpan | Mode suara pilihan pemain tersimpan setelah aplikasi ditutup dan dibuka lagi |
| VS-SND-10 | SFX aksi | Ayunan pedang, penjaga pingsan, percik air, gerbang sumur, checkpoint lentera, momen kurma, dan dialog lanjut berbunyi tepat pada momennya, selaras animasi, tanpa menumpuk jadi lonjakan volume |
| VS-SND-11 | Rasa menyatu | Pada ketiga mode, suara terasa satu dunia dengan adegan oasis fajar; tidak ada bunyi yang terasa tempelan, menusuk, atau seperti bunyi game lain |
| VS-SND-12 | Selaras gerak & jarak | Desis daun sefase goyangan pohon, letupan api seirama kelap-kelip, kicau saat burung melintas, gumaman saat warga terlihat, air/api/pasar memudar halus mengikuti jarak; tidak ada bunyi muncul/hilang mendadak |
| VS-SND-13 | Soundscape lengkap | Angin daun, burung, api, air, pasar tanpa kata, langkah pasir/batu Hamza, langkah/lonceng/napas Layl, kain angin, gerbang, percik, dialog, checkpoint, dan oud/ney sesuai mode semuanya ada, loop tidak terasa berulang dalam 2 menit, dan dialog tetap jelas di atas soundscape |

### Perangkat dan ketahanan

| ID | Uji | Lulus bila |
|---|---|---|
| VS-DEV-01 | Pasang APK | APK dari artifact terpasang di HP pemilik tanpa error; ikon dan nama "Journey of Light" benar |
| VS-DEV-02 | Pasang ulang/upgrade | APK versi berikutnya terpasang menimpa versi lama tanpa harus menghapus data, selama tanda tangan sama; bila tanda tangan berubah, itu dicatat sebagai perubahan sadar, bukan kejutan |
| VS-DEV-03 | Mode pesawat | Slice dapat dimainkan penuh tanpa internet |
| VS-DEV-04 | Hemat baterai | Dengan mode hemat baterai HP menyala, slice tetap dapat diselesaikan; penurunan FPS dicatat |
| VS-DEV-05 | Penyimpanan sempit | Kegagalan pasang karena penyimpanan penuh dilaporkan apa adanya; tidak dihitung bug game |
| VS-DEV-06 | Rasio layar | Pada rasio layar pemilik dan satu rasio lain, tidak ada tombol/dialog/HUD terpotong; area aman (notch) dihormati |
| VS-DEV-07 | Orientasi | Orientasi terkunci sesuai rancangan; memutar HP tidak merusak tampilan/keadaan |
| VS-DEV-08 | Ketahanan | 3 playthrough berturut-turut + 15 menit sesi tanpa crash (lihat §3) |

## 10. Tingkat keparahan bug

- **P0 — penghalang total:** tidak bisa pasang, crash saat mulai, tersangkut
  tanpa jalan keluar, tujuan tidak bisa diselesaikan, data/keadaan rusak.
  Slice tidak boleh diserahkan sebagai "selesai" dengan P0 terbuka.
- **P1 — merusak rasa inti:** Layl tersangkut/menembus platform, tombol sulit
  ditekan, jalur menyusup atau melawan tidak bisa dilewati, dialog wajib
  hilang/berulang, checkpoint mengulang terlalu jauh, freeze berulang,
  suara hilang/dobel. Harus diperbaiki sebelum misi diperpanjang.
- **P2 — mengganggu tapi bisa lewat:** animasi kasar, volume kurang pas,
  teks kurang rapi, FPS di bawah target di satu titik. Dicatat dan
  dijadwalkan; koordinator memutuskan apakah menahan gerbang.
- **P3 — poles:** keinginan visual/audio kecil. Tidak menahan gerbang.

Aturan Agen 5: bug dilaporkan dengan langkah reproduksi dan bukti; Agen 5
tidak mengubah gameplay/level/aset agen lain untuk memperbaikinya tanpa
tugas tertulis dari koordinator.

## 11. Format laporan bug

```text
ID: BUG-001
Judul: (singkat, apa yang salah)
Keparahan: P0/P1/P2/P3
Versi APK: (version name/code + SHA-256 + link run)
Perangkat: (model, Android, kesulitan, mode suara)
Langkah reproduksi:
  1. ...
  2. ...
  3. ...
Hasil yang terjadi:
Hasil yang diharapkan:
Seberapa sering: (selalu / kadang, berapa dari berapa percobaan)
Bukti: (rekaman/screenshot/log, menit ke-berapa)
Status: terbuka / diperbaiki di versi ... / terverifikasi ulang pada ...
```

## 12. Yang belum terbukti saat dokumen ini diperbarui

- Proyek Godot sudah dibuat Agen 3 (Godot 4.3, GL Compatibility menurut
  `game/project.godot`), tetapi belum ada preset ekspor, workflow, run
  Actions, atau APK; semua uji HP di atas belum ada hasilnya.
- HP acuan pemilik, versi Android, dan arsitekturnya belum dicatat di
  dokumen QA ini; dicatat pada sesi uji pertama.
- Target RAM/ukuran APK adalah tebakan awal yang harus ditinjau setelah
  build pertama.
- Jalur build APK belum terbukti; lihat dokumen build route.

## 13. Uji kualitas maksimal (bukan hanya bebas bug)

Setiap baris dinilai dengan skor 0–3 dan bukti seperti di
`docs/qa/gerbang-kualitas-maksimal.md`. Skor 1 (berfungsi tetapi kasar)
tidak lulus untuk aspek inti.

### Visual dan animasi

| ID | Uji | Lulus bila |
|---|---|---|
| VS-VIS-01 | Mendekati referensi | Perbandingan berdampingan dengan referensi Mission 1 menunjukkan cahaya, warna, pasar, kurma, bangunan, dan kedalaman yang sekeluarga; pemilik mengenalinya sebagai Journey of Light-nya |
| VS-VIS-02 | Hamza | Ramping alami, tidak chibi/anime berlebihan; sorban/wajah/pakaian/ransel terbaca di HP |
| VS-VIS-03 | Layl | Siluet unta, leher, punuk, selimut, muatan, dan pose duduk/berdiri hidup dan terbaca |
| VS-VIS-04 | Keterbacaan jalur | Tanah/platform/panjatan/jurang tegas di tengah latar kaya; pemain tidak salah membaca pijakan |
| VS-VIS-05 | Parallax | Lapisan bergerak halus, tanpa tepi kosong/sobekan/pengulangan mencolok sepanjang slice |
| VS-ANI-01 | Jalan 8 frame | Jalan Hamza dan Layl minimal 8 frame konsisten, tanpa foot sliding terlihat |
| VS-ANI-02 | Gerak lain | Idle, lompat, panjat, pedang, duduk/berdiri Layl menyambung tanpa patah atau berubah bentuk |
| VS-ANI-03 | Dunia hidup | Warga dan latar bergerak kecil secukupnya; adegan tidak membeku, tidak pula ramai mengganggu |

### Environment hidup (gerbang G2B)

| ID | Uji | Lulus bila |
|---|---|---|
| VS-ENV-01 | Pohon kurma | Pelepah bergoyang pelan tidak serempak antar pohon; daun/debu sesekali jatuh; jalur jalan tetap terbaca |
| VS-ENV-02 | Awan dan burung | Awan bergeser sangat pelan sesuai parallax; burung jauh sesekali melintas; langit tidak membeku |
| VS-ENV-03 | Api | Nyala berkelap-kelip acak, cahaya berdenyut halus, percikan naik dan padam; tidak ada kedipan keras |
| VS-ENV-04 | Orang-orang | Warga pasar beraktivitas/bergerak kecil, anak dan tawanan hidup sesuai keadaan; tidak ada patung kerumunan, tidak ada yang menembus Hamza/Layl/platform |
| VS-ENV-05 | Air | Permukaan sumur/saluran berkilau bergerak; percik ambil/beri air; warga kembali mengambil air setelah gerbang terbuka |
| VS-ENV-06 | Kain, debu, bayangan | Tenda/pakaian berkibar kecil, debu muncul pada kontak kaki, bayangan kontak mengikuti gerak |
| VS-ENV-07 | Loop gerak | Menatap satu adegan 2 menit tidak memperlihatkan lompatan loop atau pola pengulangan yang mudah ditebak |
| VS-ENV-08 | Audio daun/burung | Desis daun mengikuti hembusan visual; kicau jarang, jauh, dan selaras burung yang melintas |
| VS-ENV-09 | Audio api/pasar/air | Api hanya menonjol di dekatnya, gumaman pasar tanpa kata dan memudar di area penjaga, air menonjol dekat sumur; semua fade halus mengikuti jarak |
| VS-ENV-10 | Mode suara | Environment terdengar pada Alam saja dan Oud/ney + alam, mati pada Musik saja; ganti mode tidak mereset gerak |
| VS-ENV-11 | Anggaran partikel | Adegan tersibuk: total partikel aktif ≤250 (api ≤80, debu ≤60, daun jatuh ≤40, percik air ≤50, burung ≤6); hitungan dicatat |
| VS-ENV-12 | Frame HP lemah | Dengan semua environment menyala di adegan tersibuk, median ≥30 FPS, 1% terendah ≥24 FPS, tanpa freeze >500 ms di HP pemilik |
| VS-ENV-13 | Kain, napas, permukaan | Kibasan kain sefase kain visual dekat pasar/tenda; napas/lonceng Layl hanya saat Layl dekat dan turun saat dialog; langkah Hamza berganti pasir/batu mengikuti permukaan pijakan |

### Game feel, level, dan cerita

| ID | Uji | Lulus bila |
|---|---|---|
| VS-FEEL-01 | Respons gerak | Jalan/lompat/panjat/pedang terasa seketika dan dapat dipercaya; pemain menyalahkan dirinya, bukan kontrol, saat gagal |
| VS-FEEL-02 | Umpan balik momen | Ambil/beri air, bebaskan tawanan, buka gerbang, checkpoint, dan kurma terasa memuaskan lewat gabungan gerak, visual, dan bunyi |
| VS-LVL-01 | Dua jalur setara | Menyusup dan melawan sama-sama dirancang, adil, dan memuaskan; bukan satu jalur asli dan satu jalur sisa |
| VS-LVL-02 | Ritme | Slice terasa mengalir 3–5 menit: tenang, menyentuh, tegang secukupnya, lega, berangkat; tidak ada bagian kosong diulur |
| VS-CER-01 | Menyentuh | Setelah tamat, pemain dapat menceritakan kembali amanah, anak kehausan, dan kurma tanpa membaca catatan |
| VS-CER-02 | Ingin lanjut | Pemilik menyatakan ingin melanjutkan perjalanan Hamza dan Layl |

### Penilaian akhir

- Skor aspek inti (visual, animasi, kontrol/game feel, Layl, audio, rasa
  keseluruhan) harus 3 dari pemilik; aspek lain minimal 2.
- Bukti minimum: perbandingan referensi, GIF/video animasi, dua rekaman
  playthrough (menyusup dan melawan) bersuara di HP pemilik, angka
  performa, dan lembar pengesahan gerbang terisi.
- Bila satu aspek inti terasa kasar, aspek itu dipoles lebih dulu sebelum
  misi diperpanjang, sesuai standar maksimal pemilik.
