# Project Brief: Journey of Light / Petualangan di Zaman Para Nabi

Status: rencana dulu, diskusi dulu. Belum build, belum repo, belum tim dijalankan.
Dicatat: 2026-12-19 WITA dari brief pengguna di chat Bigplan Dream Game.

## Konsep utama
- Game Android 2D side-scrolling action-adventure/platformer bertema petualangan sejarah Islam dan edukasi Ramadhan.
- Adaptasi rasa visual/mekanik arcade seperti Metal Slug, tanpa menyalin asetnya.
- Visual 16-bit Neo Geo arcade pixel art, warna hangat, parallax background berlapis, pencahayaan atmosferik.
- Adab: sosok fisik/wajah para Nabi tidak digambarkan. Pemain mengendalikan pengembara muda fiktif bersorban, ditemani unta pembawa perbekalan, berinteraksi dengan masyarakat lokal, menjalankan misi sosial/penyelamatan, dan menyerap hikmah/sejarah peradaban Islam.

## Gameplay dan cerita
- Setiap misi/chapter berupa peta panjang sekitar 6.000-10.000 piksel ke kanan, latar bertransisi halus.
- Mekanik inti: berjalan, melompat, memanjat, stealth melewati patroli penjaga, membebaskan tawanan/warga tertindas, mengumpulkan air/perbekalan dan skor, menunggang unta/kuda.
- Cerita panjang per babak/misi melalui cutscene dialog awal/akhir dan scroll/radio chatter pada titik pemicu di peta.

## Contoh misi
1. Mission 1, Oasis Journey: kota oasis saat senja keemasan, pasar tenda kain, pohon kurma, bangunan bata batu pasir, interaksi warga.
2. Mission 2, Canyon Passage: ngarai malam, jembatan kayu, gua berlentera, langit berbintang dan bulan sabit.
3. Mission 3, Valley of Life: lembah hijau, sungai, kincir air kuno, saluran air batu, lalu ngarai air terjun dan jembatan gantung.

## Teknis
- Godot Engine 4.x, GDScript, pendekatan data-driven: kode membaca data level dan dialog dari JSON.
- Target build APK Android melalui GitHub Actions. Rute ini belum dibuktikan untuk proyek Godot ini; perlu preflight export template, Android SDK/JDK, keystore, workflow, akses repo, dan cara pengiriman APK sebelum dijanjikan.

## Tim 5 agen
1. Game Director & Narrative Designer: MASTER_SPEC.md, cerita Misi 1 sampai tamat, katalog entitas/item, standar nama aset, kontrak JSON. Pengguna sebelumnya menunjuk asisten ini sebagai koordinator, jadi peran ini perlu digabung dengan koordinator atau dibuat terpisah secara sadar.
2. Level & Mission Architect: mission_X_layout.json berisi platform, jembatan, rintangan, penjaga, tawanan, dan story triggers.
3. Gameplay & Combat Programmer: GDScript modular, kontrol sentuh Android, AI penjaga/rintangan, pembaca JSON, dialog, save/load.
4. Pixel Art & Animation Director: prompt konsisten, sprite sheet pengembara/unta/warga/penjaga/efek, parallax, skrip pemotong/pembersih latar.
5. QA Tester, Audio & Integrator: integrasi repo, SFX retro, musik Timur Tengah, auto-build APK GitHub Actions bebas error.

## Referensi visual dari pengguna
Empat gambar unik diterima 2026-12-19 WITA (Mission 1 dan 2 masing-masing terkirim dua kali) dan disimpan di `references/`:
- `mission-1-oasis-journey.jpg`: kota oasis senja, pasar, kurma, bangunan pasir, unta duduk, HUD WATER/SCORE/CREDIT.
- `mission-2-canyon-passage.jpg`: ngarai malam berbintang dan bulan sabit, jembatan kayu, gua berlentera, unta mengikuti.
- `mission-3-valley-of-life.jpg`: lembah hijau, sungai, kincir air, pasar, jembatan batu.
- `mission-3-broken-bridge.jpg`: jembatan gantung rusak di atas sungai deras, karakter melompat, unta menunggu.

Penilaian awal: arah visualnya konsisten dan kuat sebagai key art/mockup, terutama karakter pengembara + unta, palet hangat, dan perubahan suasana tiap misi. Gambar-gambar ini belum menjadi aset game siap pakai: latar, platform, karakter, unta, properti, dan HUD masih menyatu; perspektifnya lebih dalam/tilted daripada platformer side-view murni, sehingga jalur jalan dan collision belum terbaca jelas. Untuk produksi, gaya ini perlu diterjemahkan menjadi lapisan parallax terpisah, tileset/platform side-view yang tegas, sprite karakter/unta dengan ukuran dan frame konsisten, serta HUD Android yang lebih ringkas. Elemen CREDIT arcade dapat dipertahankan sebagai rasa retro atau diganti nyawa/checkpoint yang lebih ramah mobile.

## Catatan diskusi awal
- Mulai dari vertical slice Mission 1 pendek untuk membuktikan gerak, kontrol sentuh, parallax, dialog, rescue, dan build APK sebelum membuat peta 6.000-10.000 piksel.
- Tentukan nada aksi: non-kekerasan/stealth-penyelamatan, aksi pedang ringan, atau tembak-tembakan arcade. Brief menyebut combat tetapi mekanik utamanya penyelamatan dan stealth.
- Jaga akurasi sejarah: bedakan fakta, inspirasi, dan fiksi; hindari mencampur zaman tanpa penjelasan dan hindari dialog yang mengatasnamakan Nabi.
- Konsistensi pixel art dan sprite sheet adalah risiko produksi terbesar; tetapkan resolusi, palet, ukuran karakter, dan jumlah frame sejak awal.
