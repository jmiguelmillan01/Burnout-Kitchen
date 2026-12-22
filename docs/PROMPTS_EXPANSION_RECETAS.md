# Burnout Kitchen — Prompts de Expansión (Nuevas Recetas, Estaciones, Niveles y UI)

Todos los prompts mantienen **exactamente el mismo estilo visual** que ya tenemos en el juego (*Overcooked / PlateUp!* 3D *low-poly* estilizado, iluminación cálida mate suave tipo maqueta, bordes biselados gruesos y colores apetitosos) para que los nuevos modelos encajen al 100% con los que ya existen.

> **Consejo para generar imágenes limpias para Blender:**
> - **Para modelar en Blender:** usa los prompts tal cual (fondo blanco puro, iluminación uniforme, sin sombras duras ni texto).
> - **Para Image-to-3D (Meshy / Tripo / Hunyuan3D):** cambia `"orthographic reference sheet showing front, side, and 3/4 isometric view"` por `"single isolated 3/4 front view, centered on a pure solid white background, no shadow"`.
> - Guarda las imágenes que generes en `docs/modelos/expansion/` y me avisas cuando estén listas para modelarlas en Blender e integrarlas al juego.

---

## 1. Nuevas Estaciones de Cocina 3D (Bloques 1m × 1m × 0.9m)

### 1.1. Estación de Tabla de Picar (`chopping_board_station.glb`) — `16:9`
```text
3D game asset orthographic reference sheet showing front, side, and 3/4 isometric view of a modular square kitchen chopping station (1x1 meter proportion) for a stylized low-poly cooking game like Overcooked and PlateUp. Warm honey-oak wood cabinet counter with drawers and dark wood handles, thick butcher-block top holding a chunky beveled wooden cutting board with a cute stylized silver chef knife resting beside it and a small recessed scrap bowl. Chunky beveled low-poly 3D geometry, soft warm matte PBR clay-like shading, even studio lighting, pure solid white background, no text.
```

### 1.2. Estación de Freidora (`fryer_station.glb`) — `16:9`
```text
3D game asset orthographic reference sheet showing front, side, and 3/4 isometric view of a modular square commercial deep fryer station (1x1 meter) for a stylized low-poly cooking game like Overcooked and PlateUp. Brushed stainless steel cabinet base with front temperature dial, glowing amber oil basin recessed into the top with a chunky wire metal frying basket with red insulated handle hooked on the edge, and a low stainless backsplash. Clean low-poly beveled geometry, soft warm matte PBR look, even studio lighting, pure solid white background, no smoke, no text.
```

### 1.3. Horno de Pizza / Horno Comercial (`pizza_oven.glb`) — `16:9`
```text
3D game asset orthographic reference sheet showing front, side, and 3/4 isometric view of a modular square stylized rustic-modern pizza oven station (1x1 meter) for a low-poly cooking game like Overcooked. Warm wood counter base supporting a chunky rounded terracotta brick and dark cast-iron dome oven with an arched front opening, warm glowing orange embers inside, a small wooden pizza peel leaning on the side, and a short stubby chimney pipe on top. Chunky beveled low-poly 3D toy aesthetic, soft matte PBR shading, even studio lighting, pure solid white background, no text.
```

### 1.4. Fregadero de Platos (`sink_station.glb`) — `16:9`
```text
3D game asset orthographic reference sheet showing front, side, and 3/4 isometric view of a modular square kitchen dishwashing sink station (1x1 meter) for a stylized low-poly cooking game like Overcooked and PlateUp. Warm light oak wood cabinet base with recessed stainless steel sink basin filled with pale blue soapy water and cute low-poly white soap bubbles, chunky curved chrome faucet with red and blue taps, and a tiny yellow dish sponge on the rim. Clean chunky low-poly 3D geometry, soft matte PBR shading, even studio lighting, pure solid white background, no text.
```

### 1.5. Estación de Licuadora / Malteadas (`blender_station.glb`) — `16:9`
```text
3D game asset orthographic reference sheet showing front, side, and 3/4 isometric view of a modular square retro diner milkshake and blender station (1x1 meter) for a stylized low-poly cooking game like Overcooked. Pastel mint-teal and cream cabinet counter topped with a chunky vintage chrome milkshake mixer and a glass blender pitcher with red lid and chunky speed buttons on the base. Stylized beveled low-poly 3D miniature aesthetic, warm soft matte PBR rendering, even studio lighting, pure solid white background, no text.
```

### 1.6. Estación de Cafetera Espresso (`coffee_machine.glb`) — `16:9`
```text
3D game asset orthographic reference sheet showing front, side, and 3/4 isometric view of a modular square retro Italian espresso coffee station (1x1 meter) for a stylized low-poly cooking game like Overcooked. Warm walnut wood counter base topped with a chunky glossy cherry-red and brushed-chrome espresso machine featuring a brass portafilter handle, small steam wand, pressure gauge dial, and two stacked white ceramic coffee mugs warming on top. Clean beveled low-poly 3D geometry, soft matte PBR shading, even studio lighting, pure solid white background, no text.
```

### 1.7. Cinta Transportadora, Platos Sucios y Extintor (Nivel 3–5) — `16:9`
```text
3D game asset sheet showing 3 modular stylized low-poly kitchen mechanics props side by side in matching 3/4 isometric views, Overcooked and PlateUp art style:
1) Left: Modular square conveyor belt counter block (1x1 meter) with dark rubber slatted belt, yellow chevron arrows, and sturdy steel side rollers.
2) Center: Dirty dish return counter with a stack of white plates smudged with brown sauce splatters and crumbs.
3) Right: Chunky glossy crimson-red fire extinguisher with brass valve and black horn nozzle mounted on a small wall bracket.
Clean low-poly beveled geometry, soft warm matte PBR look, even studio lighting, pure solid white background, no text.
```

---

## 2. Nuevos Dispensadores de Ingredientes 3D (`16:9`)

### 2.1. Dispensadores de Verduras Frescas (Lechuga, Tomate, Cebolla, Papa)
```text
3D game asset sheet of 4 modular square wooden kitchen produce crate dispenser stations (1x1 meter each) shown in matching 3/4 isometric views side by side, Overcooked and PlateUp low-poly stylized aesthetic:
1) Fresh bright-green crate brimming with crisp stylized low-poly heads of lettuce.
2) Warm rustic wooden crate filled with plump glossy red tomatoes.
3) Cozy lavender-accented crate holding chunky purple onions.
4) Earthy burlap-and-wood crate packed with warm tan stylized potatoes.
Chunky beveled low-poly 3D shapes, soft warm matte PBR textures, even studio lighting, pure solid white background, no text.
```

### 2.2. Dispensadores de Proteínas y Masas (Salchicha, Pollo, Tocino, Masa de Pizza)
```text
3D game asset sheet of 4 modular square kitchen ingredient dispenser stations (1x1 meter each) shown in matching 3/4 isometric views side by side, Overcooked and PlateUp low-poly stylized aesthetic:
1) Orange-trimmed cooler crate with a stylized sausage emblem on top.
2) Golden-yellow chiller crate with a cute drumstick/chicken emblem on top.
3) Deep-red smoky wood crate with wavy bacon strips emblem on top.
4) Flour-dusted warm bakery wood counter with a round pale pizza dough ball and tiny rolling pin on top.
Chunky beveled low-poly 3D shapes, soft matte PBR shading, even studio lighting, pure solid white background, no text.
```

### 2.3. Dispensadores de Panes, Lácteos y Postres (Pan Hot Dog, Tortilla, Leche, Fresa/Chocolate)
```text
3D game asset sheet of 4 modular square kitchen ingredient dispenser stations (1x1 meter each) shown in matching 3/4 isometric views side by side, Overcooked and PlateUp low-poly stylized aesthetic:
1) Warm tan bakery crate displaying a long split hot dog bun on top.
2) Festive terracotta wooden crate with a neat stack of soft round flatbread tortillas on top.
3) Chilled white-and-blue dairy crate holding chunky glass milk bottles and cartons.
4) Sweet pink-and-cream dessert cooler box displaying fresh red strawberries and a chocolate bar on top.
Chunky beveled low-poly 3D shapes, soft matte PBR shading, even studio lighting, pure solid white background, no text.
```

---

## 3. Nuevos Ingredientes 3D (Crudos, Picados y Cocinados)

### 3.1. Verduras Crudas vs. Picadas (`16:9`)
```text
3D game asset prop sheet showing 8 isolated stylized low-poly kitchen vegetable items neatly arranged in 2 rows of 4 on a pure solid white background, Overcooked and PlateUp art style, 3/4 elevated angle:
Row 1 (whole raw): whole round green lettuce head, whole glossy red tomato with green stem, whole purple onion, whole tan potato.
Row 2 (chopped): pile of shredded crisp green lettuce leaves, 3 neat red tomato slices, pile of purple onion rings, neat stack of raw pale cut potato french-fry sticks.
Chunky toy-like beveled low-poly 3D modeling, warm vibrant colors, soft matte PBR shading, even studio lighting, no text.
```

### 3.2. Proteínas Crudas vs. Cocidas (`16:9`)
```text
3D game asset prop sheet showing 8 isolated stylized low-poly meat and bread ingredients neatly arranged in 2 rows of 4 on a pure solid white background, Overcooked and PlateUp art style, 3/4 elevated angle:
Row 1: raw pink sausage link, seared grilled brown sausage with grill marks, raw wavy bacon strip, crispy dark-brown cooked bacon strips.
Row 2: raw pale chicken cutlet, golden-brown crispy fried chicken nuggets, flat round raw pizza dough disc, warm split hot dog bun.
Chunky beveled low-poly 3D forms, appetizing warm matte colors, even studio lighting, no text.
```

### 3.3. Lácteos, Frutas y Salsas (`16:9`)
```text
3D game asset prop sheet showing 6 isolated stylized low-poly dessert and pantry props neatly spaced on a pure solid white background, Overcooked art style, 3/4 elevated angle:
1) Classic white-and-blue milk carton.
2) Plump red strawberry with green leafy cap.
3) Chunky dark-brown chocolate bar with square segments.
4) Small red tomato sauce ladle bowl.
5) Stack of round spicy red pepperoni slices.
6) Soft round folded wheat tortilla.
Chunky toy-like low-poly 3D geometry, warm matte PBR shading, even studio lighting, no text.
```

---

## 4. Recetas y Platillos Terminados 3D (Hero Props para Blender)

### 4.1. Nuevas Hamburguesas Gourmet (`16:9`)
```text
3D game asset prop sheet showing 4 complete stylized low-poly gourmet burgers on white ceramic plates side by side on a pure solid white background, Overcooked and PlateUp art style, 3/4 elevated angle:
1) Deluxe Burger: sesame bun, seared beef patty, melted cheddar cheese, crisp green lettuce, red tomato slices.
2) Double Burnout Burger: tall tower with two thick beef patties, double melted cheddar cheese, and crispy bacon strips sticking out.
3) Crispy Chicken Burger: golden fried crunchy chicken fillet, bright green lettuce, creamy sauce drip on brioche bun.
4) Veggie Burger: colorful stacked lettuce, tomato slices, purple onion rings, and melted cheddar cheese on sesame bun.
Chunky beveled low-poly 3D toy food aesthetic, appetizing warm colors, soft matte shading, even studio lighting, no text.
```

### 4.2. Diner Rápido: Perros Calientes, Papas y Nuggets (`16:9`)
```text
3D game asset prop sheet showing 5 complete stylized low-poly diner fast-food dishes neatly spaced on a pure solid white background, Overcooked and PlateUp art style, 3/4 elevated angle:
1) Classic Hot Dog on white plate with grilled sausage and wavy yellow mustard zigzag.
2) Special Loaded Hot Dog topped with melted cheddar cheese and diced purple onions.
3) Golden crispy French Fries overflowing from a classic red diner fry carton on a plate.
4) Loaded Cheese & Bacon Fries in a serving tray smothered in melted cheddar sauce and crispy bacon bits.
5) Plate of golden Crispy Chicken Nuggets with a tiny red dipping sauce cup.
Chunky beveled low-poly 3D geometry, vibrant appetizing colors, soft matte PBR look, even studio lighting, no text.
```

### 4.3. Pizzas, Sándwich, Ensaladas y Wrap (`16:9`)
```text
3D game asset prop sheet showing 6 complete stylized low-poly restaurant dishes neatly arranged in 2 rows of 3 on a pure solid white background, Overcooked and PlateUp art style, 3/4 elevated angle:
Row 1: round wood-fired Margherita pizza (golden crust, red sauce, melted cheese, basil leaves), Pepperoni pizza with glossy red pepperoni discs, Veggie pizza topped with tomato and purple onion rings.
Row 2: triangular toasted Club Sandwich with toothpicks and visible cheese/bacon/tomato layers, Fresh Green Salad bowl with lettuce and tomato, Chicken Caesar Salad / Meat Wrap cut diagonally on a plate.
Chunky beveled low-poly 3D toy aesthetic, appetizing warm palette, even studio lighting, no text.
```

### 4.4. Bebidas y Postres (`16:9`)
```text
3D game asset prop sheet showing 4 complete stylized low-poly drinks and desserts neatly spaced on a pure solid white background, Overcooked and PlateUp art style, 3/4 elevated angle:
1) Classic white ceramic Espresso Coffee mug with rich brown crema foam on a saucer.
2) Tall glass Pink Strawberry Milkshake topped with puffy whipped cream, striped straw, and a fresh strawberry.
3) Tall glass Rich Chocolate Milkshake topped with whipped cream and chocolate drizzle.
4) Cute Glass Ice Cream Sundae bowl with vanilla scoops, strawberry syrup, and a cherry on top.
Chunky beveled low-poly 3D modeling, appetizing soft matte shading, even studio lighting, no text.
```

---

## 5. Ambientación de los Nuevos Niveles (Dioramas Isométricos 3/4 — `16:9`)

### 5.1. Nivel 2 — *Burger & Fries Diner* (9×7 m con Isla Central)
```text
Isometric 3/4 diagonal miniature diorama gameplay view of a stylized 3D low-poly burger and fries diner kitchen (9x7 meter room) floating over a muted charcoal-slate background, Overcooked 2 and PlateUp art style. Warm cream-and-terracotta checkered tile floor, soft warm cozy matte lighting (not overexposed, rich ambient occlusion in corners). Enclosed honey-oak wooden counters, stainless-steel grills and bubbling golden deep fryers along the back-left wall under a metal exhaust hood, a central 3-block prep island with wooden chopping boards and fresh tomato/lettuce crates, and a delivery pass-through window with brass bell on the back-right wall. Warm wooden half-walls on the front edges, cute low-poly chefs cooking, no UI, no HUD, no text.
```

### 5.2. Nivel 3 — *Pizzería en Llamas* (Trattoria Rústica con Horno y Fregadero)
```text
Isometric 3/4 diagonal miniature diorama gameplay view of a stylized 3D low-poly Italian pizzeria kitchen (9x7 meter room) floating over a dark charcoal-slate background, Overcooked 2 and PlateUp art style. Warm terracotta-and-cream tiled floor, rustic brick accent walls, warm cozy amber lighting with soft matte shadows and rich contact ambient occlusion. Two glowing domed brick pizza ovens on the back-left wall, flour-dusted oak dough prep counters in the center, mozzarella and pepperoni crates, a soapy dishwashing sink station on the back-right wall next to a dirty-plate return counter, and hanging dried herbs and copper pans. Low wooden half-walls in front, no UI, no HUD, no text.
```

### 5.3. Nivel 4 — *Bistró Hora Pico* (Cafetería y Barra de Malteadas)
```text
Isometric 3/4 diagonal miniature diorama gameplay view of a stylized 3D low-poly cozy retro café and bistro kitchen (10x7 meter layout) floating over a dark slate background, Overcooked 2 and PlateUp art style. Warm checkerboard floor divided by a long central marble-and-oak counter bar creating a brisk U-shaped running corridor, pastel mint-green lower tiles, warm honey-wood upper walls with sunlit multi-pane windows. Features cherry-red espresso coffee machines, pastel milkshake blenders, a flat-top grill, salad chopping stations, and warm hanging brass pendant lamps casting cozy soft amber pools of light (not overly bright). Low front half-walls, no UI, no HUD, no text.
```

### 5.4. Nivel 5 — *Infierno Michelin* (Gran Cocina con Cinta Transportadora)
```text
Isometric 3/4 diagonal miniature diorama gameplay view of a grand bustling stylized 3D low-poly restaurant kitchen (10x8 meter layout) floating over a dark charcoal-slate background, Overcooked 2 and PlateUp art style. Warm checkered tile floor, sleek central conveyor belt running horizontally through the middle of the kitchen carrying plates, surrounded by sizzling grills, deep fryers, a glowing brick pizza oven, chopping boards, espresso machines, a soapy sink, and a crimson fire extinguisher mounted on a wood pillar. Cozy dramatic warm bistro lighting with soft shadows, rich ambient occlusion, no overexposure, charming miniature diorama look, no UI, no HUD, no text.
```

---

## 6. Nuevos Iconos 2D y Pantallas de Interfaz (UI)

### 6.1. Hoja de Iconos 2D — Parte 1: Ingredientes Nuevos (4×4) — `1:1`
```text
2D game UI icon sheet arranged in a clean 4x4 grid on a pure solid white background, flat stylized cartoon diner aesthetic with bold dark brown outlines and soft warm highlights matching Overcooked:
Row 1: crisp green chopped lettuce, sliced red tomato, sliced purple onion rings, whole tan raw potato.
Row 2: raw cut potato fry sticks, grilled brown hot dog sausage, crispy wavy bacon strips, raw chicken fillet.
Row 3: round pizza dough, spicy red pepperoni slices, hot dog bun, folded wheat tortilla.
Row 4: white-and-blue milk carton, plump red strawberry, dark chocolate bar, red tomato sauce bowl.
Crisp centered icons with generous white spacing between every icon for easy slicing, vibrant warm palette, no text.
```

### 6.2. Hoja de Iconos 2D — Parte 2: Platillos Terminados y Mecánicas (4×4) — `1:1`
```text
2D game UI icon sheet arranged in a clean 4x4 grid on a pure solid white background, flat stylized cartoon diner aesthetic with bold dark brown outlines and soft warm highlights matching Overcooked:
Row 1: deluxe gourmet burger with lettuce and tomato, tall double bacon cheeseburger, crispy chicken burger, veggie burger.
Row 2: classic hot dog with mustard, golden french fries in red carton, loaded cheese bacon fries, crispy chicken nuggets.
Row 3: margherita pizza, pepperoni pizza, toasted club sandwich, fresh green salad bowl.
Row 4: pink strawberry milkshake, hot espresso coffee cup, soapy dirty plate, glossy red fire extinguisher.
Crisp centered icons with generous white spacing between every icon for easy slicing, vibrant warm palette, no text.
```

### 6.3. Pantalla de Selector de Niveles / Cocinas (`16:9`)
```text
Complete game Level Select UI screen mockup for an indie stylized 3D chaotic cooking game called "BURNOUT KITCHEN", 16:9 widescreen. Background: cozy warm blurred wooden kitchen table with checkered cloth corner. Bold playful header banner "ELIGE TU COCINA". Horizontal row of 5 chunky illustrated postcard-style level cards framed in warm wood with bold dark outlines:
1) "1. FOOD TRUCK" (3 golden stars unlocked),
2) "2. BURGER & FRIES" (2 golden stars unlocked),
3) "3. PIZZERÍA" (1 golden star unlocked),
4) "4. BISTRÓ CAFÉ" (unlocked with play glow),
5) "5. INFIERNO MICHELIN" (locked with cute brass padlock).
Each card displays a cute miniature 3D kitchen preview thumbnail, small recipe icons available in that level, and best score badge. Bottom bar with "VOLVER" wooden cream button and "JUGAR NIVEL" sizzling orange primary button. Clean polished Overcooked 2 and PlateUp UI style.
```

### 6.4. Comandas Especiales del HUD (Crítico VIP + Combo Familiar) — `16:9`
```text
Close-up game UI mockup of 2 special stylized restaurant order ticket cards hanging from a brushed metallic kitchen rail over a softly blurred warm 3D kitchen background, Overcooked and PlateUp cartoon diner UI style:
- Left card (VIP Critic Order): ornate shimmering gold-bordered cream ticket card with a tiny royal crown badge reading "VIP x2" at the top, showing a gourmet double bacon cheeseburger icon, ingredient mini-icons below, a bonus "+15s" badge, and an urgent golden-orange patience progress bar.
- Right card (Family Combo Order): wide double-width warm red-bordered cream ticket card pinned by two metal clips reading "COMBO", showing two linked slots side by side (Cheeseburger + French Fries) with checkboxes and a shared patience bar at the bottom.
Ultra-crisp readable indie game UI, warm cream, wood, crimson, and gold palette.
```
