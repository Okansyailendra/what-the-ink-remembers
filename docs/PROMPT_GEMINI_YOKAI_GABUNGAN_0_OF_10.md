# Prompt Gemini — Sprite Wujud Awal Yokai Gabungan (`0/10`)
**Proyek:** *What the Ink Remembers* (Godot 4.8, 2D Action-Platformer gaya Edo Ukiyo-e / Sumi-e)

> **Cara Pakai di Gemini:**
> 1. Kirim **Prompt 1** terlebih dahulu untuk mendapatkan **gambar konsep utama**.
> 2. Jika bentuknya sudah pas (semua ciri 10 yokai terlihat jelas dan menyatu), **lampirkan gambar hasil Prompt 1** lalu kirim **Prompt 2, 3, 4, dan 5** satu per satu.
> 3. Download semua gambar hasilnya (PNG/JPG) lalu simpan ke folder proyek `assets/art/concepts/chimera_0_of_10/` atau kirim kembali ke Antigravity untuk langsung dipotong transparan & dipasang ke Godot.

---

## Ringkasan 10 Bagian Tubuh Yokai Gabungan (`0/10`)

| # | Bagian Tubuh | Yokai / Bos | Ciri Wajib Terlihat |
| --- | --- | --- | --- |
| 1 | Tangan Kanan (depan) | **Oni** | Lengan raksasa berotot hitam-arang, urat merah menyala, cakar tajam memegang katana |
| 2 | Kaki Kanan (depan) | **Kappa** | Kaki bersisik hijau-lumpur gelap & jari berselaput air (tanpa sandal) |
| 3 | Tangan Kiri (belakang) | **Tsuchigumo** | Lengan kurus hitam beruas kitin/laba-laba dengan jari berkait |
| 4 | Punggung | **Tengu** | Sepasang sayap gagak hitam compang-camping terlipat ke bawah seperti jubah |
| 5 | Telinga / Tanduk | **Nue** | Telinga binatang runcing & sepasang tanduk kecil retak muncul dari balik tudung |
| 6 | Mata | **Kitsune** | Mata rubah menyala emas-merah di dalam celah topeng Noh retak |
| 7 | Suara / Leher | **Nure-onna** | Leher/rahang gelap bersisik tipis dengan kabut tinta hitam samar |
| 8 | Tulang Rusuk | **Gashadokuro** | Tulang rusuk putih-gading menonjol dari kimono robek di dada |
| 9 | Perut / Pinggang | **Orochi** | Sisik ular gelap melingkar di perut/pinggang di bawah ikatan obi robek |
| 10 | Jantung | **Kagetora** | Inti bara tinta merah-emas berdenyut retak di tengah rongga dada |

---

## Prompt 1 — Concept Sheet Utama (`chimera_concept.png`)
*(Generate ini dulu tanpa lampiran.)*

```text
Generate a single character concept illustration for the protagonist's INITIAL CURSED FORM (0/10) in a 2D action-platformer called "What the Ink Remembers".

Style: Edo-period Japanese ukiyo-e / sumi-e ink-wash painting, smooth hand-drawn brush lineart, matte hand-painted shading, NOT pixel art, NOT 3D render.
Background: pure solid #FFFFFF white background.
Strict rules: NO text, NO labels, NO border boxes, NO grid lines, NO ground shadow.

Subject: A tragic, menacing, asymmetrical PATCHWORK CHIMERA YOKAI samurai trapped inside a composite monster body, hunched slightly in strict side/3-4 profile facing RIGHT:
- Right arm (foreground): massive muscular charcoal-black ONI arm with glowing crimson veins and sharp claws, gripping a weathered curved katana.
- Left arm (background): slender segmented black chitinous TSUCHIGUMO spider arm with hooked clawed fingers.
- Right leg (foreground): dark muddy-green scaly webbed KAPPA leg (barefoot, no sandal).
- Left leg (background): wrapped tattered dark cloth leg with a worn straw sandal.
- Back: tattered, broken crow-black TENGU wings draped downward like a ragged cloak.
- Neck/throat: dark glistening NURE-ONNA scales peeking under a torn scarf collar.
- Chest/torso: pale bony GASHADOKURO ribcage protruding through torn dark samurai kimono rags, dark coiled OROCHI snake scales around the waist, and a faintly glowing crimson-gold ink core (KAGETORA heart) pulsing inside the ribs.
- Head: cracked dark charcoal Noh mask with pointed beast ears and small cracked NUE horns emerging from a tattered hood, with fierce glowing golden-red KITSUNE fox eyes blazing through the eye slits.

Palette: charcoal black ink, bone ivory, muted crimson, dark muddy green, subtle dull gold. Strong readable silhouette suitable for a 2D metroidvania against warm parchment backgrounds.
```

---

## Prompt 2 — Strip Animasi `IDLE` (4 Frame)
*(Wajib lampirkan gambar hasil Prompt 1!)*

```text
Using the attached Chimera Yokai character design EXACTLY (keep every single yokai part, color, clothing tear, mask crack, wing shape, horn, eye glow, Oni right arm with katana, spider left arm, green scaly Kappa right leg, ribcage, snake waist scales, and chest core identical).

Create ONE wide horizontal 16:9 2D game sprite animation sheet containing exactly 4 evenly spaced side-view frames facing RIGHT in a single row.
Style: Edo-period Japanese ukiyo-e / sumi-e ink-wash painting, smooth hand-drawn brush lineart, NOT pixel art.
Background: pure solid #FFFFFF white background.
Strict rules: NO text, NO labels, NO numbers, NO border boxes, NO grid lines, NO ground shadows. Keep all 4 feet aligned on the exact same horizontal baseline and leave generous white space between frames so nothing touches or overlaps.

Animation sequence — 4-frame looping IDLE breathing stance:
- Frame 1: neutral hunched guard stance, katana held low pointing slightly forward-down.
- Frame 2: chest rising slightly inhaling, tattered Tengu wings lifting gently, shoulders higher.
- Frame 3: peak breath, glowing crimson-gold chest core and Kitsune eyes slightly brighter, subtle wing drift.
- Frame 4: exhaling and settling smoothly back toward Frame 1.
```

---

## Prompt 3 — Strip Animasi `RUN` (4 Frame)
*(Wajib lampirkan gambar hasil Prompt 1!)*

```text
Using the attached Chimera Yokai character design EXACTLY (keep every single yokai part, color, proportions, and weapon identical).

Create ONE wide horizontal 16:9 2D game sprite animation sheet containing exactly 4 evenly spaced side-view frames facing RIGHT in a single row.
Style: Edo-period Japanese ukiyo-e / sumi-e ink-wash painting, smooth hand-drawn brush lineart, NOT pixel art.
Background: pure solid #FFFFFF white background.
Strict rules: NO text, NO labels, NO numbers, NO border boxes, NO grid lines, NO ground shadows. Keep feet aligned on the same horizontal baseline with generous white spacing between frames.

Animation sequence — 4-frame dynamic hunched monster SPRINT leaning forward:
- Frame 1: contact stride with green scaly Kappa right leg forward, tattered wings streaming back, katana trailing low.
- Frame 2: low passing stride with both knees bent under torso, torso leaning aggressively forward.
- Frame 3: push-off stride driving wrapped left leg forward, spider left arm swinging dynamically.
- Frame 4: full airborne extension stride, wings flaring behind in motion, katana swept back behind hip.
```

---

## Prompt 4 — Strip Animasi `ATTACK` (4 Frame)
*(Wajib lampirkan gambar hasil Prompt 1!)*

```text
Using the attached Chimera Yokai character design EXACTLY (keep every single yokai part, color, proportions, and weapon identical).

Create ONE wide horizontal 16:9 2D game sprite animation sheet containing exactly 4 evenly spaced side-view frames facing RIGHT in a single row.
Style: Edo-period Japanese ukiyo-e / sumi-e ink-wash painting, smooth hand-drawn brush lineart, NOT pixel art.
Background: pure solid #FFFFFF white background.
Strict rules: NO text, NO labels, NO numbers, NO border boxes, NO grid lines, NO ground shadows. Keep feet aligned on the exact same horizontal baseline and leave generous white space between frames so swords and ink smears NEVER clip or touch adjacent frames.

Animation sequence — 4-frame heavy samurai katana slash (Kesagiri):
- Frame 1: coiled dramatic wind-up leaning back, massive Oni right arm raising the katana high behind shoulder, knees bent low.
- Frame 2: explosive downward diagonal slash with ONE clean bold black-and-crimson sumi-e ink smear arc attached directly to the blade tip.
- Frame 3: deep extended low follow-through lunge, front leg bent forward, katana swept down low, tattered Tengu wings flaring violently backward.
- Frame 4: recovering smoothly upright back into hunched samurai guard, pulling katana back toward ready stance.
```

---

## Prompt 5 — Strip Animasi `JUMP` (4 Frame)
*(Wajib lampirkan gambar hasil Prompt 1!)*

```text
Using the attached Chimera Yokai character design EXACTLY (keep every single yokai part, color, proportions, and weapon identical).

Create ONE wide horizontal 16:9 2D game sprite animation sheet containing exactly 4 evenly spaced side-view frames facing RIGHT in a single row.
Style: Edo-period Japanese ukiyo-e / sumi-e ink-wash painting, smooth hand-drawn brush lineart, NOT pixel art.
Background: pure solid #FFFFFF white background.
Strict rules: NO text, NO labels, NO numbers, NO border boxes, NO grid lines, NO ground shadows. Keep all 4 frames roughly aligned around the same horizontal midline with generous white space between frames.

Animation sequence — 4-frame JUMP / FALL cycle:
- Frame 1: upward takeoff, knees tucked tightly pushing off, Tengu wings snapping downward.
- Frame 2: mid-air apex floating lightly, body slightly arched, tattered wings open for balance.
- Frame 3: descending fall, legs extending downward, tattered wings and cloth rags billowing straight upward.
- Frame 4: cushioned landing crouch, knees deeply bent absorbing impact, Oni arm steadying the katana low.
```

---

## Checklist Sebelum Dikirim Balik ke Godot
- [ ] Keempat strip sudah memakai **referensi Prompt 1 yang sama** (desain tidak berubah antar animasi).
- [ ] Latar benar-benar **putih polos (`#FFFFFF`)** tanpa bayangan lantai atau garis grid.
- [ ] Keempat karakter per strip **tidak saling bersentuhan** (pedang/sayap tidak memotong frame sebelah).
- [ ] Setelah jadi, kirim file PNG/JPG-nya ke sini — akan langsung dipotong transparan (*flood-fill*), disamakan tinggi tubuhnya, disimpan ke `assets/art/player/frames_chimera/`, dan dihubungkan ke Godot sebagai wujud awal **`0/10`**.
