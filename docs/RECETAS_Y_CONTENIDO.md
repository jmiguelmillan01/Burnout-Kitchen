# Burnout Kitchen — Biblia de Recetas, Mecánicas y Expansión de Contenido

Este documento define cómo escalar **Burnout Kitchen** desde el MVP de hamburguesas hasta un juego profundo, variado y rejugable estilo *Overcooked 2* / *PlateUp!*, rompiendo el bucle repetitivo mediante **nuevas acciones de cocina**, **25 recetas**, **eventos dinámicos** y **5 niveles progresivos**.

---

## 1. Nuevas Estaciones y Mecánicas (Romper la Monotonía)

La clave para que el juego no se sienta repetitivo no es solo agregar más ingredientes, sino **variar qué hace el jugador con ellos**:

| Estación | ID sugerido | Mecánica / Verbo | Tiempo | Riesgo / Caos |
| :--- | :--- | :--- | :---: | :--- |
| **Tabla de Picar** | `CHOPPING_BOARD` | Dejar ingrediente crudo y hacer **clic repetido / mantener** para picarlo (animación de cuchillo + partículas). | `2.5s` | Ocupa al chef físicamente (no es automático). |
| **Freidora** | `FRYER` | Acepta papas cortadas, pollo o aros de cebolla. Se cocina solo con burbujas de aceite. | `4.5s` listo / `8.5s` quemado | Si se quema, echa humo negro y ensucia la cesta. |
| **Horno** | `OVEN` | Hornea platos ya armados crudos (pizzas, lasaña, sándwiches calientes). | `6.0s` listo / `10.5s` quemado | Puerta cerrada: debes recordar qué metiste dentro. |
| **Licuadora / Batidora** | `BLENDER` | Acepta leche + fruta/chocolate para hacer malteadas o batidos. | `3.5s` | No se quema, pero bloquea la licuadora hasta vaciarla. |
| **Cafetera** | `COFFEE_MACHINE` | Clic para iniciar extracción de café espresso en taza. | `2.5s` | Pedido rápido para intercalar mientras se asa la carne. |
| **Fregadero** | `SINK` | En niveles avanzados, los platos entregados vuelven **sucios** y debes lavarlos antes de reusarlos. | `2.5s` | Si te quedas sin platos limpios, se frena toda la cocina. |
| **Extintor** | `EXTINGUISHER` | Objeto agarrable para apagar incendios si algo supera los 12s en plancha/freidora. | `1.5s` | Evita que el fuego se propague a mesones vecinos. |

---

## 2. Catálogo Completo de 25 Recetas

### A. Hamburguesas Gourmet (6 recetas)
| # | Receta | Ingredientes y Preparación | Puntos | Paciencia |
| :-: | :--- | :--- | :---: | :---: |
| 1 | **Hamburguesa Clásica** | `Plato` + `Pan` + `Carne (Plancha)` | `100` | `35s` |
| 2 | **Cheeseburger** | `Plato` + `Pan` + `Carne (Plancha)` + `Queso` | `140` | `40s` |
| 3 | **Hamburguesa Deluxe** | `Plato` + `Pan` + `Carne (Plancha)` + `Queso` + `Lechuga (Picada)` + `Tomate (Picado)` | `220` | `48s` |
| 4 | **Doble Burnout** | `Plato` + `Pan` + `2× Carne (Plancha)` + `2× Queso` + `Tocino (Plancha)` | `290` | `52s` |
| 5 | **Pollo Crispy Burger** | `Plato` + `Pan` + `Pollo (Picado → Freidora)` + `Lechuga (Picada)` | `210` | `46s` |
| 6 | **Veggie Burger** | `Plato` + `Pan` + `Lechuga (Picada)` + `Tomate (Picado)` + `Cebolla (Picada)` + `Queso` | `180` | `42s` |

### B. Diner y Comida Rápida (5 recetas)
| # | Receta | Ingredientes y Preparación | Puntos | Paciencia |
| :-: | :--- | :--- | :---: | :---: |
| 7 | **Perro Caliente Clásico** | `Plato` + `Pan Hot Dog` + `Salchicha (Plancha)` | `110` | `34s` |
| 8 | **Perro Caliente Especial** | `Plato` + `Pan Hot Dog` + `Salchicha (Plancha)` + `Queso` + `Cebolla (Picada)` | `185` | `44s` |
| 9 | **Papas Fritas** | `Plato` + `Papa (Picada → Freidora)` | `135` | `36s` |
| 10 | **Papas Supremas (Loaded)** | `Plato` + `Papa (Picada → Freidora)` + `Queso` + `Tocino (Plancha)` | `225` | `48s` |
| 11 | **Nuggets de Pollo** | `Plato` + `Pollo (Picado → Freidora)` | `150` | `38s` |

### C. Pizzas y Horno (4 recetas)
| # | Receta | Ingredientes y Preparación | Puntos | Paciencia |
| :-: | :--- | :--- | :---: | :---: |
| 12 | **Pizza Margarita** | `Masa` + `Salsa de Tomate` + `Queso` → **Horno (6s)** → `Plato` | `220` | `50s` |
| 13 | **Pizza Pepperoni** | `Masa` + `Salsa de Tomate` + `Queso` + `Pepperoni` → **Horno (6s)** → `Plato` | `260` | `54s` |
| 14 | **Pizza Vegetariana** | `Masa` + `Salsa de Tomate` + `Queso` + `Tomate (Picado)` + `Cebolla (Picada)` → **Horno** | `265` | `56s` |
| 15 | **Sándwich Club Tostado** | `Pan de Molde` + `Queso` + `Tocino (Plancha)` + `Tomate (Picado)` → **Plancha/Horno** | `195` | `44s` |

### D. Ensaladas y Wraps (3 recetas — sin fuego o preparación rápida)
| # | Receta | Ingredientes y Preparación | Puntos | Paciencia |
| :-: | :--- | :--- | :---: | :---: |
| 16 | **Ensalada Fresca** | `Plato` + `Lechuga (Picada)` + `Tomate (Picado)` | `120` | `32s` |
| 17 | **Ensalada César con Pollo** | `Plato` + `Lechuga (Picada)` + `Pollo (Plancha)` + `Queso` | `210` | `46s` |
| 18 | **Wrap / Taco de Carne** | `Tortilla` + `Carne (Plancha)` + `Lechuga (Picada)` + `Tomate (Picado)` | `200` | `45s` |

### E. Bebidas y Postres (5 recetas — ritmo rápido entre cocciones)
| # | Receta | Ingredientes y Preparación | Puntos | Paciencia |
| :-: | :--- | :--- | :---: | :---: |
| 19 | **Refresco Frío** | `Dispensador de Bebidas` (entrega directa) | `70` | `24s` |
| 20 | **Café Espresso** | `Cafetera (2.5s)` (entrega directa) | `85` | `26s` |
| 21 | **Malteada de Fresa** | `Leche` + `Fresa (Picada)` → **Licuadora (3.5s)** | `145` | `36s` |
| 22 | **Malteada de Chocolate** | `Leche` + `Chocolate` → **Licuadora (3.5s)** | `140` | `36s` |
| 23 | **Helado Sundae** | `Vaso de Helado` + `Fresa (Picada)` o `Chocolate` | `120` | `30s` |

### F. Pedidos Especiales / VIP (2 tipos de evento)
| # | Tipo | Regla Especial | Recompensa |
| :-: | :--- | :--- | :--- |
| 24 | **Combo Familiar** | Pide **2 ítems ligados** en la misma comanda (ej. `Cheeseburger` + `Papas Fritas` o `Pizza` + `Refresco`). Se completan entregando ambos antes de que acabe la barra. | `320–400 pts` + sube racha `+2` |
| 25 | **Crítico Gastronómico (VIP)** | Aparece 1 vez por turno con tarjeta dorada y paciencia más corta (`-20%`). Exige un plato gourmet (Deluxe, Doble Burnout o Pizza). | **Puntos ×2** + **`+15 seg`** al reloj del turno |

---

## 3. Eventos Dinámicos Durante el Turno

Para que ningún turno de 2 minutos se sienta igual que el anterior:

1. **🔥 Hora Pico (últimos 35 segundos):** los pedidos llegan un 25% más rápido, la música sube de ritmo y todas las entregas dan **+25% extra**.
2. **⭐ Especial del Día (cada 40s):** una receta aleatoria queda marcada con estrella dorada en el HUD; entregarla otorga **`+60 pts` de propina**.
3. **🚒 Incendio en Cocina:** si dejas algo quemado más de `12s` en plancha/freidora, aparece fuego animado que inutiliza la estación hasta apagarlo con el extintor (o esperar 10s).
4. **🍽️ Pila de Platos Sucios (Nivel 2+):** los platos regresan sucios a una esquina de la ventanilla; lavarlos en el fregadero mantiene tu flujo vivo.
5. **📦 Pedido Exprés de Bebidas:** llegan 2 bebidas seguidas con paciencia corta (20s) que te obligan a usar el **Dash** mientras vigilas la plancha.

---

## 4. Hoja de Ruta por 5 Niveles / Cocinas

| Nivel | Nombre | Tamaño | Estaciones Nuevas | Recetas Activas | Giro de Diseño |
| :---: | :--- | :---: | :--- | :--- | :--- |
| **1** | *Food Truck Clásico* | `8×6 m` | Plancha, Queso, Bebidas | Clásica, Cheeseburger, Refresco | Cocina abierta actual, ideal para aprender. |
| **2** | *Burger & Fries Diner* | `9×7 m` | **Tabla de Picar**, **Freidora** | Deluxe, Papas, Perro Caliente, Ensalada, Nuggets | Isla central de armado con 2 tablas de picar. |
| **3** | *Pizzería en Llamas* | `9×7 m` | **Horno**, **Fregadero** | Pizzas (Margarita, Pepperoni, Veg), Refresco | Platos sucios + gestión del horno lento. |
| **4** | *Bistró Hora Pico* | `10×7 m` | **Licuadora**, **Cafetera** | Wraps, Club Sándwich, Malteadas, Café, Ensalada César | Cocina dividida con pasillo estrecho (usa el Dash). |
| **5** | *Infierno Michelin* | `10×8 m` | **Todas + Extintor** | Catálogo completo + Combos + Crítico VIP | Cinta transportadora o eventos aleatorios cada 30s. |

---

## 5. Arquitectura Recomendada en Godot 4 (Escalable sin Reescribir Código)

Para soportar 25+ recetas sin llenar `FoodItem.gd` de `if/elif`, conviene migrar a un sistema **dirigido por datos (`Resource`)**:

### 5.1. Recurso `IngredientData.gd` (`scripts/data/IngredientData.gd`)
```gdscript
class_name IngredientData
extends Resource

@export var id: String = ""                 # ej. "meat_cooked", "lettuce_chopped", "fries"
@export var display_name: String = ""
@export var icon: Texture2D
@export var model_scene: PackedScene
@export var can_chop: bool = false
@export var chopped_result_id: String = ""  # ej. "lettuce_raw" -> "lettuce_chopped"
@export var cook_station: String = ""       # "GRILL", "FRYER", "OVEN", "BLENDER"
@export var cooked_result_id: String = ""
@export var burnt_result_id: String = ""
@export var cook_time: float = 4.0
@export var burn_time: float = 8.0
```

### 5.2. Recurso `RecipeData.gd` (`scripts/data/RecipeData.gd`)
```gdscript
class_name RecipeData
extends Resource

@export var id: String = ""                        # ej. "BURGER_DELUXE"
@export var display_name: String = ""
@export var icon: Texture2D
@export var required_ingredients: Array[String] = [] # ej. ["bun", "meat_cooked", "cheese", "lettuce_chopped", "tomato_chopped"]
@export var requires_plate: bool = true
@export var requires_oven_after_assembly: bool = false
@export var base_points: int = 150
@export var patience_seconds: float = 40.0
@export var unlocked_level: int = 1
```

### 5.3. Cómo funciona el plato dinámico (`PlateContainer`)
* Un plato guarda simplemente `var contents: Array[String] = []` (ej. `["bun", "meat_cooked", "cheese"]`).
* Al añadir cualquier ingrediente, `RecipeDatabase.match_recipe(contents)` busca si existe una `RecipeData` cuyos `required_ingredients` coincidan exactamente (sin importar el orden en que los apilaste!).
* Si coincide, el plato muestra el nombre y el modelo final del platillo y ya puede entregarse en `DELIVERY`.
* ¡Agregar la receta #26 toma **30 segundos**: solo crear un archivo `.tres` con su lista de ingredientes, icono y puntaje!

---

## 6. Checklist de Assets para Expansión (Blender + Iconos 2D)

### Modelos 3D nuevos en Blender (`assets/models/`)
* **Estaciones:** `chopping_board_station.glb`, `fryer_station.glb`, `pizza_oven.glb`, `sink_station.glb`, `blender_station.glb`, `coffee_machine.glb`.
* **Ingredientes crudos / procesados:** `lettuce_raw.glb`, `lettuce_chopped.glb`, `tomato_raw.glb`, `tomato_chopped.glb`, `potato_raw.glb`, `fries_cooked.glb`, `sausage.glb`, `hotdog_bun.glb`, `bacon_strip.glb`, `chicken_piece.glb`, `pizza_dough.glb`, `pizza_cooked.glb`, `milkshake_cup.glb`, `coffee_mug.glb`.
* **Extras:** `dirty_plate.glb`, `fire_extinguisher.glb`.

### Prompt listo para generar los nuevos iconos 2D (`1:1`, mismo estilo que tu hoja actual)
```text
2D game UI icon sheet arranged in a clean 4x4 grid on a pure solid white background, flat stylized cartoon diner aesthetic with bold dark brown outlines and soft highlights matching Overcooked:
Row 1: chopped green lettuce, sliced red tomato, sliced purple onion, crispy bacon strips.
Row 2: golden french fries in red box, classic hot dog with mustard, crispy chicken nuggets, raw potato.
Row 3: margherita pizza slice, pepperoni pizza, fresh green salad bowl, toasted club sandwich.
Row 4: pink strawberry milkshake with whipped cream, hot espresso coffee mug, soapy dirty plate, red fire extinguisher.
Crisp centered icons with generous spacing between each icon for easy slicing, vibrant warm palette, no text.
```

---

## 7. Orden Sugerido de Implementación (Siguiente Sprint)
1. **Refactor Data-Driven (`RecipeData` + `IngredientData`)** — base limpia para escalar sin bugs.
2. **Tabla de Picar + Lechuga y Tomate** — activa inmediatamente *Hamburguesa Deluxe*, *Veggie Burger* y *Ensalada Fresca* (usando incluso la lechuga y tomate que ya tienes en `docs/modelos/3D_burger_toppings_and_drink_2b10e2d6.jpg`!).
3. **Freidora + Papas Fritas y Pollo Crispy** — añade un segundo tipo de cocción paralela.
4. **Selector de Niveles (Nivel 1 y Nivel 2)** en el Menú Principal + **Fregadero de Platos Sucios** en Nivel 2.
5. **Horno + Pizzas + Eventos de Crítico VIP** para el Nivel 3.
