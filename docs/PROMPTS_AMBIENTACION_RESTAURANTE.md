# Burnout Kitchen — Prompts de Ambientación Tipo Restaurante (Comedor, Clientes y Entorno)

Esta guía está diseñada para rodear tu cocina con un **restaurante vivo, cálido y acogedor** (comedor con mesas, sillones tipo *diner*, clientes sentados comiendo, barra de servicio, entrada, ventanas y patio exterior), manteniendo exactamente el **mismo estilo 3D *low-poly* mate y cálido (sin sobreexposición)** que ya tiene el juego.

> Guarda las imágenes que generes en `docs/restaurante/` (o `docs/modelos/restaurante/`) y cuando estén listas las pasamos a modelos `.glb` en Blender y armamos todo el restaurante alrededor de la cocina en Godot.

---

## 1. Concept Art Maestro del Restaurante Completo (`16:9`)

### 1.1. Cocina + Comedor de Restaurante (Vista Isométrica 3/4 de Juego)
```text
Isometric 3/4 diagonal miniature diorama view of a complete cozy stylized 3D low-poly restaurant combining an active open kitchen and a charming dining room, Overcooked 2 and PlateUp art style, floating cleanly over a dark charcoal-slate backdrop. Soft warm amber matte lighting (not overexposed, rich ambient occlusion in corners).
- Left/Center section: warm cream-and-terracotta checkered tile kitchen with honey-oak counters, sizzling grills, and a pass-through service window with a brass bell.
- Right/Front-Right section beyond the service window: warm wooden plank dining room floor with red-and-cream checkered tablecloth tables, retro crimson diner booths, round chrome bar stools facing the service counter, cute low-poly customers sitting and enjoying burgers and milkshakes, warm hanging brass pendant lamps, potted indoor plants, and a wooden host stand with a vintage cash register.
- Exterior trim: cozy brick-and-wood entrance doorway with a striped red-and-cream awning and small flower boxes.
Handcrafted toy-like beveled low-poly 3D miniature aesthetic, warm inviting color palette, no UI, no HUD, no text.
```

### 1.2. Atmósfera de Tarde / Noche Cálida (Referencia de Iluminación y Luces)
```text
Isometric 3/4 diorama lighting study of a cozy stylized 3D low-poly bistro restaurant during warm golden evening hours, Overcooked and PlateUp art style. Soft low-key warm interior glow (no harsh white highlights), golden pools of light falling from brass pendant lamps onto wooden dining tables and red diner booths, warm string lights strung along a wooden terrace rail outside the glass windows, deep soft contact shadows and rich ambient occlusion, inviting cozy indie restaurant atmosphere, no UI, no text.
```

---

## 2. Mobiliario del Comedor 3D (Modelos para Blender)

### 2.1. Mesa de Restaurante con Sillas y Mantel (`dining_table_set.glb`) — `16:9`
```text
3D game asset orthographic reference sheet showing front, side, and 3/4 isometric view of a cozy stylized low-poly restaurant dining table set for a game like Overcooked and PlateUp. Square warm honey-oak wood table draped with a neat red-and-cream checkered tablecloth, flanked by two chunky wooden bistro chairs with curved backrests. Tabletop props: a tiny metal napkin holder, miniature salt and pepper shakers, and a small glass bud vase with one yellow flower. Chunky beveled low-poly 3D geometry, soft warm matte PBR shading, even studio lighting, pure solid white background, no text.
```

### 2.2. Sillón / Booth Clásico de Diner (`diner_booth.glb`) — `16:9`
```text
3D game asset orthographic reference sheet showing front, side, and 3/4 isometric view of a retro American diner booth seating set for a stylized low-poly cooking game like Overcooked and PlateUp. Two facing chunky tufted crimson-red vinyl bench seats with cream piping and dark wood outer backing, with a beveled warm cream-and-chrome pedestal diner table centered between them. Clean low-poly beveled geometry, soft warm matte PBR look, even studio lighting, pure solid white background, no text.
```

### 2.3. Barra de Comensales y Taburetes (`bar_stool_counter.glb`) — `16:9`
```text
3D game asset sheet showing 3 modular stylized low-poly restaurant bar props side by side in matching 3/4 isometric views, Overcooked and PlateUp art style:
1) Left: Classic round retro diner bar stool with plump crimson-red cushioned seat, brushed chrome pedestal leg, and circular footrest ring.
2) Center: Cozy wooden counter-height café stool with rounded oak seat and sturdy angled legs.
3) Right: Modular front-facing restaurant service bar counter (1x1 meter) with warm wood paneled front, brass foot rail along the bottom, and smooth cream marble top.
Chunky beveled low-poly 3D geometry, soft matte PBR shading, even studio lighting, pure solid white background, no text.
```

### 2.4. Mostrador de Caja / Recepción (`cash_register_stand.glb`) — `16:9`
```text
3D game asset orthographic reference sheet showing front, side, and 3/4 isometric view of a stylized low-poly restaurant host podium and cash register counter (1x1 meter) for a game like Overcooked and PlateUp. Warm dark-oak wood cabinet counter topped with a chunky vintage brass-and-cream cash register with little round keys and pop-up price flag, a neat stack of folded red restaurant menus, and a cute glass tip jar with golden coins inside. Clean beveled low-poly 3D geometry, soft warm matte PBR shading, even studio lighting, pure solid white background, no text.
```

---

## 3. Clientes / Comensales Low-Poly (Para Poblar el Restaurante)

### 3.1. Set de 4 Clientes + Crítico Gastronómico VIP (`16:9`)
```text
Character lineup sheet of 4 cute stylized 3D low-poly restaurant customers standing side by side, matching the exact chunky toy-like proportions and face style of Overcooked and PlateUp (big glossy dark eyes, rosy cheeks, stubby floating hands):
1) Friendly young customer in an olive-green cardigan with round glasses.
2) Cheerful casual diner in a warm mustard-yellow sweater and knit beanie.
3) Stylish guest in a soft teal jacket with a striped scarf.
4) Fancy VIP Food Critic wearing a dark burgundy suit jacket, tiny golden monocle, tall dark bowler hat, and a curled handlebar mustache.
Chunky beveled low-poly 3D geometry, soft warm matte PBR clay-like shading, even studio lighting, plain solid white background, no text.
```

### 3.2. Cliente en Pose Sentada — Referencia Ortográfica para Blender (`16:9`)
```text
Character design orthographic turnaround sheet showing front view, side profile view, and 3/4 view of a cute stylized 3D low-poly restaurant customer character in a seated pose (ready to sit on a dining chair or booth), Overcooked and PlateUp art style. Chunky compact proportions, cheerful face with big dark eyes and rosy cheeks, cozy warm sweater, dark trousers bent neatly at the knees, simple rounded shoes and floating hands resting forward. Clean beveled low-poly 3D geometry, soft warm matte PBR shading, even studio lighting, plain flat light gray background, no chair, no text.
```

---

## 4. Decoración del Salón, Iluminación y Fachada Exterior

### 4.1. Decoración de Paredes del Comedor e Iluminación (`16:9`)
```text
3D game asset prop sheet showing 6 isolated stylized low-poly restaurant dining room decorations neatly spaced on a pure solid white background, Overcooked and PlateUp art style, 3/4 view:
1) Warm industrial brass and frosted-glass hanging pendant lamp.
2) Retro curved wooden wall sconce lamp with warm amber bulb.
3) Framed cute miniature poster painting of a burger in a wooden frame.
4) Wooden sidewalk A-frame chalkboard menu sign (blank dark slate).
5) Large terracotta planter pot with a lush low-poly indoor fiddle-leaf fig tree.
6) Cute vintage tabletop jukebox / retro wooden radio with warm glowing dial.
Chunky beveled low-poly 3D geometry, warm cozy matte palette, even studio lighting, no text.
```

### 4.2. Fachada, Puerta de Entrada y Terraza Exterior (`16:9`)
```text
3D game asset prop sheet showing 5 isolated stylized low-poly restaurant exterior and entryway architectural pieces neatly spaced on a pure solid white background, Overcooked and PlateUp art style, 3/4 view:
1) Cozy dark-wood restaurant entrance double door with warm glass panes and brass handles.
2) Wide wooden-framed bay restaurant window with tiny red-and-cream checkered half-curtains inside.
3) Classic striped red-and-cream scalloped storefront fabric awning.
4) Wooden planter box with trimmed green hedges and tiny warm flowers.
5) Wooden patio fence post strung with warm glowing round bistro string lights.
Chunky beveled low-poly 3D geometry, warm matte PBR shading, even studio lighting, no text.
```

---

## 5. Texturas Tileables para el Comedor y Exterior (`1:1`)

### 5.1. Piso de Madera Cálida para el Salón Comedor
```text
Seamless tileable hand-painted stylized 3D game wood plank floor texture, top-down flat orthographic view. Warm medium honey-oak restaurant floorboards with subtle bevel seams, gentle hand-painted wood grain variation, and soft warm matte finish matching Overcooked and PlateUp. Flat even lighting with no directional shadows, clean 100% seamless repeating pattern.
```

### 5.2. Revestimiento / Pared del Comedor (Madera + Papel Tapiz Cálido)
```text
Seamless tileable hand-painted stylized 3D game interior restaurant wall texture, straight-on flat orthographic view. Warm muted cream plaster wallpaper with subtle vertical woven stripes in the upper half and warm oak wood wainscoting paneling along the lower half, cozy retro bistro aesthetic like Overcooked and PlateUp. Flat even diffuse lighting, soft matte finish, seamless horizontal repeat.
```

### 5.3. Acera / Adoquines Exteriores para la Terraza
```text
Seamless tileable hand-painted stylized 3D game cobblestone patio sidewalk texture, top-down flat orthographic view. Warm muted sandy-gray and terracotta rounded paving stones with soft mortar lines, cozy European bistro terrace aesthetic like Overcooked and PlateUp. Flat even lighting, matte stylized hand-painted finish, 100% seamless pattern.
```

---

## 6. Variantes de Ambiente Exterior por Nivel (Opcional — `16:9`)

### 6.1. Entorno Nivel 1 (*Food Truck* — Parque / Plaza de Comida)
```text
Isometric 3/4 miniature diorama background concept of a cozy sunny park plaza surrounding a stylized low-poly food truck burger stand, Overcooked and PlateUp art style. Warm wooden picnic tables, lush rounded low-poly green trees and bushes, cobblestone plaza tiles, warm overhead festoon string lights strung between wooden poles, soft warm afternoon matte lighting (not overexposed), dark slate outer void, no UI, no text.
```

### 6.2. Entorno Nivel 3 (*Pizzería* — Trattoria Italiana con Terraza)
```text
Isometric 3/4 miniature diorama background concept of a cozy rustic Italian pizzeria dining room and small stone patio, Overcooked and PlateUp art style. Exposed warm terracotta brick walls, red-and-white checkered tablecloths, rustic wooden wine barrels used as cocktail tables, hanging ivy vines along a wooden pergola, warm glowing amber wall lanterns, soft cozy matte lighting with rich contact shadows, no UI, no text.
```

### 6.3. Entorno Nivel 4 (*Gran Bistró* — Café Elegante de Tarde)
```text
Isometric 3/4 miniature diorama background concept of a charming stylized low-poly Parisian-style café and bistro dining room, Overcooked and PlateUp art style. Warm parquet wooden dining floor, sage-green and cream wainscoting walls, round marble-top café tables with bentwood chairs, brass framed mirrors, lush potted palms, tall windows glowing with warm sunset amber light, soft matte shadows and cozy atmosphere, no UI, no text.
```
