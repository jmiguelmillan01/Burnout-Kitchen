# Burnout Kitchen — Especificación Técnica y GDD (MVP)

## 1. Visión General
* **Título:** Burnout Kitchen
* **Género:** Simulador de cocina caótico / Arcade contrarreloj (estilo *Overcooked* / *PlateUp!*).
* **Motor:** Godot 4.3+ (GDScript con tipado estático).
* **Arte:** 3D *Low-Poly* estilizado (modelado en Blender y exportado a `.glb`).
* **Objetivo del MVP:** Un nivel jugable de principio a fin con bucle completo: recibir pedido $\rightarrow$ cocinar $\rightarrow$ armar plato $\rightarrow$ entregar $\rightarrow$ sumar puntos (con penalización por quemar comida o perder clientes).

---

## 2. Estructura de Carpetas del Proyecto
```text
burnout_kitchen/
├── project.godot
├── assets/
│   ├── models/          # Archivos .glb exportados desde Blender
│   ├── audio/           # Efectos de sonido (plancha, campana, alerta)
│   └── materials/       # Materiales rápidos para placeholders
├── scenes/
│   ├── Main.tscn        # Nivel principal, cámara, iluminación y cuadrícula
│   ├── Player.tscn      # Cocinero controlable
│   ├── Station.tscn     # Escena base (o variantes) para mesones y estaciones
│   ├── FoodItem.tscn    # Ingredientes y platos apilables
│   └── HUD.tscn         # Interfaz de pedidos, puntaje y reloj
└── scripts/
    ├── GameManager.gd   # Autoload / estado global (puntaje, tiempo, pedidos)
    ├── Player.gd        # Movimiento y lógica de interacción
    ├── Station.gd       # Lógica de dispensadores, plancha, armado, entrega y basura
    ├── FoodItem.gd      # Estado del ingrediente (crudo, cocido, quemado) y receta
    └── HUD.gd           # Actualización visual de pedidos y barras de paciencia
```

---

## 3. Controles y Configuración (`project.godot`)
Configurar en el `InputMap`:
* `move_up`: `W` / Flecha Arriba
* `move_down`: `S` / Flecha Abajo
* `move_left`: `A` / Flecha Izquierda
* `move_right`: `D` / Flecha Derecha
* `interact`: `E` / `Espacio` (agarrar, soltar, colocar en estación o interactuar)

**Escala del mundo:** `1 unidad de Godot = 1 metro`. La cocina base se diseña sobre una cuadrícula de **8x6 metros**.

---

## 4. Mecánicas del MVP

### 4.1. Jugador (`Player.tscn`)
* **Nodo raíz:** `CharacterBody3D`.
* **Movimiento:** Desplazamiento fluido en 8 direcciones con rotación suave hacia la dirección de movimiento.
* **Detección:** Un `RayCast3D` frontal (longitud ~1.1m) que detecta la estación (`Station`) que el jugador tiene justo enfrente.
* **Sostener objetos:** Un nodo `HoldPoint` (`Marker3D`) ubicado al frente del jugador donde se posiciona visualmente el `FoodItem` que lleva en las manos.
* **Resaltado (opcional pero recomendado):** Mostrar un indicador visual o borde en la estación actualmente apuntada.

### 4.2. Ingredientes y Estados (`FoodItem.gd`)
Tipos de ítems iniciales:
* `PLATE` (Plato limpio)
* `BUN` (Pan de hamburguesa)
* `MEAT` (Carne con estados: `RAW` $\rightarrow$ `COOKED` $\rightarrow$ `BURNT`)
* `BURGER` (Plato armado con `PLATE` + `BUN` + `MEAT_COOKED`)

### 4.3. Estaciones de Cocina (`Station.gd`)
Cada estación puede tener un `@export var station_type: StationType` (Enum):
1. **`DISPENSER_BUN` / `DISPENSER_MEAT` / `DISPENSER_PLATE`:** Si el jugador tiene las manos vacías y presiona `interact`, genera el ítem correspondiente y se lo entrega.
2. **`COUNTER` (Mesón de armado):**
   * Permite dejar o recoger cualquier ítem.
   * **Regla de ensamblaje:** Si hay un `PLATE` sobre el mesón (o en la mano del jugador) y se combina con `BUN` o `MEAT_COOKED`, los ingredientes se apilan sobre el plato. Cuando el plato tiene `BUN` + `MEAT_COOKED`, se marca como pedido completo (`BURGER`).
3. **`GRILL` (Plancha):**
   * Solo acepta `MEAT` en estado `RAW`.
   * Al colocar la carne, inicia un temporizador con barra de progreso 3D (o `SubViewport` / `Sprite3D`):
     * **0 a 4 segundos:** Se cocina $\rightarrow$ cambia a `COOKED` (color marrón).
     * **4 a 8 segundos:** Alerta visual/parpadeo $\rightarrow$ al llegar a 8s cambia a `BURNT` (color negro, inservible).
4. **`DELIVERY` (Ventanilla de entrega):**
   * Al entregar un plato armado, consulta al `GameManager` si coincide con algún pedido activo.
   * Si coincide: elimina el pedido más antiguo igual, suma puntos (ej. `+100` + bono por tiempo restante) y desaparece el plato.
   * Si no coincide o está quemado: sonido de error / penalización (`-25` puntos).
5. **`TRASH` (Basurero):**
   * Destruye inmediatamente el ítem que el jugador tenga en la mano (útil para deshacerse de carne quemada).

### 4.4. Sistema de Pedidos y Turno (`GameManager.gd` y `HUD.gd`)
* **Duración del turno:** 2 minutos (120 segundos) con pantalla de fin de turno y botón de *Reintentar*.
* **Generación de pedidos:** Cada 10–12 segundos aparece una tarjeta de pedido en la parte superior del HUD (máximo 4 activos a la vez).
* **Paciencia:** Cada pedido tiene una barra de tiempo (ej. 35 segundos). Si llega a 0, el pedido se pierde y resta `-50` puntos.

---

## 5. Pipeline de Blender a Godot (Reemplazo de Placeholders)

> **Regla de oro:** Primero construye y prueba toda la lógica con `BoxMesh` de colores en Godot. Cuando el bucle sea divertido, reemplaza solo los meshes por tus `.glb`.

### Lista de Modelos MVP (Estilo *Low-Poly*)
1. `counter_base.glb` (1m x 1m x 0.9m de alto)
2. `grill_station.glb` (misma base con plancha metálica arriba)
3. `trash_bin.glb` (cubo de basura)
4. `chef_player.glb` (personaje estilizado con gorro de chef y manos flotantes sin rig complejo)
5. `plate.glb` (plato)
6. `bun.glb` (pan de hamburguesa)
7. `meat_patty.glb` (carne — el código cambia su material entre cruda, cocida y quemada)

### Configuración de Exportación en Blender
* **Origen (`Origin`):** Colocar siempre en la base inferior central (`0, 0, 0`) para que cada objeto apoye exacto sobre el piso o mesón.
* **Transformaciones:** Aplicar siempre `Ctrl + A` $\rightarrow$ *All Transforms* antes de exportar.
* **Formato:** `File > Export > glTF 2.0 (.glb)` marcando **Selected Objects**.
* **Destino:** Guardar directamente en `assets/models/`.

---

## 6. Hoja de Ruta (Fases de Desarrollo)
* **Fase 1 (MVP Funcional):** Generar estructura en Antigravity, probar movimiento, plancha, armado, entrega y HUD con cubos de colores.
* **Fase 2 (Arte 3D):** Modelar las 7 piezas base en Blender e importarlas a Godot.
* **Fase 3 (*Juice* y Feedback):** Añadir humo/partículas en la plancha, sonido de chisporroteo, campana de entrega, temblor de cámara al quemar algo y animaciones simples de rebote (Tweens) al agarrar objetos.
* **Fase 4 (Expansión):** Agregar queso, lechuga, perros calientes, bebidas y un segundo nivel con obstáculos o cinta transportadora.