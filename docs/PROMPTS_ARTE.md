# Burnout Kitchen — Biblia de Prompts (Arte 3D, Blender, Ambientación y UI)

Esta guía contiene prompts diseñados bajo **una misma dirección de arte** (estilo *Overcooked* / *PlateUp!* / miniatura estilizada *low-poly* cálida y vibrante) para que todo lo que generes encaje entre sí.

> **Por qué los prompts están en inglés:** Todos los generadores de imágenes (Midjourney, Flux, ChatGPT/GPT-Image, Nano Banana / Imagen, Leonardo, etc.) siguen mucho mejor la geometría ortográfica, las proporciones 3D y la limpieza de fondo cuando el prompt está en inglés.
>
> **Truco para Blender vs. Image-to-3D (Meshy / Tripo / Hunyuan3D):**
> - Si vas a **modelar a mano en Blender**, usa los prompts tal cual (con *orthographic turnaround: front, side, back*) para ponerlos de fondo (`Shift + A → Image → Reference`).
> - Si vas a usar una IA **Imagen-a-3D** para sacar `.glb` rápido, reemplaza la frase `"orthographic turnaround sheet showing front, side, and back views"` por `"single isolated 3/4 front view, centered on a pure solid white background, no ground shadow"`.

---

## 1. Personajes (Referencias para Blender)

### 1.1. Chef Protagonista — Hoja Ortográfica (Modelado en Blender) (`16:9`)
```text
Character design orthographic turnaround sheet of a cute stylized 3D low-poly chef character for a chaotic cooking game like Overcooked and PlateUp. Showing front view, side profile view, and back view aligned horizontally in A-pose. Chubby charming proportions, tall puffy white chef toque hat, crisp white double-breasted chef jacket with gold buttons, bright red apron with a small front pocket, simple floating rounded hands with no complex fingers, cheerful expressive face with big cartoon eyes and rosy cheeks. Chunky beveled low-poly 3D game model aesthetic, soft matte PBR clay-like shading, vibrant warm colors, even studio lighting, plain flat neutral light gray background, no shadows on floor, no text, no watermarks, clean game asset reference sheet.
```

### 1.2. Chef Protagonista — Vista Individual (Image-to-3D → `.glb`) (`1:1`)
```text
Single isolated 3D game asset of a cute stylized low-poly chef character standing in neutral pose, 3/4 front view, centered. Inspired by Overcooked and PlateUp art style. Tall puffy white chef hat, white chef coat, vibrant red apron, compact chunky body, floating stubby rounded hands, friendly stylized cartoon face. Clean low-poly geometry with smooth beveled edges, soft hand-painted stylized textures, bright even studio lighting, pure solid white background, no pedestal, no text, full body visible from head to shoes.
```

### 1.3. Variantes de Chef / Skins (`16:9`)
```text
Lineup of 4 cute stylized 3D low-poly playable chef characters side by side for a cozy chaotic cooking game like Overcooked. Same chunky toy-like proportions and clean low-poly geometry: 1) classic chef with tall white hat and red apron, 2) energetic sous-chef with teal bandana and blue apron, 3) grumpy veteran grill master with bushy mustache and orange apron, 4) cheerful pastry chef with beret and yellow apron. Soft matte stylized PBR rendering, warm studio lighting, clean neutral light gray background, game character concept sheet, no text.
```

---

## 2. Estaciones de Cocina 3D (Bloques 1m × 1m × 0.9m para Blender)

### 2.1. Mesón Base de Armado (`counter_base.glb`) (`16:9` o `1:1`)
```text
3D game asset orthographic reference sheet showing front, side, and 3/4 isometric view of a modular square kitchen counter block (1x1 meter proportion) for a stylized low-poly cooking game like Overcooked and PlateUp. Warm butcher-block light oak wood countertop with thick beveled edges, dark teal painted wood cabinet base with recessed panel doors, small brass handle, and dark kickplate at the bottom. Clean chunky low-poly 3D geometry, vibrant cozy hand-painted PBR look, even studio lighting, solid plain white background, no clutter on top, no text.
```

### 2.2. Estación de Plancha / Parrilla (`grill_station.glb`) (`16:9` o `1:1`)
```text
3D game asset orthographic reference sheet showing front, side, and 3/4 isometric view of a modular square commercial grill station (1x1 meter) for a stylized low-poly cooking game like Overcooked. Brushed stainless steel counter base with two chunky red temperature control knobs on the front panel, dark cast-iron flat-top griddle plate recessed on top with subtle warm orange glowing heating slots and a low stainless grease splash guard around the back edge. Chunky stylized low-poly 3D geometry with soft bevels, clean readable silhouette, even studio lighting, plain solid white background, no flames, no smoke, no text.
```

### 2.3. Dispensadores de Ingredientes (`dispenser_meat`, `dispenser_bun`, `dispenser_plate`) (`16:9`)
```text
3D game asset sheet of 3 modular square kitchen ingredient dispenser stations (1x1 meter each) shown in matching 3/4 isometric views side by side, Overcooked and PlateUp low-poly stylized aesthetic:
1) Left: Red refrigerated meat crate counter with frosty metallic trim and a stylized raw burger patty emblem carved on top.
2) Center: Warm wooden bakery crate counter with golden woven basket texture and a cute burger bun emblem on top.
3) Right: Clean sky-blue and white ceramic dish dispenser counter holding a neat stack of glossy white plates recessed in the top.
Chunky beveled low-poly 3D shapes, crisp silhouette, hand-painted soft PBR textures, even studio lighting, pure solid white background, no text.
```

### 2.4. Ventanilla de Entrega (`delivery_window.glb`) (`16:9` o `1:1`)
```text
3D game asset orthographic reference sheet showing front, side, and 3/4 isometric view of a stylized kitchen service pass-through delivery counter (1x1 meter) for a low-poly cooking game like Overcooked. Emerald green and warm wood counter base, glowing golden metallic conveyor-style serving tray top with subtle forward chevrons, a cute shiny brass service bell mounted on the corner, and a miniature striped red-and-cream diner awning frame above the back edge. Chunky stylized 3D low-poly geometry, warm inviting colors, even studio lighting, plain solid white background, no text.
```

### 2.5. Cubo de Basura (`trash_bin.glb`) (`1:1`)
```text
3D game asset 3/4 isometric view and front orthographic view of a stylized low-poly kitchen trash bin station for a game like Overcooked and PlateUp. Chunky rounded dark charcoal metal bin with a bright crimson swinging flip-top lid, subtle vertical ribs, small silver foot pedal at the bottom, and a tiny stylized recycle/trash symbol embossed on the front. Clean low-poly beveled geometry, soft stylized PBR material, even studio lighting, plain solid white background, no text.
```

---

## 3. Ingredientes y Comida 3D (Modelos para Blender)

### 3.1. Set Completo de Ingredientes de Hamburguesa (`16:9`)
```text
3D game asset prop sheet showing 6 isolated stylized low-poly food items neatly spaced on a pure solid white background, Overcooked and PlateUp art style, 3/4 elevated angle:
1) Glossy ceramic white round dinner plate with subtle rim.
2) Golden toasted brioche burger bun with cute white sesame seeds on top.
3) Raw pinkish-red thick beef patty with slightly bumpy organic edges.
4) Juicy seared dark-brown cooked beef patty with crisp diagonal grill marks.
5) Charred black burnt beef patty with cracked crispy edges.
6) Complete mouth-watering assembled burger sitting on a white plate (bottom bun, seared patty, top sesame bun).
Chunky toy-like low-poly 3D modeling, appetizing vibrant colors, soft specular highlights, even studio lighting, no text, no labels.
```

### 3.2. Hamburguesa Completa Individual (`1:1`)
```text
Single isolated 3D game prop of a delicious stylized low-poly classic burger resting on a clean white ceramic plate, 3/4 front view, centered. Fluffy golden toasted brioche bun with chunky sesame seeds, thick juicy seared brown beef patty with dark grill marks. Overcooked and PlateUp miniature 3D toy aesthetic, smooth beveled low-poly forms, appetizing warm lighting, pure solid white background, no cast shadow, no text.
```

### 3.3. Expansión Futura (Queso, Lechuga, Tomate y Bebida) (`16:9`)
```text
3D game asset prop sheet showing 4 isolated stylized low-poly burger topping and drink props on a pure solid white background, Overcooked art style, 3/4 angle: 1) triangular melted bright cheddar cheese slice, 2) ruffled crisp bright-green lettuce leaf, 3) glossy red tomato slice with seeds, 4) retro striped soda cup with lid and bent straw. Chunky beveled low-poly 3D geometry, vibrant appetizing colors, soft PBR shading, even lighting, no text.
```

---

## 4. Ambientación Completa de la Cocina (Escenario 3D e Iluminación)

### 4.1. Concept Art de la Cocina Completa (Vista de Cámara 8×6 m) (`16:9`)
```text
Isometric elevated 3/4 gameplay camera view of a cozy yet hectic stylized 3D low-poly restaurant kitchen (8x6 meter compact rectangular layout) in the art style of Overcooked 2 and PlateUp. Warm cream and terracotta checkered tile floor, enclosed perimeter of modular wooden counters, two sizzling stainless-steel flat-top grills with rising stylized puffs of steam, colorful red and tan ingredient crates, a stack of shiny white plates, an emerald green delivery pass-through window with a small red-and-cream striped awning and brass bell, and a charcoal trash bin in the corner. Warm cream subway tile back wall decorated with hanging copper pans, a wooden spice shelf, a retro wall clock, and warm pendant lamps casting golden pools of light. Rich warm sunlit interior lighting, inviting atmospheric bounce light, charming miniature diorama look, clean playable floor space in the center, no UI, no HUD, no text.
```

### 4.2. Props Decorativos de Fondo (`16:9`)
```text
3D game asset sheet of stylized low-poly restaurant kitchen wall decorations isolated on a plain white background, Overcooked art style: hanging rack of shiny copper frying pans and ladle, small wooden shelf with colorful spice jars and olive oil bottle, retro round wall clock, small framed chalkboard menu sign (blank), warm industrial brass hanging pendant lamp, potted basil herb plant in terracotta pot, and a checkered kitchen towel hanging on a hook. Chunky low-poly beveled geometry, warm cozy colors, even studio lighting, no text.
```

### 4.3. Texturas Tileables (Piso y Pared) (`1:1`)
```text
Seamless tileable hand-painted stylized 3D game floor texture, top-down flat orthographic view. Warm cream and muted terracotta ceramic checkered kitchen floor tiles with subtle beveled grout lines, gentle soft wear and slight color variation per tile, cozy diner aesthetic like Overcooked and PlateUp. Flat even lighting with no directional shadows, crisp clean game texture, 100% seamless pattern.
```
```text
Seamless tileable hand-painted stylized 3D game wall texture, straight-on flat orthographic view. Cozy warm off-white glazed subway tiles with soft warm gray grout and subtle painterly sheen, stylized low-poly indie game art direction like Overcooked. Even diffuse lighting, no strong shadows, clean seamless repeating pattern.
```

---

## 5. Interfaces Principales y Menús (UI / UX)

### 5.1. Menú Principal (Pantalla de Título) (`16:9`)
```text
Complete game Main Menu UI screen mockup for an indie stylized 3D chaotic cooking game called "BURNOUT KITCHEN", 16:9 widescreen. Background: softly blurred vibrant 3D low-poly diner kitchen diorama bathed in warm golden lighting with a cute cartoon chef flipping a sizzling burger on a smoking grill. Left-center focal point: bold chunky playful 3D cartoon game logo reading "BURNOUT KITCHEN" in fiery orange-to-gold gradient letters with dark chocolate outline, a tiny white chef hat tilted on the letter B, and stylized flame accents. Below the logo, stacked chunky tactile rounded arcade buttons with subtle wood/cream diner styling and bold dark outlines: "JUGAR" (bright sizzling orange-red primary button), "CÓMO JUGAR", "OPCIONES", and "SALIR". Cozy energetic Polish like Overcooked 2 and PlateUp, ultra-clean UI hierarchy, crisp typography, charming indie game presentation.
```

### 5.2. HUD In-Game (`16:9`)
```text
In-game HUD UI design mockup overlaid on an elevated 3/4 view of a vibrant 3D low-poly stylized kitchen (Overcooked and PlateUp style), 16:9 widescreen.
- Top-left: 3 hanging paper restaurant order ticket cards pinned to a metallic rail; each cream ticket card displays a cute burger icon, tiny ingredient badges (bun + cooked patty), and a colorful rounded patience progress bar (green, yellow, pulsing red).
- Top-right: Chunky retro kitchen timer badge showing "01:42" and a golden coin/score counter badge showing "450 PTS" inside dark warm rounded wood-and-brass frames.
- Bottom-left: Compact rounded pill showing the currently held item icon ("Hamburguesa lista").
- Bottom-right: Subtle clean keycap button hints ("WASD" move, "E / SPACE" interact).
Playful, crisp, super legible stylized cartoon diner UI, warm cream, wood, tomato red, and golden yellow palette, zero clutter over the center kitchen floor.
```

### 5.3. Menú de Pausa (En Partida) (`16:9`)
```text
In-game Pause Menu UI overlay mockup for a stylized 3D cooking game like Overcooked and PlateUp, 16:9 widescreen. Dimmed blurred background showing a colorful 3D low-poly kitchen. Centered modal card styled like a charming chef's wooden clipboard holding a cream recipe notepad with a red checkered cloth corner accent. Bold playful header "PAUSA". Inside, four chunky tactile rounded buttons with icons: "REANUDAR" (bright emerald green), "REINICIAR TURNO" (warm golden orange), "SONIDO / VOLUMEN" slider bar with speaker icon, and "MENÚ PRINCIPAL" (muted slate). Small clean control legend strip at the bottom of the clipboard. Crisp readable indie game UI design, warm cozy diner vibe.
```

### 5.4. Pantalla de Fin de Turno / Resultados (`16:9`)
```text
End-of-shift Victory/Results Screen UI mockup for a stylized 3D cooking game like Overcooked and PlateUp, 16:9 widescreen. Softly blurred warm 3D kitchen background with subtle confetti. Centered tall modal card designed like a stylized restaurant kitchen receipt and wooden serving board. Bold banner header "¡FIN DEL TURNO!". Three large glossy golden 3D stars arcing at the top (2 lit gold stars, 1 empty). Clean itemized receipt breakdown rows with cute mini icons: "Pedidos Entregados", "Pedidos Perdidos", "Carne Quemada", and a bold highlighted "PUNTAJE FINAL: 680 PTS" box. At the bottom, two chunky rounded buttons side by side: "REINTENTAR" (bright fiery orange) and "MENÚ" (warm cream). Joyful, legible, polished indie arcade UI.
```

### 5.5. Hoja de Iconos 2D para el HUD (`1:1`)
```text
2D game UI icon sheet arranged in a clean 3x3 grid on a pure solid white background, flat stylized vector-cartoon diner aesthetic with bold dark brown outlines and soft highlights matching Overcooked:
Row 1: white ceramic plate, golden sesame burger bun, raw red beef patty.
Row 2: seared brown cooked patty, burnt smoking black patty with skull puff, complete delicious burger.
Row 3: warning flame icon, shiny brass service bell, red kitchen timer clock.
Crisp centered icons with generous spacing between each icon for easy slicing, vibrant warm palette, no text.
```
