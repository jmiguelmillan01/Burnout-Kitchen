# 🏗️ Burnout Kitchen — Evolución Visual del Local en Modo Carrera (`0% → 100%`)

> **Concepto Central:** En el **Modo Carrera**, no solo desbloqueas recetas y máquinas: **ves crecer físicamente tu negocio desde un puestico humilde de madera en la esquina hasta un Gran Bistró de lujo con Estrella Michelin**, mientras tu cocina, terraza, salón, decoración y clientela se expanden ante tus ojos al subir el **porcentaje de avance (`0% → 100%`)**.

---

## 📁 Carpeta recomendada para guardar las imágenes generadas
Guarda las referencias que generes con los prompts de este documento en:
`docs/evolucion/`

Cuando las tengas listas, las convertiremos en modelos `.glb` en Blender 5.3 y armaremos las **5 fases físicas del local** dentro de Godot (`scenes/CareerVenueStages.tscn`) para que tu restaurante se transforme automáticamente al subir de porcentaje en el Modo Carrera.

---

## 📊 Mapa Maestro de las 5 Etapas de Evolución del Local

| Etapa | Avance Carrera | Nombre del Local | Tamaño Visible | Piso y Paredes | Comedor y Clientes | Ambiente Exterior |
| :---: | :---: | :--- | :--- | :--- | :--- | :--- |
| **0** | **`0% – 14%`** | 🏕️ **Puestico Callejero** | Pequeño (`4×4 m` útiles, resto lote vacío vallado) | Tarima de madera rústica / cemento viejo + lona a rayas | 2 banquitos plásticos + cartel de cartón a tiza (**1–2 clientes de pie**) | Lote de tierra/grava al lado con letrero *"Próxima expansión"* y 1 bombillo colgante |
| **1** | **`15% – 39%`** | 🚐 **Food Truck & Carpa** | Mediano (`6×5 m` + patio pequeño) | Suelo vinílico sencillo + paneles de metal corrugado y madera | 2 mesas de picnic con sombrillas (**3 clientes**) | Guirnaldas sencillas, macetas de hierbas, pizarra de menú y moto estacionada |
| **2** | **`40% – 69%`** | 🍔 **Diner del Barrio** | Completo (`8×6 m` cocina + barra lateral) | Suelo ajedrezado rojo/crema + pared de azulejos metro | Barra interior con 3 taburetes + 2 mesas de patio (**5 clientes**) | Jardineras con flores, ventana pasaplatos, puerta de madera y acera animada |
| **3** | **`70% – 94%`** | 🍕 **Bistró de Moda & Terraza** | Grande (`Cocina + Salón + Terraza empedrada`) | Madera cálida de comedor + adoquines de terraza + molduras | 2 cabinas retro rojas + barra + pérgola exterior (**8 clientes + VIP**) | Rockola, caja registradora de latón, toldo rojo/crema, pérgola con luces cálidas y ficus |
| **4** | **`95% – 100%`** | 👑 **Imperio Burnout ★★★** | **Mega Local de Esquina (2 pisos + Jardín VIP)** | Mármol cálido y nogal + detalles dorados + alfombra roja | Salón de lujo + terraza con fuente + mesa VIP exclusiva (**12+ clientes + Crítico**) | Cartel luminoso cálido en techo *"BURNOUT ★★★"*, postes dorados con cordón rojo, fuente y placa Michelin |

---

## 🌟 Detalle de Cada Etapa (Sensación de Progreso y Mérito)

### 🏕️ Etapa 0 (`0% – 14%`) — *"El Puestico Callejero"* (Días 1–3)
- **Cómo se siente:** Humilde, improvisado y con muchísimo encanto. Todo empieza aquí con una sola plancha y ganas de salir adelante.
- **Visuales clave:**
  - Mesones hechos de **madera reciclada/cajas de fruta** con manteles sencillos.
  - Techo improvisado con **toldo de lona desgastada** sujeto a 4 postes de madera.
  - En lugar del comedor grande a la derecha, hay un **terreno vacío con valla de madera baja y césped/tierra** con un cartel que dice *"EN VENTA — ¡Ahorra para expandir!"*.
  - Iluminación sencilla: 1–2 bombillos cálidos colgantes de cable.
  - Solo 1 o 2 vecinos curiosos se detienen a comer de pie o en banquitos plegables.
- **Recompensa al alcanzar `15%`:** ¡Cinemática corta de celebración + confeti: *"¡SUBISTE A FOOD TRUCK DE BARRIO!"* + se despeja el lote lateral!

---

### 🚐 Etapa 1 (`15% – 39%`) — *"Food Truck & Carpa de Barrio"* (Días 4–6)
- **Cómo se siente:** Ya tienes clientes fijos, vendes refrescos y cheeseburgers, y compraste un puesto metálico real con zona de picnic.
- **Visuales clave:**
  - Paredes de **chapa pintada crema y terracota** estilo Food Truck / contenedor moderno.
  - Suelo limpio de baldosas sencillas, estante con frascos de salsas y cartel pintado a mano.
  - En el terreno lateral aparecen **2 mesas de picnic de madera con sombrillas**, luces festivas colgadas entre postes y un pequeño estacionamiento de bicicletas.
  - **3 clientes sentados** disfrutando mientras el barrio cobra vida.
- **Evento especial que se desbloquea:** *Hora del Almuerzo* (oleada breve de pedidos sencillos que dan buenas propinas).

---

### 🍔 Etapa 2 (`40% – 69%`) — *"Diner del Barrio"* (Días 7–11)
- **Cómo se siente:** ¡Por fin tienes un local de ladrillo y cemento! La cocina ya luce profesional con campana extractora, tabla de picar, freidora y segunda plancha.
- **Visuales clave:**
  - Suelo ajedrezado clásico + paredes de azulejo con cenefa de madera.
  - Se construye la **barra lateral con 3 taburetes** y la mitad del comedor interior + patio empedrado frontal con jardineras.
  - Decoración de cocina profesional: riel de sartenes de cobre, reloj de pared, repisa de especias y ventanas cálidas.
  - **5–6 clientes** entre la barra y el patio.
- **Evento especial que se desbloquea:** *Pedido de Oficina* (3 comandas juntas con bono grupal en `$`).

---

### 🍕 Etapa 3 (`70% – 94%`) — *"Bistró de Moda & Terraza"* (Días 12–16)
- **Cómo se siente:** Tu restaurante es el favorito de la ciudad. El horno de pizza, la cafetera espresso y la rockola crean un ambiente vibrante.
- **Visuales clave:**
  - Comedor completo de madera cálida con **cabinas tapizadas en rojo**, rockola retro, mostrador de recepción con caja registradora clásica y lámparas colgantes.
  - **Terraza exterior ampliada** con **pérgola de madera**, luces de feria, letrero A-Frame en la acera y una **moto repartidora estacionada** afuera con el logo del local.
  - **8–9 clientes** incluyendo comensales VIP dorados.
- **Evento especial que se desbloquea:** *Visita del Crítico Gastronómico* (un cliente especial con sombrero y libreta: si le entregas perfecto y a tiempo, ganas **+$250 y +15% de propinas** todo el día siguiente).

---

### 👑 Etapa 4 (`95% – 100%`) — *"Imperio Burnout — Estrella Michelin ★★★"* (Día 17+)
- **Cómo se siente:** La gloria culinaria absoluta. Tu pequeño puesto de hamburguesas se convirtió en un icónico restaurante de esquina con prestigio internacional.
- **Visuales clave:**
  - **Remodelación de lujo:** Mesones con encimera de **mármol crema y bordes de latón dorado**, batería de ollas de cobre relucientes y placa dorada de **Estrella Michelin ★★★** en la pared principal.
  - **Entrada VIP de gala:** **Alfombra roja** desde la acera hasta la puerta, postes dorados con cordón de terciopelo rojo y faroles ornamentales.
  - **Jardín lateral de lujo:** Pequeña **fuente de piedra con agua**, setos recortados con flores, vitrina iluminada de postres/malteadas y **cartel luminoso cálido en el techo** (`BURNOUT KITCHEN ★★★`).
  - **12+ clientes** llenando cada mesa, cabina y terraza + clientes VIP tomando fotos con sus platos.
- **Recompensa al llegar al `100%`:** Trofeo de **Chef Leyenda**, certificado de campaña completada y modo libre infinito con tu Imperio al máximo.

---

## 🛍️ Catálogo Adicional de Expansiones Estéticas y Mejoras del Local (Contenido Extra)

Además de las 14 mejoras actuales de cocina/recetas, podemos ampliar la Tienda de Expansión en una segunda pestaña (**`DECORACIÓN Y LOCAL`**) para que el jugador personalice y potencie su negocio con mérito:

| Mejora del Local | Etapa Mínima | Costo | Efecto Visual 3D | Bono de Jugabilidad |
| :--- | :---: | :---: | :--- | :--- |
| **Toldo Reforzado y Luces** | Etapa 0 | `$400` | Reemplaza la lona vieja por toldo limpio + guirnaldas | `+10%` paciencia de clientes |
| **Mesa de Picnic + Sombrilla** | Etapa 1 | `$600` | Añade mesas exteriores y 2 clientes nuevos | `+$6` propina fija por plato |
| **Rockola Retro Musical** | Etapa 2 | `$950` | Instala la rockola luminosa en el salón | `+15%` paciencia en pedidos complejos |
| **Vitrina de Bebidas y Postres** | Etapa 2 | `$1,200` | Vitrina iluminada junto a la barra | Bebidas y malteadas pagan `+30%` |
| **Pérgola de Terraza con Flores** | Etapa 3 | `$1,800` | Techo de pérgola de madera + macetas colgantes | `+20%` probabilidad de clientes VIP |
| **Moto Repartidora Propia** | Etapa 3 | `$2,200` | Scooter estacionada en la acera frente al local | Desbloquea pedidos express con bono `+$40` |
| **Fuente de Piedra y Jardín** | Etapa 4 | `$2,800` | Fuente ornamental en el patio | Reduce penalización por demora un 50% |
| **Alfombra Roja y Placa ★★★** | Etapa 4 | `$3,500` | Alfombra roja, postes dorados y placa Michelin | **+35% ingresos totales** y prestigio máximo |

### 👥 Personal Contratable *(Opcional — Fase Avanzada del Negocio)*
Cuando tu local crece mucho (Etapa 3 y 4), contratar ayudantes hace que el caos de 11 recetas sea súper estratégico:
1. **Ayudante de Limpieza / Basura (`$1,600`):** Retira automáticamente platos quemados olvidados en la plancha para evitar incendios.
2. **Pinche de Picado (`$2,400`):** Al dejar un vegetal o papa en la tabla, lo pica automáticamente en 1.5s sin que tengas que quedarte haciendo clic.
3. **Mesero / Runner (`$3,200`):** Recoge cualquier plato terminado que dejes sobre la **isla central** y lo lleva automáticamente a la ventanilla de Entrega.

---

## 🎨 Prompts de Arte para Generar Referencias (`docs/evolucion/`)

> **Regla de coherencia:** Todos los prompts mantienen exactamente el estilo **warm matte low-poly toy diorama (*Overcooked / PlateUp!*)** de tu juego actual, con fondo gris neutro liso en los assets individuales para modelado limpio en Blender 5.3.

---

### A. 5 Vistas Maestras de Evolución (Cómo se ve el local completo en cada etapa)

#### Prompt A1 — Etapa 0 (0%): Puestico Callejero Humilde
```text
Isometric 3D low-poly stylized miniature diorama of a tiny humble wooden street burger stand on a small empty corner lot, Overcooked and PlateUp game art style. Small makeshift wooden counter booth with faded red-and-cream striped fabric tarp canopy held by four wooden poles, one compact charcoal grill with light smoke, stacked wooden crates, hand-painted chalkboard burger sign, two tiny plastic stools, bare dirt and patchy cobblestone empty lot beside it with a low wooden construction fence and a small "FOR EXPANSION" wooden sign, single warm hanging lightbulb, cozy warm golden matte lighting, soft ambient occlusion, miniature toy diorama look, no UI
```

#### Prompt A2 — Etapa 1 (20%): Food Truck & Patio Picnic
```text
Isometric 3D low-poly stylized miniature diorama of a cozy retro corner food truck burger stand with a small outdoor picnic patio, Overcooked and PlateUp art style. Warm terracotta-and-cream corrugated metal food truck kiosk with open serving window, striped awning, warm string lights strung to wooden posts, two wooden picnic tables with striped umbrellas and cute chibi customers eating, potted herbs and chalkboard menu, concrete sidewalk around it, warm golden afternoon matte shading, soft ambient occlusion, miniature toy diorama feel, no UI
```

#### Prompt A3 — Etapa 2 (50%): Diner Clásico del Barrio
```text
Isometric 3D low-poly stylized miniature cutaway diorama of a cozy neighborhood diner restaurant, Overcooked and PlateUp art style. Red-and-cream checkered kitchen floor, subway tile walls with warm wood trim, stainless steel exhaust hood, pass-through serving window, cozy side bar counter with three red bar stools, small cobblestone front patio with two bistro tables and flower boxes, cute low-poly customers dining, warm matte cozy lighting, soft ambient occlusion, no UI
```

#### Prompt A4 — Etapa 3 (80%): Bistró de Moda con Pérgola y Terraza
```text
Isometric 3D low-poly stylized miniature cutaway diorama of a bustling upscale neighborhood bistro restaurant with an expanded wood-paneled dining room and illuminated pergola terrace, Overcooked and PlateUp art style. Red retro diner booths, glowing vintage jukebox, brass cash register podium, wooden outdoor pergola draped in warm fairy lights and climbing greenery, delivery scooter parked outside on the sidewalk, cheerful chibi customers including a golden VIP guest, warm cozy matte lighting, soft ambient occlusion, no UI
```

#### Prompt A5 — Etapa 4 (100%): Imperio Burnout — Gran Bistró Estrella Michelin
```text
Isometric 3D low-poly stylized miniature cutaway diorama of a grand prestigious corner bistro restaurant with Michelin star luxury details, Overcooked and PlateUp art style. Cream marble and warm walnut kitchen counters with brass accents and copper pans, grand arched wooden entrance with red carpet and golden velvet stanchion ropes, warm glowing rooftop marquee sign reading "BURNOUT", lush outdoor terrace with stone water fountain, trimmed hedges and golden lanterns, full dining room with VIP guests and food critic, cozy warm golden matte lighting, soft ambient occlusion, miniature toy diorama masterpiece, no UI
```

---

### B. Prompts de Modelos 3D por Etapa (Para convertir a `.glb` en Blender)

#### 🏕️ Assets de Etapa 0 — Puestico Callejero

**Prompt B1 — Puesto de Madera Rústica + Toldo de Lona**
```text
3D game prop asset sheet of a humble low-poly wooden street food stall and makeshift canopy, Overcooked and PlateUp art style: weathered wooden plank counter with visible nails, four rustic wooden corner posts supporting a slightly saggy red-and-cream striped fabric tarp awning, hanging bare warm lightbulb on a black cord, chunky toy-like proportions, warm matte colors, isometric three-quarter view, isolated on plain solid neutral gray background
```

**Prompt B2 — Lote en Construcción / Expansión (Valla, Cartel, Cajas)**
```text
3D game prop asset sheet of low-poly restaurant expansion props, Overcooked and PlateUp art style: low rustic wooden picket construction fence section, wooden "COMING SOON / EXPANSION" hand-painted sign post, stack of wooden vegetable crates, two cheap colorful plastic street stools (red and blue), folding wooden menu chalkboard, chunky stylized geometry, warm matte shading, isometric views on plain solid neutral gray background
```

#### 🚐 Assets de Etapa 1 — Food Truck & Picnic

**Prompt B3 — Mesa de Picnic con Sombrilla a Rayas**
```text
3D game asset of a cute low-poly wooden outdoor picnic table with a large terracotta-and-cream striped patio umbrella mounted in the center, Overcooked and PlateUp art style. Chunky wooden planks, warm matte finish, soft beveled edges, isometric three-quarter view, isolated on plain solid neutral gray background
```

**Prompt B4 — Fachada Kiosco Food Truck (Chapa y Ventanilla)**
```text
3D game asset of a charming low-poly retro food truck serving wall and roof module, Overcooked and PlateUp art style. Cream and warm orange corrugated metal siding, rounded vintage serving hatch with wooden shelf, small hanging menu board, cute roof vent and warm spotlight lamps, matte hand-painted materials, isometric three-quarter view, isolated on plain solid neutral gray background
```

#### 🍕 Assets de Etapa 3 — Bistró de Moda & Terraza

**Prompt B5 — Pérgola de Terraza con Luces Cálidas y Enredaderas**
```text
3D game asset of a cozy low-poly wooden garden pergola for a restaurant terrace, Overcooked and PlateUp art style. Four chunky dark-wood posts with slatted wooden roof beams, warm glowing string bulbs draped across the beams, stylized green climbing vine leaves and small blossoms wrapped around two posts, warm matte finish, isometric three-quarter view, isolated on plain solid neutral gray background
```

**Prompt B6 — Vitrina Iluminada de Postres y Bebidas**
```text
3D game asset of a cute low-poly glass-and-wood restaurant pastry and dessert display counter, Overcooked and PlateUp art style. Warm wood base, angled glass display case glowing softly inside with miniature cakes, cupcakes and pies on two shelves, matte stylized shading, isometric three-quarter view, isolated on plain solid neutral gray background
```

#### 👑 Assets de Etapa 4 — Imperio Michelin 100%

**Prompt B7 — Entrada de Gala (Alfombra Roja, Postes Dorados y Placa Michelin)**
```text
3D game prop asset sheet of luxury restaurant VIP entrance props, Overcooked and PlateUp art style: plush red entrance carpet runner with gold trim, pair of chunky brass stanchion posts connected by a draped red velvet rope, ornate wall-mounted golden "3 STARS" Michelin award plaque, warm glowing brass wall sconce lantern, matte stylized materials, isometric views on plain solid neutral gray background
```

**Prompt B8 — Fuente Ornamental de Piedra para Patio de Lujo**
```text
3D game asset of a charming low-poly miniature tiered stone courtyard water fountain for a cozy upscale restaurant patio, Overcooked and PlateUp art style. Rounded warm beige stone basin, two sculpted tiers with stylized turquoise-blue water pool and gentle water arcs, small flower tufts around the stone base, matte toy-diorama shading, isometric three-quarter view, isolated on plain solid neutral gray background
```

**Prompt B9 — Cartel Luminoso Cálido de Techo ("BURNOUT ★★★")**
```text
3D game asset of a stylized low-poly vintage rooftop restaurant marquee sign, Overcooked and PlateUp art style. Chunky warm brass and dark-iron frame with warm glowing cream marquee panel, three golden embossed stars on top, decorative bulbs around the border, warm matte finish, isometric three-quarter view, isolated on plain solid neutral gray background
```

**Prompt B10 — Mesón de Lujo de Mármol y Latón (Upgrade Visual de Cocina)**
```text
3D game asset of a stylized low-poly luxury kitchen prep counter, Overcooked and PlateUp art style. Dark walnut wood cabinet doors with golden brass handles and trim, thick polished cream-white marble countertop with subtle warm veining, small hanging copper pan on side hook, chunky toy proportions, matte-satin shading, isometric three-quarter view, isolated on plain solid neutral gray background
```

---

### C. Personajes Especiales de Campaña

#### Prompt C1 — Crítico Gastronómico & Equipo de Cocina (Mesero y Pinche)
```text
3D character asset lineup of 3 cute stylized low-poly chibi restaurant characters matching Overcooked and PlateUp chunky proportions:
1. Distinguished Food Critic in burgundy tweed suit, round glasses, beret hat, holding a small notebook and pen.
2. Friendly Waiter / Server in crisp white shirt, red bow tie, black vest and apron holding a silver serving tray.
3. Cheerful Sous-Chef Helper in blue neckerchief, white apron and small chef cap holding a wooden chopping knife.
Warm matte toy-diorama colors, front and three-quarter views, isolated on plain solid neutral gray background
```

---

### D. Texturas Seamless de Evolución de Pisos (`assets/textures/`)

#### Prompt D1 — Suelo de Tierra / Grava y Cemento Gastado (Etapa 0)
```text
Seamless tileable top-down hand-painted stylized worn dirt lot and patchy old concrete ground texture for a cozy low-poly game, Overcooked style. Warm sandy brown packed earth with small scattered pebbles, tiny grass tufts at edges and cracked warm gray concrete patches, flat orthographic top-down view, matte finish, no shadows, seamless tiling
```

#### Prompt D2 — Tarima de Madera Rústica (Etapa 0 / 1)
```text
Seamless tileable top-down hand-painted stylized rustic wooden deck planks texture, Overcooked and PlateUp art style. Warm honey-brown weathered wooden boards with subtle grain, dark seams and tiny nail heads, cozy matte finish, flat orthographic top-down view, seamless tiling
```

#### Prompt D3 — Suelo de Mármol Crema y Borde Dorado (Etapa 4 — Lujo)
```text
Seamless tileable top-down hand-painted stylized luxury cream-and-warm-gold diamond marble floor tiles texture, Overcooked and PlateUp art style. Soft cream and champagne stone squares with subtle warm veining and tiny gold accent inlays at corners, satin-matte stylized finish, flat orthographic top-down view, seamless tiling
```

---

## ⚙️ Arquitectura Técnica Propuesta en Godot 4.8 (Para cuando tengas las imágenes)

1. **Escena modular `scenes/CareerVenueStages.tscn` + `scripts/CareerVenueStages.gd`:**
   - Detecta automáticamente `GameManager.is_career_mode()` y `GameManager.get_career_progress_percent()`:
     - **`0% – 14%` (Etapa 0):** Oculta `RestaurantEnvironment` completo, activa `Stage0_StreetStall` (tarima pequeña, toldo de lona, cajas, valla de expansión en el lote vacío, 2 clientes de pie).
     - **`15% – 39%` (Etapa 1):** Activa `Stage1_FoodTruck` (fachada metálica, 2 mesas picnic con sombrillas, luces festivas, 3 clientes).
     - **`40% – 69%` (Etapa 2):** Muestra la cocina completa clásica + barra y patio inicial (`Stage2_Diner`, 5 clientes).
     - **`70% – 94%` (Etapa 3):** Activa el `RestaurantEnvironment` completo + pérgola de terraza, vitrina de postres y scooter estacionada (`Stage3_Bistro`, 8 clientes).
     - **`95% – 100%` (Etapa 4):** Activa todos los adornos de lujo (`Stage4_Empire`): alfombra roja + postes dorados, fuente ornamental, cartel luminoso de techo, placa Michelin ★★★, encimeras de mármol y 12+ clientes celebrando.
   - En **Partida Rápida (Arcade)** sigue viéndose el restaurante completo + ciudad tal como hoy.
2. **Evento de Celebración al Subir de Etapa:**
   - Cuando compras una mejora en la Tienda que cruza el umbral (`15%`, `40%`, `70%` o `95%`), aparece un cartel festivo:
     > **🎉 ¡TU NEGOCIO SUBIÓ DE NIVEL!**  
     > *Puestico Callejero → Food Truck de Barrio*  
     > *"¡Tu local se amplió y llegaron nuevos clientes!"*
   - Y al pulsar **Abrir Día**, la cámara hace un paneo rápido mostrando tu local recién remodelado con confeti!
3. **Expansión opcional de Tienda (`Tab 1: Menú y Cocina` / `Tab 2: Local y Personal`):**
   - Permite comprar también las decoraciones de local y ayudantes (*Pinche, Mesero, Limpiador*), llevando el progreso total de la campaña de **14 → 22 hitos** si quieres una campaña aún más larga y profunda.
