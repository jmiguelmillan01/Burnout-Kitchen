# 🏙️ Burnout Kitchen — Prompts de Arte para Entorno de Ciudad Viva

> **Objetivo:** Eliminar por completo el fondo gris vacío alrededor del restaurante y rodear la cocina + comedor + patio con una **ciudad en miniatura estilo *Overcooked / PlateUp!*** con **edificios cálidos**, **carreteras con vehículos en movimiento**, **aceras con peatones caminando**, mobiliario urbano y árboles estilizados que se vean increíbles en las **4 vistas de cámara** (*Isométrica, Seguimiento, Frontal y Cenital*).

---

## 📁 Carpeta recomendada para guardar las imágenes
Guarda todas las imágenes que generes dentro de:
`docs/ciudad/`

Cuando las tengas listas, dímelo y las convertiré en modelos `.glb` en Blender (con ruedas separadas para carros y extremidades articuladas para peatones) e integraré el tráfico y los transeúntes animados en `scenes/CityEnvironment.tscn` + `scripts/CityEnvironment.gd`.

---

## 🎨 Regla de Estilo Visual (Coherencia con el Restaurante)
Para que la ciudad encaje al 100% con tu cocina y comedor actuales:
- **Estilo:** Low-poly chunky estilizado, diorama de juguete artesanal (*Overcooked 2*, *PlateUp!*, *Mini Motorways*).
- **Paleta:** Cálida y mate (terracota, ladrillo suave, crema, mostaza, verde salvia, madera, asfalto gris carbón cálido — **sin neones chillones ni brillos metálicos excesivos**).
- **Iluminación:** Tarde cálida acogedora con oclusión suave (SSAO) y luces cálidas en farolas y ventanas.
- **Fondo para assets individuales:** Fondo gris neutro liso (`plain solid neutral gray background`) para modelado limpio en Blender.

---

## 1. Vista Maestra del Entorno (Referencia de Composición)

### Prompt 1.1 — Diorama completo de esquina urbana alrededor del restaurante
```text
Isometric 3D low-poly stylized miniature city block surrounding a cozy corner diner restaurant, Overcooked and PlateUp game art style. Warm terracotta brick apartment buildings and cozy shops behind the restaurant, two-lane charcoal asphalt street wrapping around the front and left sides with painted white crosswalks and yellow dashed center line, chunky stylized colorful cars and a yellow taxi driving on the road, cute chibi low-poly pedestrians strolling along concrete sidewalks, warm glowing vintage streetlamps, stylized rounded trees, bus stop, warm golden late-afternoon matte lighting, soft ambient occlusion, cozy hand-painted miniature toy diorama feel, no UI, high detail 3D render
```

---

## 2. Edificios Low-Poly de Ciudad (Bloques de Fondo y Laterales)

> Estos edificios rodean el norte (`-Z`), el este (`+X`) y la acera de enfrente para que ninguna vista de cámara vuelva a mostrar espacio vacío.

### Prompt 2.1 — Panadería / Café Esquinero Vecino (2 pisos)
```text
3D game asset sheet of a cozy stylized low-poly 2-story corner bakery and cafe building, Overcooked and PlateUp art style. Warm cream stucco upper floor with wooden window shutters and flower boxes, terracotta brick ground floor with striped red-and-cream fabric awning, big warm glowing display window, dark wood door, pitched tiled roof with small brick chimney, chunky simplified geometry, matte hand-painted colors, front-three-quarter isometric view, isolated on plain solid neutral gray background, clean 3D modeling reference
```

### Prompt 2.2 — Edificio de Apartamentos de Ladrillo (3 pisos)
```text
3D game asset of a stylized low-poly 3-story classic brick city townhouse apartment building, Overcooked and PlateUp art style. Warm muted red-terracotta brick facade, cream stone window trims, warm glowing windows, small wrought-iron balconies with potted plants, flat roof with low parapet wall, wooden rooftop water tank and AC unit, chunky rounded low-poly edges, matte toy-diorama shading, isometric three-quarter view, isolated on plain solid neutral gray background
```

### Prompt 2.3 — Librería / Mini-Market Urbano (2 pisos)
```text
3D game asset of a charming stylized low-poly 2-story neighborhood bookstore and corner shop, Overcooked and PlateUp art style. Sage-green painted wooden storefront with big arched window showing colorful books and warm interior light, mustard-yellow striped awning, upper floor in warm sandstone plaster with small wooden balcony, hanging wooden shop sign, chunky toy-like proportions, matte stylized materials, isometric three-quarter view, isolated on plain solid neutral gray background
```

### Prompt 2.4 — Edificio Clásico de Oficinas / Reloj Urbano (3 pisos)
```text
3D game asset of a stylized low-poly 3-story warm ochre and cream city corner building with a small vintage clock facade and mansard dark-slate roof, Overcooked and PlateUp art style. Ground floor stone archway entrance with warm lantern lights, symmetrical glowing yellow windows, rooftop chimney and dormer windows, chunky simplified geometry, soft matte shaders, isometric three-quarter view, isolated on plain solid neutral gray background
```

---

## 3. Vehículos Low-Poly Animados (Carretera con Tráfico en Ambos Sentidos)

> Cada vehículo se modelará en Blender con **ruedas independientes** para que giren mientras avanzan por los carriles y con faros cálidos emisivos.

### Prompt 3.1 — Taxi Amarillo Retro
```text
3D game asset turnaround sheet of a cute chunky low-poly vintage yellow city taxi cab, Overcooked and PlateUp style. Rounded toy-like body, black-and-white checkered stripe along the side, glowing yellow TAXI roof sign, big expressive round headlights, dark tinted stylized windshield, chunky black tires with silver hubcaps, warm matte painted materials, side and three-quarter isometric views, isolated on plain solid neutral gray background
```

### Prompt 3.2 — Auto Compacto Urbano (Rojo / Azul / Menta)
```text
3D game asset sheet of 3 cute chunky low-poly compact city hatchback cars in warm retro colors (tomato red, sky blue, mint green), Overcooked and PlateUp art style. Toy-like rounded proportions, chrome bumpers, simple round headlights and red taillights, roof rack with small suitcase on one car, chunky wheels, matte painted finish, isometric three-quarter views, isolated on plain solid neutral gray background
```

### Prompt 3.3 — Camioneta de Repartos (Delivery Van)
```text
3D game asset of a cute chunky low-poly retro delivery van / food supply truck, Overcooked and PlateUp style. Warm cream and terracotta-orange two-tone paint, rounded front cab, boxy cargo rear with simple bakery/pizza emblem on the side, round glowing headlights, chunky wheels, matte toy-diorama look, three-quarter isometric view, isolated on plain solid neutral gray background
```

### Prompt 3.4 — Autobús Urbano Estilizado
```text
3D game asset of a cute chunky low-poly city transit bus, Overcooked and PlateUp art style. Rounded retro silhouette, warm teal-blue and cream two-tone body, row of warm lit side windows, glowing destination sign above the windshield, chunky wheels, simplified toy proportions, matte hand-painted shading, three-quarter isometric view, isolated on plain solid neutral gray background
```

### Prompt 3.5 — Scooter / Moto Repartidora
```text
3D game asset of a cute chunky low-poly retro mint-green delivery scooter with a red insulated pizza delivery box mounted on the back and a chibi rider wearing a helmet, Overcooked and PlateUp art style. Rounded toy proportions, round headlight, chunky tires, matte materials, three-quarter isometric view, isolated on plain solid neutral gray background
```

---

## 4. Peatones / Transeúntes Animados (Caminando por las Aceras)

> Se modelarán en Blender con el **mismo rig articulado** del chef (`BodyRoot`, `HeadGroup`, `FootL`, `FootR`, `HandL`, `HandR`) para que caminen con balanceo y pasos reales por la acera frente al restaurante.

### Prompt 4.1 — Hoja de Peatones Urbanos (4 personajes distintos)
```text
3D character asset lineup of 4 cute stylized low-poly chibi city pedestrians standing in front and three-quarter views, Overcooked and PlateUp art style, matching chunky proportions with big round head, simple dot eyes, stubby arms and legs:
1. Office commuter in navy blazer, tie, holding a brown briefcase.
2. Woman in warm mustard coat and scarf holding two colorful shopping bags.
3. Casual student in coral hoodie, beanie, and green backpack holding a takeaway coffee cup.
4. Cheerful older gentleman in tweed jacket, flat cap, and striped scarf.
Warm matte toy-diorama colors, isolated on plain solid neutral gray background, clean 3D modeling reference
```

### Prompt 4.2 — Peatón Paseando Mascota (Detalle de Vida Urbana)
```text
3D character asset of a cute stylized low-poly chibi city walker in a denim jacket walking a chunky low-poly corgi dog on a leash, Overcooked and PlateUp art style. Rounded toy proportions, warm matte colors, simple expressive features, isometric three-quarter view, isolated on plain solid neutral gray background
```

---

## 5. Mobiliario Urbano, Señalización y Parque

### Prompt 5.1 — Set de Mobiliario de Calle (Farola, Semáforo, Hidrante, Buzón)
```text
3D game prop asset sheet of stylized low-poly city street props, Overcooked and PlateUp art style: vintage dark-iron curved streetlamp with warm glowing glass lantern, chunky 3-light traffic signal pole, classic red fire hydrant, rounded blue mailbox, crosswalk pedestrian sign, metal street trash bin, matte hand-painted colors, arranged neatly in isometric three-quarter views on plain solid neutral gray background
```

### Prompt 5.2 — Parada de Autobús, Banca y Kiosco Urbano
```text
3D game prop asset sheet of stylized low-poly sidewalk furniture, Overcooked and PlateUp art style: cozy wooden-and-glass city bus stop shelter with small bench and route map poster, wooden slatted park bench with dark iron armrests, small red-and-cream newspaper/flower kiosk stand, metal bicycle rack with one pastel bicycle, chunky toy-diorama geometry, matte shading, isolated on plain solid neutral gray background
```

### Prompt 5.3 — Árboles Urbanos y Jardineras de Acera
```text
3D game prop asset sheet of stylized low-poly city trees and greenery, Overcooked and PlateUp art style: 3 chunky rounded leafy street trees in warm spring-green and autumn-gold tones with simple brown trunks and square stone tree grates, trimmed low boxwood hedge segments, corner stone planter with small colorful flowers, matte toy-diorama aesthetic, isolated on plain solid neutral gray background
```

---

## 6. Texturas Seamless de Ciudad (Suelo y Carreteras)

### Prompt 6.1 — Textura Seamless de Asfalto Urbano con Carriles
```text
Seamless tileable top-down hand-painted stylized asphalt road texture for a low-poly cozy city game, Overcooked style. Warm dark charcoal-gray matte asphalt with subtle painterly brush variation and tiny speckles, crisp faded yellow dashed center lane line, soft curbs on edges, completely flat orthographic top-down view, no shadows, seamless tiling
```

### Prompt 6.2 — Textura Seamless de Acera Urbana (Losas de Concreto Cálido)
```text
Seamless tileable top-down hand-painted stylized city sidewalk pavement texture, Overcooked and PlateUp style. Warm light-beige and soft-gray concrete sidewalk slabs arranged in a clean grid with subtle beveled seams and warm cozy tones, matte finish, completely flat orthographic top-down view, no perspective distortion, seamless tiling
```

### Prompt 6.3 — Textura Seamless de Césped de Parque Estilizado
```text
Seamless tileable top-down hand-painted stylized lush park grass texture for a cozy low-poly diorama game, Overcooked style. Warm sage and olive-green matte painterly grass tufts with subtle tonal variation and tiny clover hints, flat orthographic top-down view, no harsh shadows, seamless tiling
```

---

## 🗺️ Plan de Integración Técnica en Godot (Cuando tengas las imágenes en `docs/ciudad/`)

1. **Conversión en Blender 5.3 (`assets/models/city_*.glb`):**
   - `city_building_bakery.glb`, `city_building_apartments.glb`, `city_building_bookstore.glb`, `city_building_clock.glb`
   - `city_car_taxi.glb`, `city_car_red.glb`, `city_car_blue.glb`, `city_van_delivery.glb`, `city_bus.glb`, `city_scooter.glb` (con nodos de ruedas `WheelFL/FR/RL/RR` para rotación real)
   - `city_ped_commuter.glb`, `city_ped_shopper.glb`, `city_ped_student.glb`, `city_ped_elder.glb`, `city_dog_corgi.glb` (con rig articulado `BodyRoot/HeadGroup/FootL/FootR/HandL/HandR` para caminata con paso y rebote)
   - `city_streetlamp.glb`, `city_traffic_light.glb`, `city_bus_stop.glb`, `city_bench.glb`, `city_hydrant.glb`, `city_mailbox.glb`, `city_tree_green.glb`, `city_tree_autumn.glb`, `city_hedge.glb`
2. **Distribución Espacial (cero fondo vacío en las 4 vistas de cámara):**
   - **Borde Sur (`z = +8.5` a `+14.5`):** Acera delantera con farolas, parada de bus y peatones caminando + **Avenida principal de 2 carriles** (tráfico yendo de Oeste→Este y Este→Oeste) + fila frontal baja de árboles/parque para no tapar la cámara.
   - **Borde Oeste (`x = -8.0` a `-14.0`):** Acera lateral izquierda con peatones y cafetería + **Calle transversal de 2 carriles** con cruce peatonal (cebra) y semáforo en la esquina suroeste (`x = -10.5, z = +10.5`).
   - **Borde Norte (`z = -4.5` a `-14.0`) y Este (`x = +11.0` a `+18.0`):** Acera trasera y manzana de **edificios urbanos cálidos** (Panadería, Apartamentos de ladrillo, Librería, Edificio del Reloj) con ventanas iluminadas, callejón y árboles que cierran por completo el horizonte.
3. **Animación Viva (`scripts/CityEnvironment.gd`):**
   - **Sistema de tráfico fluido:** 6–8 vehículos recorriendo los carriles en bucle suave, reduciendo velocidad / frenando en el cruce o al acercarse a otro auto, con ruedas girando y suave vibración de motor.
   - **Peatones paseando:** 6–8 personajes articulados caminando por las aceras en ambos sentidos, con pasos sincronizados (`FootL/FootR`, balanceo de brazos y rebote de cuerpo), y algunos deteniéndose un momento frente al cartel del restaurante.
   - **Ambiente vivo:** Semáforos alternando luz verde/amarilla/roja y farolas con halo cálido suave que mantiene el estilo mate acogedor sin sobreexponer la cocina.
