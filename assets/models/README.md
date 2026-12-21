# Modelos 3D (.glb) — Burnout Kitchen

Coloca aquí los archivos `.glb` exportados desde Blender siguiendo la convención del GDD:

1. `counter_base.glb` (1m x 1m x 0.9m de alto)
2. `grill_station.glb` (1m x 1m x 0.9m con plancha metálica arriba)
3. `trash_bin.glb` (cubo de basura)
4. `chef_player.glb` (personaje estilizado con gorro de chef y manos flotantes)
5. `plate.glb` (plato)
6. `bun.glb` (pan de hamburguesa)
7. `meat_patty.glb` (carne — el código cambia su material entre `mat_meat_raw.tres`, `mat_meat_cooked.tres` y `mat_meat_burnt.tres`)

## Exportación desde Blender
- **Origen (`Origin`):** Base inferior central `(0, 0, 0)`.
- **Transformaciones:** `Ctrl + A` -> *All Transforms* antes de exportar.
- **Formato:** `File > Export > glTF 2.0 (.glb)` con **Selected Objects** activado.

## Reemplazo en Godot
Cada escena (`Player.tscn`, `Station.tscn`, `FoodItem.tscn`) agrupa sus placeholders bajo un nodo `Visuals` para que puedas reemplazar únicamente los meshes por tus `.glb` sin tocar la lógica ni las colisiones.
