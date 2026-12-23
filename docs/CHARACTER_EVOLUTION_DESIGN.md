# Desain Evolusi Protagonis: Yokai Gabungan (0/10) → Manusia Seutuhnya (10/10)

Dokumen ini menjadi acuan visual resmi **What the Ink Remembers** agar wujud karakter utama selalu sesuai premis cerita: *pahlawan yang terbangun terkurung dalam tubuh yokai gabungan dan memulihkan satu bagian tubuh manusia setiap mengalahkan 1 bos*.

---

## 1. Status Aset Saat Ini

- **Sprite aktif di `assets/art/player/frames/`** saat ini menggambarkan wujud **manusia bertopeng** (dengan 1 lengan Oni).
- Seluruh 16 frame tersebut sudah dicadangkan ke **`assets/art/player/frames_human_final/`** sebagai **referensi wujud akhir manusia (10/10)**.
- Saat kuota *image generator* kembali tersedia, sprite **Wujud Awal Yokai Gabungan (0/10)** akan menggantikan sprite utama di Desa Terbakar agar transformasi terasa nyata sejak menit pertama.

---

## 2. Anatomi Lengkap Wujud Awal — Yokai Gabungan (0/10)

Gaya visual: **Edo-period Japanese ukiyo-e / sumi-e ink-wash painting**, garis tinta kuas halus (bukan pixel art), palet arang-tulang-merah kusam-emas kintsugi di atas kertas washi.

| Urutan | Bagian Tubuh | Bos Asal | Ciri Visual di Wujud Yokai (0/10) | Ciri Visual Setelah Pulih (Mode Pahlawan) |
| --- | --- | --- | --- | --- |
| 1 | **Tangan Kanan** (`right_arm`) | `boss_01_oni` (Oni) | Lengan besar berotot hitam-arang, urat bara merah menyala, cakar tajam panjang | Lengan manusia ramping dengan garis retak **kintsugi emas** |
| 2 | **Kaki Kanan** (`right_leg`) | `boss_02_kappa` (Kappa) | Kaki bersisik hijau-lumpur gelap, jari kaki berselaput air, sendi reptil | Kaki manusia berpakaian hakama & sandal waraji dengan garis kintsugi |
| 3 | **Tangan Kiri** (`left_arm`) | `boss_03_tsuchigumo` (Tsuchigumo) | Lengan kurus hitam beruas kitin/berbulu laba-laba, jari berkait panjang | Lengan manusia berlapis kain lengan samurai bertanda kintsugi |
| 4 | **Punggung** (`back`) | `boss_04_tengu` (Tengu) | Sepasang sayap gagak hitam compang-camping setengah robek & bulu gelap | Punggung manusia berjubah/selendang merah utuh tanpa sayap |
| 5 | **Telinga** (`ears`) | `boss_05_nue` (Nue) | Telinga binatang berbulu runcing & sepasang tanduk kecil retak di balik tudung | Kepala/telinga manusia tersembunyi rapi di bawah rambut/ikat kepala |
| 6 | **Mata** (`eyes`) | `boss_06_kitsune` (Kitsune) | Mata rubah menyala emas-merah tajam membelah celah topeng retak | Tatapan mata manusia hangat & tenang (tanpa pendar liar) |
| 7 | **Suara** (`voice`) | `boss_07_nure_onna` (Nure-onna) | Leher/rahang gelap bersisik tipis dengan kabut uap tinta hitam tipis | Leher manusia bersih, syal merah terikat rapi |
| 8 | **Tulang Rusuk** (`ribs`) | `boss_08_gashadokuro` (Gashadokuro) | Tulang rusuk putih-kelabu menonjol di balik kimono robek di dada | Dada tertutup kimono samurai utuh yang rapi |
| 9 | **Perut** (`stomach`) | `boss_09_orochi` (Orochi) | Lapisan sisik ular gelap melingkar di perut/pinggang di bawah sabuk tali | Pinggang terbalut obi kain tenang dengan simpul rapi |
| 10 | **Jantung** (`heart`) | `boss_10_kagetora` (Kagetora) | Inti tinta bara merah-hitam berdenyut retak tepat di tengah rongga rusuk | Siluet manusia seutuhnya dengan aura tinta keemasan halus |

---

## 3. Tahapan Transformasi Visual di Game

- **0/10 — Desa Terbakar (Awal):** Sosok **monstrositas tragis / Chimera Yokai** (gaya *Dororo* × *Sekiro* × *Okami*): tinggi sedikit membungkuk buas, sayap gagak compang-camping, tulang rusuk tampak di dada, lengan kanan Oni besar merah-hitam, lengan kiri laba-laba, kaki kanan Kappa bersisik, tanduk/telinga Nue, mata Kitsune menyala emas dari balik topeng Noh retak, menggenggam katana kuno berkarat tinta.
- **1/10 — Setelah Bos 1 Oni:**
  - *Mode Pahlawan:* Lengan kanan berubah menjadi **tangan manusia kintsugi emas** (kontras dramatis di antara tubuh yokai lainnya!).
  - *Mode Yokai:* Lengan kanan kembali menjadi **cakar Oni merah-bara** saat memakai `Cakar Oni`.
- **4–6/10 — Pertengahan:** Bagian belakang tegak tanpa sayap compang-camping, dada mulai tertutup, postur berubah dari membungkuk buas menjadi kuda-kuda samurai yang tenang.
- **10/10 — Akhir Cerita:** Manusia seutuhnya (mengacu pada `assets/art/player/frames_human_final/`).

---

## 4. Prompt Acuan Siap Pakai (Saat Kuota Generator Pulih)

### A. Concept Sheet Utama (`player_chimera_0_of_10_concept.jpg`)
```text
Character concept sheet for the protagonist's INITIAL CURSED FORM (0/10) in "What the Ink Remembers", Edo-period Japanese ukiyo-e / sumi-e ink-wash illustration, smooth hand-drawn brush lineart, NOT pixel art, solid warm parchment/white background, NO text or labels.
The character is a tragic, asymmetrical PATCHWORK CHIMERA YOKAI trapped inside a composite monster body wearing tattered dark samurai rags and a cracked dark Noh mask:
- Right arm: massive muscular charcoal-black ONI arm with glowing crimson veins and sharp claws, gripping a weathered curved katana.
- Left arm: slender segmented black chitinous TSUCHIGUMO spider arm with hooked clawed fingers.
- Right leg: dark muddy-green scaly webbed KAPPA leg (bare, no sandal). Left leg: wrapped tattered leg with worn straw sandal.
- Back: tattered, broken crow-black TENGU wings draped like a ragged cloak.
- Chest/torso: pale bony GASHADOKURO ribcage protruding through torn dark kimono robes, dark coiled OROCHI snake scales around the waist, and a faintly glowing crimson-ink core (KAGETORA heart) pulsing inside the ribs.
- Head: cracked dark charcoal Noh mask with pointed beast ears / small cracked NUE horns peeking past tattered cloth, and fierce glowing golden-red KITSUNE fox eyes blazing from the eye slits.
Hunched, tragic, powerful silhouette facing right in 3/4 side view.
```

### B. Strip Animasi 4-Frame (`idle`, `run`, `attack`, `jump`)
Gunakan `player_chimera_0_of_10_concept.jpg` sebagai referensi wajib dengan aturan sama seperti batch sebelumnya:
- 4 frame horizontal sejajar menghadap **KANAN**, latar **`#FFFFFF` polos murni**, tanpa teks/label/garis grid/bayangan lantai.
- Pastikan tinggi & kaki baseline konsisten antar frame dan seluruh ciri chimera (sayap compang-camping, rusuk tampak, lengan Oni besar, lengan laba-laba, kaki Kappa, mata rubah menyala, tanduk kecil) tetap konsisten.
- Jangan menaruh *double slash* di kode Godot — biarkan smear tinta hitam-merah menyatu pada frame `attack_1`.

---

## 5. Rencana Integrasi Kode Berikutnya
1. Tambahkan subfolder **`assets/art/player/frames_chimera/`** (16 frame: `idle/run/attack/jump`).
2. Ubah [player.gd](file:///home/kannz/Documents/project-game/what-the-ink-remembers/scripts/player/player.gd) agar memuat `frames_chimera/` saat `restored_part_count == 0` dan secara bertahap menampilkan aset manusia (`frames_human_final/`) sesuai jumlah bagian tubuh yang sudah pulih.
