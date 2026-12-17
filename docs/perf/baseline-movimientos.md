# Movimientos dinámica — Medición de rendimiento (antes / después)

Comparativa del pase **Movimientos dinámica**: la versión que cargaba **todo el
histórico** de golpe (`feat/perf-v1`) frente a la **carga por ventana de meses**
(`feat/movimientos-dinamica`).

Guion completo en `docs/perf/guia-instruments.md`. Medir siempre en **Release**
(`Product > Profile`, ⌘I), en el **iPhone físico**, con **5.000 movimientos**
sembrados (Ajustes → Debug → "Generar 5.000 de prueba"; persisten entre builds).

## Entorno de la medición

- **Dispositivo:** _(p. ej. iPhone 17 Pro Max, iOS 26.x)_ — `TODO`
- **Build:** Release · **Movimientos sembrados:** `TODO` (debería ser 5.000)
- **Fecha:** `TODO`

---

## Escenario C — Movimientos (lo que cambia este pase)

Plantilla **Animation Hitches** (o Core Animation). Acciones: scroll rápido
arriba→abajo de la lista 3–5 s cada uno, luego escribir en el buscador.

| Métrica | Antes (`feat/perf-v1`, carga todo) | Después (`feat/movimientos-dinamica`) |
|---|---|---|
| Filas agrupadas en la 1.ª pantalla | `TODO` (≈ histórico completo) | `TODO` (≈ 1 mes) |
| `GroupByDay` peor caso (ms) | `TODO` | `TODO` |
| `MovFilter` peor caso (ms) | _(no existía)_ | `TODO` |
| FPS mínimo durante scroll | `TODO` | `TODO` |
| Dropped frames (nº o %) | `TODO` | `TODO` |

## Escenario A — Arranque en frío (secundario)

Plantilla **App Launch**. Matar la app y abrirla desde el icono.

| Métrica | Antes | Después |
|---|---|---|
| Tiempo a primer frame (ms) | `TODO` | `TODO` |
| `AppInit` (ms) | `TODO` | `TODO` |

---

## Criterios de aceptación

- [ ] La primera pantalla de Movimientos agrupa **~1 mes** (decenas de filas), no 5.000.
- [ ] `MovFilter` + `GroupByDay` por defecto son **claramente menores** que el
      `GroupByDay` del baseline (que agrupaba todo el histórico).
- [ ] Scroll **sin caídas de FPS** perceptibles ni frames rojos sostenidos.
- [ ] (Con filtro activo) el modo "todo el histórico" no introduce un hang notable;
      si `MovFilter` se dispara, es candidato a empujar el texto al `#Predicate`
      (optimización futura, fuera de este pase).

## Conclusión

`TODO` — rellenar tras medir: ¿se cumplen los criterios? ¿queda algún cuello?
Si todo OK → merge `feat/movimientos-dinamica` → `feat/perf-v1` → `main`.
