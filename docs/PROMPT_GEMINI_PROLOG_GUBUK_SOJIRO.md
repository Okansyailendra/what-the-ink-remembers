# Prompt Gemini — Prolog: Gubuk Pegunungan Sōjirō
**Proyek:** *What the Ink Remembers* (Godot 4.8, 2D Action-Platformer gaya Edo Ukiyo-e / Sumi-e)

> **Cara Pakai di Gemini Web (`gemini.google.com`, mode `Gambar` + `Helium Tinggi`):**
> - Buat **2 chat terpisah**:
>   - **Chat 1 — Lingkungan Gunung:** kirim **Prompt 1, 2, 3, dan 4** satu per satu.
>   - **Chat 2 — Karakter Mentor Sōjirō:** kirim **Prompt 5** dulu untuk konsep utama, lalu **lampirkan hasil Prompt 5** dan kirim **Prompt 6** untuk animasi `IDLE / TALK` 4-frame.
> - Simpan hasilnya ke `assets/art/environments/mountain_hut/` dan `assets/art/npcs/sojiro/` (atau kirim langsung ke chat ini agar saya potong transparan, aktifkan mipmap, dan pasang otomatis ke [mountain_hut_prologue.tscn](file:///home/kannz/Documents/project-game/what-the-ink-remembers/scenes/world/mountain_hut_prologue.tscn)).

---

## Ringkasan Aset Prolog

| # | Nama File Target | Isi | Background |
| --- | --- | --- | --- |
| 1 | `mountain_hut_backdrop.png` | Latar pegunungan berkabut Edo pagi/senja hangat (16:9) | Penuh (washi langit) |
| 2 | `mountain_hut.png` | Gubuk kayu beratap jerami Sōjirō dengan cahaya hangat jendela shoji | Putih `#FFFFFF` |
| 3 | `mountain_ground_strip.png` | Potongan jalan tanah & batu berlumut (seamless horizontal) | Putih `#FFFFFF` |
| 4 | `training_dummy_straw.png` | Boneka jerami/kayu latihan samurai (*makiwara*) | Putih `#FFFFFF` |
| 5 | `sojiro_concept.png` | Konsep utama mentor **Sōjirō** (tampak samping menghadap kiri) | Putih `#FFFFFF` |
| 6 | `sojiro_idle_sheet.png` | Strip 4-frame `IDLE / TALK` Sōjirō (lampirkan Prompt 5) | Putih `#FFFFFF` |

---

## Prompt 1 — Latar Pegunungan Berkabut (`mountain_hut_backdrop.png`)

```text
Create a 16:9 horizontal 2D side-scroller parallax background painting for the peaceful opening area "Mountain Hut of Sojiro" in a Japanese Edo-period action game called "What the Ink Remembers".

Style: Traditional Japanese ukiyo-e woodblock print and sumi-e ink-wash painting inspired by Hiroshige and Hokusai, textured warm washi paper grain, smooth hand-painted brushstrokes, NOT pixel art, NOT 3D render, NOT anime.
Composition: layered misty mountain ridges fading softly into warm pale amber-cream dawn mist, delicate distant pine trees and a winding mountain path silhouette on the far slope, serene open warm parchment sky in the upper half for minimal HUD readability.
Palette: warm cream washi, muted sage-olive mist, soft charcoal sumi ink, subtle dawn peach-gold near the horizon.
Strict rules: NO characters, NO foreground buildings, NO ground floor road at the bottom, NO text, NO borders, NO frames. Calm, melancholic, peaceful mood contrasting with a burning village later.
```

---

## Prompt 2 — Gubuk Kayu Pegunungan (`mountain_hut.png`)

```text
Create a single 2D game prop illustration of an old traditional Japanese mountain wooden hermit hut (Sojiro's dwelling) for a side-scroller game in Edo ukiyo-e / sumi-e ink-wash style.

View: straight front/3-4 side-scroller view resting flat on an even horizontal bottom edge.
Details: weathered dark cedar wood walls, thick mossy thatched straw roof slightly worn by wind, small wooden veranda (engawa), sliding paper shoji door softly glowing warm lantern amber from inside, hanging dried herbs and a single small paper lantern under the eaves.
Style: hand-drawn sumi brush outlines, matte woodblock shading, textured washi feel, NOT pixel art, NOT 3D render.
Background: pure solid #FFFFFF white background.
Strict rules: NO text, NO ground patch/grass floor below the foundation, NO floating smoke particles, NO border box.
```

---

## Prompt 3 — Jalan Tanah & Batu Pegunungan (`mountain_ground_strip.png`)

```text
Create a wide horizontal 2D side-scroller ground tile strip for a quiet Japanese mountain trail leading from a hermit hut.

View: straight side-scroller cross-section. The TOP surface is a flat walkable path made of worn flat mossy stepping stones and packed earthen dirt, with a solid dark rocky/earthy vertical cliff wall filling the entire strip cleanly down to the bottom edge.
Style: Edo-period Japanese ukiyo-e / sumi-e ink-wash painting, thick organic hand-drawn brush lineart, matte shading, NOT pixel art, NOT 3D render.
Palette: muted earth brown, slate stone grey, subtle moss olive-green, charcoal ink crevices.
Background: pure solid #FFFFFF white background above the top walking edge ONLY. Make left and right edges seamlessly match in height and stone pattern so the strip tiles cleanly horizontally.
Strict rules: NO trees, NO lanterns, NO grass tufts sticking high up, NO text, NO empty transparent margin below the rock wall.
```

---

## Prompt 4 — Boneka Jerami Latihan Samurai (`training_dummy_straw.png`)

```text
Create a single 2D game sprite prop of a traditional Japanese wooden & bound-straw samurai training dummy mounted on a sturdy dark timber post base.

Details: wrapped woven straw torso scarred with faint sword slash marks, bamboo crossbar arms holding a worn wooden bokken training stick on one side, dark weathered wooden stand base resting flat on the horizontal bottom line.
Style: Edo-period Japanese ukiyo-e / sumi-e ink-wash painting, crisp hand-drawn brush lineart, matte shading, NOT pixel art, NOT 3D render.
Background: pure solid #FFFFFF white background.
Strict rules: NO text, NO shadows on the ground, NO border box, NO floating debris.
```

---

## Prompt 5 — Konsep Mentor `Sōjirō` (`sojiro_concept.png`)
*(Generate ini di chat kedua tanpa lampiran.)*

```text
Generate a single character concept illustration for "Sojiro", the mysterious elderly mentor in an Edo-period Japanese 2D action-platformer called "What the Ink Remembers" (secretly a yokai disguised as a calm human hermit — hint at this VERY subtly only through a faint unnatural amber glint in one eye and slightly clawed fingers).

Style: Edo-period Japanese ukiyo-e / sumi-e ink-wash painting, smooth hand-drawn brush lineart, matte shading, NOT pixel art, NOT 3D render, NOT anime.
View: standing calm 3/4 side-scroller profile facing LEFT (facing the player approaching from the hut).
Details: lean older Edo wanderer in a worn indigo-grey haori cloak and patched dark kimono, tattered woven conical sedge hat (sandogasa) tilted softly over brow, long grey-streaked hair tied low, wooden walking staff wrapped in faded linen talismans (ofuda), straw sandals. Expression calm, wise, quietly unreadable.
Palette: charcoal ink, muted indigo-grey, faded parchment beige, subtle amber eye glint.
Background: pure solid #FFFFFF white background.
Strict rules: NO text, NO labels, NO border boxes, NO ground shadow.
```

---

## Prompt 6 — Strip Animasi `IDLE / TALK` Sōjirō (4 Frame)
*(Wajib lampirkan gambar hasil Prompt 5!)*

```text
Using the attached Sojiro mentor character design EXACTLY (keep the exact conical sedge hat, indigo-grey haori cloak, patched kimono, wooden staff with talismans, posture, colors, and subtle amber eye glint identical).

Create ONE wide horizontal 16:9 2D game sprite animation sheet containing exactly 4 evenly spaced side-view frames facing LEFT in a single row.
Style: Edo-period Japanese ukiyo-e / sumi-e ink-wash painting, smooth hand-drawn brush lineart, NOT pixel art.
Background: pure solid #FFFFFF white background.
Strict rules: NO text, NO labels, NO numbers, NO border boxes, NO grid lines, NO ground shadows. Keep both straw sandals aligned on the exact same horizontal baseline and leave generous white space between all 4 frames.

Animation sequence — 4-frame calm looping mentor IDLE & gentle gesture cycle:
- Frame 1: serene standing pose resting lightly on wooden staff.
- Frame 2: subtle inhale, cloak hem swaying gently in mountain breeze, slight head nod.
- Frame 3: calmly raising the free hand slightly forward as if instructing a student, faint warm glint beneath hat brim.
- Frame 4: gently lowering the hand and settling smoothly back toward Frame 1.
```

---

## Prompt 7 — Strip Animasi `STAFF ATTACK` Sōjirō (4 Frame) *(Opsional untuk Latih Tanding)*
*(Wajib lampirkan gambar hasil Prompt 5!)*

```text
Using the attached Sojiro mentor character design EXACTLY (keep the exact conical sedge hat, indigo-grey haori cloak, patched kimono, wooden staff with talismans, posture, colors, and subtle amber eye glint identical).

Create ONE wide horizontal 16:9 2D game sprite animation sheet containing exactly 4 evenly spaced side-view frames facing LEFT in a single row.
Style: Edo-period Japanese ukiyo-e / sumi-e ink-wash painting, smooth hand-drawn brush lineart, NOT pixel art.
Background: pure solid #FFFFFF white background.
Strict rules: NO text, NO labels, NO numbers, NO border boxes, NO grid lines, NO ground shadows. Keep sandals aligned on the exact same horizontal baseline and leave generous white space between all 4 frames so the staff NEVER clips adjacent frames.

Animation sequence — 4-frame disciplined mentor wooden staff sparring strike:
- Frame 1 (windup): pulling the wooden staff back sharply behind shoulder, shifting weight onto back foot, cloak fluttering softly.
- Frame 2 (strike): swift forward stepping lunge swinging the wooden staff downward diagonally forward with ONE clean delicate black-gold ink sweep arc attached to the tip.
- Frame 3 (follow-through): extended low staff stance holding balance calmly with the free hand trailing back.
- Frame 4 (recover): pulling staff smoothly upright returning toward calm guard stance.
```

---

## Prompt 8 — Strip Animasi `WALK` Sōjirō (4 Frame)
*(Wajib lampirkan gambar hasil Prompt 5: `assets/art/concepts/mountain_hut/src/p5_sojiro_concept.jpg`!)*

```text
Using the attached Sojiro mentor character design EXACTLY (keep the exact conical sedge hat, indigo-grey haori cloak, patched kimono, wooden staff with talismans, long grey-streaked tied hair, straw sandals, colors, and subtle amber eye glint identical).

Create ONE wide horizontal 16:9 2D game sprite animation sheet containing exactly 4 evenly spaced side-view WALK CYCLE frames facing LEFT in a single row.
Style: Edo-period Japanese ukiyo-e / sumi-e ink-wash painting, smooth hand-drawn brush lineart, matte shading, NOT pixel art, NOT 3D render.
Background: pure solid #FFFFFF white background.
Strict rules: NO text, NO labels, NO numbers, NO border boxes, NO grid lines, NO ground shadows. Keep both straw sandals touching/aligned on the exact same horizontal baseline and leave generous pure white space between all 4 frames so the staff and cloak NEVER clip adjacent frames.

Animation sequence — 4-frame calm, grounded elderly mentor walking cycle facing LEFT:
- Frame 1 (left contact): left foot stepped forward landing heel-first, right foot trailing back pushing off, wooden staff planted ahead for steady balance, haori hem trailing gently right.
- Frame 2 (passing low): left leg bearing full weight slightly bent, right leg lifting smoothly past left knee, body dipping slightly lower, wooden staff lifting briefly forward.
- Frame 3 (right contact): right foot stepped forward landing heel-first, left foot trailing back pushing off, opposite arm slightly swinging back, haori cloak swaying softly.
- Frame 4 (passing rise): right leg bearing weight smoothly upright, left leg lifting forward toward Frame 1, calm upright posture with hat held level.
```

---

## Prompt 9 — Gerbang Torii Usang + Shimenawa *(Opsional Upgrade HD)*
*(Target file: `assets/art/environments/mountain_hut/torii_gate_shimenawa.png`)*

```text
Create a single 2D game prop illustration of a weathered traditional Japanese wooden TORII gate for an Edo-period ukiyo-e / sumi-e ink-wash 2D action-platformer ("What the Ink Remembers").
Style: Hand-drawn ukiyo-e woodblock print and sumi-e ink-wash painting, thick organic dark charcoal brush lineart, matte muted shading, NOT pixel art, NOT 3D render.
Details: Faded muted vermilion-russet cedar pillars weathered dark at stone bases, slightly mossy curved top kasagi beam, braided golden-straw shimenawa rope hung across the crossbeam with crisp white paper shide zigzags.
Background: Pure solid #FFFFFF white background ONLY. NO ground patch, NO text, NO borders, NO shadows.
```

---

## Prompt 10 — Batu Prasasti Lore (`sekihi`) *(Opsional Upgrade HD)*
*(Target file: `assets/art/environments/mountain_hut/mountain_lore_stele.png`)*

```text
Create a single 2D game prop illustration of an ancient mossy Japanese carved stone lore stele monument (sekihi) in Edo ukiyo-e / sumi-e ink-wash style.
Details: Weathered vertical dark slate-grey stone slab standing flat on a stepped stone plinth, olive moss clinging to the top edge, faint unreadable brush carvings on the face, thin faded cream paper prayer talisman tucked beside its base.
Background: Pure solid #FFFFFF white background ONLY. NO grass floor, NO readable text, NO border boxes, NO shadows.
```

---

## Prompt 11 — Rak Bokken & Patung Jizō *(Opsional Upgrade HD)*
*(Target file: `bokken_rack.png` & `jizo_statue.png`)*

```text
Create ONE wide horizontal 2D game sprite sheet on pure solid #FFFFFF white background with TWO separate Edo mountain hut props side by side with generous white space between them:
- Left prop: Weathered dark cedar wooden weapon rack holding two curved wooden bokken practice swords horizontally.
- Right prop: Small mossy carved stone Jizo roadside guardian statue on a round stone plinth wearing a faded rust-red cloth bib.
Style: Edo ukiyo-e / sumi-e ink-wash painting, crisp dark charcoal brush lineart, matte shading, NOT pixel art, NOT 3D render. NO text, NO border lines, NO shadows.
```

