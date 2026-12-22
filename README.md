# 🍔 Burnout Kitchen

> Juego 3D de cocina frenética low-poly estilo *Overcooked* y *PlateUp!*, desarrollado en **Godot 4.8 (Forward Plus + Jolt Physics)** con **115 modelos 3D artesanales en Blender 5.3** y **Modo Carrera con evolución visual del local en 5 etapas**.

![Godot 4.8](https://img.shields.io/badge/Godot-4.8%20Forward%2B-478cbf?logo=godotengine&logoColor=white)
![Blender 5.3](https://img.shields.io/badge/Blender-5.3%20GLB-f5792a?logo=blender&logoColor=white)
![GDScript](https://img.shields.io/badge/GDScript-Typed-2ea44f)
![Assets](https://img.shields.io/badge/3D%20Models-115%20GLB-e06c38)
![Version](https://img.shields.io/badge/Release-v3.0%20Windows%20x64-2ea44f?logo=windows)

---

## ⬇️ Descargar y Jugar (Windows 64-bit)

No necesitas tener Godot instalado para jugar:

1. Descarga el paquete listo para jugar: **[BurnoutKitchen_Windows_x64.zip (v3.0)](https://github.com/jmiguelmillan01/Burnout-Kitchen/raw/main/release/BurnoutKitchen_Windows_x64.zip)**
2. Descomprime el archivo `.zip`.
3. Ejecuta **`BurnoutKitchen.exe`** *(ejecutable único autocontenido con todos los modelos 3D, texturas y audio embebidos)*.

---

## ✨ Características Principales

- **4 cocinas jugables** con diseños dinámicos de estaciones y dificultad progresiva.
- **11 recetas completas** con múltiples estaciones de preparación (*Plancha, Tabla de Picar, Freidora, Horno de Pizza, Cafetera Espresso y Licuadora de Malteadas*).
- **5 modos de juego** combinables con cualquier cocina y dificultad, con récords persistentes por modo y nivel (`user://burnout_save.cfg`).
- **Clientes VIP dorados (`×2 pts` y `+15s` / `+16s` extra)** y sistema de **rachas / combos** hasta `×2.0` con confeti 3D y popups flotantes.
- **4 vistas de cámara suaves** (*Frontal, Seguimiento, Cenital y 3/4 Isométrica*) + zoom con rueda del ratón.
- **Chef articulado low-poly** con animación de zancada, *squash & stretch*, partículas de polvo y *Dash* direccional.
- **Restaurante y ciudad viva alrededor de la cocina:**
  - Comedor cálido con mesas, cabinas, barra, patio exterior y **6 clientes animados** que celebran tus entregas.
  - Barrio urbano completo con **12 edificios**, avenidas de doble carril, **semáforos sincronizados**, **10 vehículos con ruedas giratorias** y **8 peatones articulados** (incluido un paseador con su perrito Corgi).
- **Audio completo:** música de cocina dinámica (se acelera en los últimos segundos y al subir oleadas) + 12 efectos de sonido (plancha, picado, campana, alerta, pasos, dash, reloj).

---

## 🎮 Modos de Juego

### ★ Modo Carrera *(Tu Negocio — 0% a 100% con Evolución Física en 5 Etapas)*
Empieza desde cero el **Día 1** en un humilde **Puestico Callejero** con 1 sola Plancha, suelo de madera/tierra, toldos de lona y un lote vacío con vallas de madera y letrero *"EXPANSION"*. Cumple metas diarias de ventas, gana dinero (`$`) con cada entrega y racha, y compra **20 desbloqueos permanentes** organizados por pestañas en la **Tienda de Expansión**:
- **10 expansiones de menú y estaciones** (*Refrescos, Queso, 2ª Plancha, Tabla de Picar + Verduras, Freidora, Hot Dog, Cafetera Espresso, Horno de Pizza, Pepperoni y Malteadas*).
- **3 renovaciones de local y lujo** (*Pérgola + Vitrina de Postres*, *Fuente Ornamental del Patio* y *Gala 3 Estrellas Michelin* con suelo de mármol dorado, mesones de mármol/nogal, alfombra roja, marquesina iluminada y placa dorada).
- **4 mejoras de chef y cocina** (*Zapatillas Turbo*, *Cuchillo de Maestro*, *Fuego de Precisión* y *Estrella Michelin & VIP*).
- **3 empleados reales con IA en cocina** (*Asistente de Limpieza* que recoge comida quemada, *Sous-Chef* que pica automáticamente en la tabla y *Mesero Runner* que entrega platos terminados desde la Isla Central).
- **5 Etapas visuales progresivas del negocio:**
  1. `0% – 14%`: **Puestico Callejero** *(toldos rústicos, banquitos plásticos, lote de tierra y valla de expansión)*.
  2. `15% – 39%`: **Food Truck & Patio Picnic** *(fachada de food truck, cubierta de madera y mesas picnic con sombrillas)*.
  3. `40% – 69%`: **Diner del Barrio** *(suelo ajedrezado, cocina cerrada, barra y patio frontal)*.
  4. `70% – 94%`: **Gran Bistró Urbano** *(salón completo, pérgola con luces, vitrina de postres, scooter repartidora y Crítico Gastronómico)*.
  5. `95% – 100%`: **Imperio Burnout ★★★** *(mármol con vetas doradas, mesones de lujo, fuente ornamental, alfombra roja, marquesina y placa 3 Estrellas Michelin)*.

### ▶ Partida Rápida *(5 Modos Arcade)*

| Modo | Reglas |
| :--- | :--- |
| **★ Clásico** | Turno de `2:00` min para sumar el mayor puntaje, lograr hasta 3 estrellas y batir tu récord. |
| **♥ Infinito *(Supervivencia)*** | Sin límite de tiempo. Empiezas con **3 vidas (`♥ ♥ ♥`)** y subes de **oleada** cada 4 pedidos entregados; la velocidad aumenta progresivamente hasta quedarte sin vidas. |
| **⏱ Rush *(Contrarreloj)*** | Empiezas con solo **45 segundos**. Cada entrega suma **`+8s`** (**`+16s`** si es VIP) y cada pedido expirado resta **`-5s`**. |
| **⚡ Caos** | Turno de `2:00` min con **eventos sorpresa cada 22s**: *Llegó un Autobús* (+3 comandas), *Fuego al Máximo* (cocina/quema `×1.8`), *Hora Feliz* (`×2` puntos) y *Lluvia VIP*. |
| **∞ Zen *(Práctica)*** | Sin reloj final, sin pedidos expirados, sin penalizaciones y la comida **nunca se quema**. Ideal para practicar las 11 recetas. |

Todos los modos pueden jugarse en 3 dificultades: **Tranquilo**, **Normal** y **¡Burnout!** (`×1.25` puntos).

---

## 🍳 Niveles y Recetas

| Nivel | Cocina | Recetas disponibles |
| :---: | :--- | :--- |
| **1** | **Food Truck** | Hamburguesa Clásica · Cheeseburger · Refresco |
| **2** | **Burger & Fries** | Hamburguesa Deluxe · Cheeseburger · Papas Fritas · Hot Dog · Ensalada |
| **3** | **Pizzería** | Pizza Margarita · Pizza Pepperoni · Ensalada · Café Espresso |
| **4** | **Gran Bistró** | Burger Deluxe · Papas Fritas · Pizza Pepperoni · Hot Dog · Malteada · Café · Ensalada |

---

## 🕹️ Controles

| Acción | Control |
| :--- | :--- |
| **Mover al chef** | `W A S D` o Flechas (relativo a la cámara activa) |
| **Coger / Dejar / Picar / Cocinar / Entregar / Tirar** | `Clic Izquierdo` *(o `E` / `Espacio`)* |
| **Dash / Sprint rápido** | `Clic Derecho` o `Shift` |
| **Cambiar vista de cámara** | `C`, `Tab` o botón en el HUD |
| **Zoom de cámara** | Rueda del ratón |
| **Pausa / Volver** | `ESC` o `P` |

---

## 🗂️ Estructura del Proyecto

```text
Burnout Kitchen/
├── project.godot              # Configuración Godot 4.8 (Forward Plus, Jolt Physics, InputMap)
├── scenes/
│   ├── MainMenu.tscn          # Menú principal 3D + pantalla "Prepara tu Turno", Cómo Jugar y Opciones
│   ├── Main.tscn              # Cocina principal, iluminación mate SSAO y cámara multi-vista
│   ├── Player.tscn            # Chef articulado con detección inteligente estilo Overcooked
│   ├── Station.tscn           # 22 tipos de estaciones interactivas con pistas 3D y barras de progreso
│   ├── FoodItem.tscn          # 24 tipos de ítems y ensamblado flexible de platos y pizzas
│   ├── HUD.tscn               # Comandas 2D, reloj/puntaje, vidas/oleadas, eventos de Caos y pausa
│   ├── RestaurantEnvironment.tscn  # Comedor, barra, patio y clientes animados
│   └── CityEnvironment.tscn   # Ciudad low-poly, carreteras, edificios, tráfico y peatones
├── scripts/
│   ├── GameManager.gd         # Autoload global: 5 modos, 4 niveles, 11 recetas, VIP, combos y guardado
│   ├── Main.gd                # Layout por nivel, 4 vistas de cámara, flecha guía, confeti y audio
│   ├── Player.gd              # Movimiento relativo, Dash, rig procedural y targeting de esquinas
│   ├── Station.gd             # Lógica de cocción, freidora, horno, picado, bebidas, entrega y basura
│   ├── FoodItem.gd            # Máquina de estados de ingredientes y renderizado 3D modular
│   ├── HUD.gd                 # Gestión de interfaz, tarjetas de pedidos, pausa y fin de turno
│   ├── MainMenu.gd            # Lógica del menú principal, selección de partida y opciones
│   ├── RestaurantEnvironment.gd # Animación y celebración de clientes del comedor
│   ├── CityEnvironment.gd     # Tráfico en 4 carriles, semáforos y caminata articulada de peatones
│   └── CareerVenueStages.gd   # Evolución física del local (5 etapas 0%->100%) e IA de personal contratado
├── assets/
│   ├── models/                # 115 modelos 3D low-poly (.glb) exportados desde Blender 5.3
│   ├── textures/              # 11 texturas seamless (suelo ajedrezado, madera, adoquín, tierra, mármol, ciudad)
│   ├── ui/icons/              # 43 iconos 2D transparentes para comandas y HUD
│   ├── audio/                 # 13 pistas y efectos de sonido (.wav)
│   └── materials/             # Materiales compartidos (.tres)
└── docs/                      # GDD, guías de recetas y prompts de arte de referencia
```

---

## 🚀 Cómo Ejecutar el Proyecto

1. Instala **Godot Engine 4.x** *(desarrollado y probado en Godot 4.8 Forward Plus)*.
2. Clona el repositorio:
   ```bash
   git clone https://github.com/jmiguelmillan01/Burnout-Kitchen.git
   ```
3. Abre **Godot**, haz clic en **Importar** y selecciona el archivo `project.godot`.
4. Presiona **`F5`** (o el botón **Play**) para iniciar desde `scenes/MainMenu.tscn`.

---

## 📄 Documentación Adicional

- [Especificación técnica y GDD](burnout_kitchen_especificaci_n_t_cnica_y_gdd.md)
- [Catálogo de recetas y contenido](docs/RECETAS_Y_CONTENIDO.md)
- [Prompts de arte base](docs/PROMPTS_ARTE.md)
- [Prompts de expansión de recetas](docs/PROMPTS_EXPANSION_RECETAS.md)
- [Prompts de ambientación del restaurante](docs/PROMPTS_AMBIENTACION_RESTAURANTE.md)
- [Prompts de entorno de ciudad viva](docs/PROMPTS_CIUDAD_ENTORNO.md)
- [Plan maestro y prompts de evolución del Modo Carrera](docs/EVOLUCION_LOCAL_CARRERA.md)
