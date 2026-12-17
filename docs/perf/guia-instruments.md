# Guía de medición con Instruments — Porky

Pasos para capturar y medir el rendimiento de Porky en tu iPhone real, utilizando las herramientas de Instruments de Xcode.

---

## 1. Preparación

### Conectar el iPhone y configurar Xcode

1. Conecta tu iPhone a la Mac mediante USB.
2. En Xcode, ve a **Window > Devices and Simulators**, verifica que el iPhone aparezca bajo **Connected Devices** y está de confianza.
3. En el selector de destino de Xcode (arriba, al lado del play), cambia de Simulator a tu **iPhone**.

### Generar datos de prueba

**Importante:** el seeder de Debug solo existe en builds Debug. Los datos persisten en el iPhone entre builds, así que la siembra se hace **una sola vez en un build Debug**, y luego se reutilizan en Release/Profile:

1. Abre Xcode y ve a **Product > Scheme > Edit Scheme**.
2. En la pestaña **Run** → select **Build Configuration**, elige temporalmente **Debug**.
3. Ve a **Product > Run** (`⌘R`) para ejecutar Porky en modo Debug en el iPhone.
4. Una vez abierta la app, ve a **Ajustes → Debug** (esta sección solo aparece en builds Debug).
5. Toca **"Generar 5.000 de prueba"** y espera al mensaje de confirmación.
6. Los 5.000 movimientos están ahora guardados en el iPhone y **persistirán en siguientes builds**.
7. Para limpiar entre ejecuciones, usa **"Borrar todos los movimientos"** (también en Ajustes → Debug).

### Compilar en modo Release (Profile)

Una vez hayas sembrado los datos:

1. Abre Xcode y ve a **Product > Scheme > Edit Scheme**.
2. Ve a la pestaña **Run** → select **Build Configuration**, elige **Release** (para que las optimizaciones del compilador estén activadas y las medidas sean realistas).
3. Cierra y ve a **Product > Profile** (`⌘I`).
4. Se abrirá Instruments; **mantén tu iPhone conectado** durante toda la sesión. Los datos sembrados siguen disponibles en el iPhone.

---

## 2. Escenario A — Arranque en frío (App Launch)

**Objetivo:** medir que el tiempo desde que toca el icono hasta el primer frame sea **< ~500 ms**, sin bloqueos en el hilo principal.

### Pasos

1. Cierra Instruments (si está abierta) y regresa a Xcode.
2. Ve a **Product > Profile** (`⌘I`) para abrir Instruments de nuevo.
3. En el **template selector**, busca y elige **App Launch**.
4. En Instruments, verás el timeline del profiler.

### Capturar el arranque

1. En el iPhone, **mata la app completamente** (desliza hacia arriba desde la multitarea o desde Ajustes → General → Gestor de aplicaciones).
2. En Instruments, **pulsa el botón de grabar** (círculo rojo, arriba a la izquierda).
3. **Abre la app en el iPhone** desde el icono home.
4. Espera a que aparezca la pantalla principal. Cuando veas que ya está completamente cargada, **detén la grabación** (pulsa el círculo rojo otra vez).

### Analizar los resultados

- El **tiempo total hasta primer frame** debe ser leído directamente desde las **métricas de App Launch** (fases de lanzamiento / "Time to First Frame"), **NO desde el signpost `AppInit`**. El signpost `AppInit` termina antes de que el primer frame se renderice.
- En el timeline, busca el **signpost `AppInit`** (barra de color entre eventos) para medir **solo** el tiempo de inicialización de la store (creación del ModelContainer + seedIfNeeded) dentro de `init()`. Úsalo para ver cuánto del lanzamiento se gasta en esa porción, pero entiende que termina antes de que la UI aparezca.
- Objetivo: **tiempo a primer frame < ~500 ms**.
- Si ves picos de CPU después del signpost o jank visible, anótalo también (puede indicar trabajo en el hilo principal que debería ser async).

---

## 3. Escenario B — Resumen (Time Profiler + Hangs Detection)

**Objetivo:** medir que los cambios de mes no causen **hangs** (congelaciones) en el hilo principal, con duración **< ~100 ms** en el peor caso.

### Pasos

1. Regresa a Xcode y abre **Product > Profile** (`⌘I`) otra vez.
2. En el **template selector**, elige **Time Profiler**.
3. Una vez que Instruments esté abierto, asegúrate de que el **carril Hangs** está visible (ve a la barra de herramientas superior de Instruments y comprueba que hay un carril llamado "Main Thread Hangs" o similar; si no, añádelo desde el inspector).

### Capturar el cambio de mes repetido

1. Abre Porky en el iPhone (debería estar en la pantalla **Resumen** o Resume).
2. En Instruments, **pulsa grabar**.
3. En el iPhone, en la pantalla de Resumen, **toca el botón ‹ › (flecha izquierda/derecha) unas 5–10 veces seguidas**, cambiando entre meses (por ejemplo, junio, mayo, abril, etc.).
4. Cuando termines, **detén la grabación**.

### Analizar los resultados

- En el timeline, **localiza los intervalos de signpost `SummaryCalc`**. **Nota:** espera 2 o más intervalos `SummaryCalc` por cada cambio de mes, ya que `ResumenView` calcula tanto el resumen del mes actual como el del anterior. Suma/inspecciona todos juntos en lugar de asumir que un solo intervalo representa el coste total.
- Para cada intervalo `SummaryCalc`, comprueba:
  - **Duración:** ¿cuánto tarda el recálculo (en ms)?
  - **Correlación con Hangs:** ¿aparece un pico de "Main Thread Hangs" al mismo tiempo? ¿es visible una congelación en el iPhone?
  - **CPU:** ¿sube el uso de CPU durante el signpost?
- Objetivo: cambio de mes **sin hang**, y el signpost `SummaryCalc` **< ~100 ms** en el hilo principal.
- Si ves un hang, anótalo: puede significar que el cálculo debe ser async o que se está haciendo I/O en el hilo principal.

---

## 4. Escenario C — Movimientos (Animation Hitches / Core Animation)

**Objetivo:** medir que el scroll y las animaciones mantengan **120 fps sin hitches**, incluso con 5.000 movimientos.

### Pasos

1. Regresa a Xcode y abre **Product > Profile** (`⌘I`) de nuevo.
2. En el **template selector**, elige **Animation Hitches** (o **Core Animation** si no aparece Animation Hitches; ambas miden el rendimiento de frames).

### Capturar scroll y búsqueda

1. Abre Porky en el iPhone y ve a la pantalla **Movimientos** (Transactions o lista).
2. En Instruments, **pulsa grabar**.
3. En el iPhone, realiza estas acciones **en orden y de forma fluida:**
   - **Scroll rápido hacia arriba** (desde el final de la lista hacia el inicio) — mantén durante 3–5 segundos.
   - **Scroll rápido hacia abajo** (regresa al final) — otros 3–5 segundos.
   - **Abre el buscador** (si hay una barra de búsqueda) y **empieza a escribir** (p. ej., "compra", "comida") para filtrar.
   - Observa cómo se actualiza la lista mientras escribes.
4. Cuando termines, **detén la grabación**.

### Analizar los resultados

- En el timeline, **localiza los intervalos de signpost `GroupByDay`** (se ejecuta cuando se agrupa la lista por día).
- Para cada intervalo:
  - **Duración:** ¿cuánto tarda el agrupamiento?
  - **Frame drops:** ¿hay barras rojas (dropped frames) en el carril de Core Animation?
  - **FPS:** ¿se mantiene a 120 fps o cae por debajo?
- Objetivo: **120 fps sin hitches**, incluso durante el scroll y la búsqueda.
- Si ves caídas de FPS o frames rojos, anótalo junto con la duración del signpost `GroupByDay` (puede ser que el agrupamiento bloquee el hilo principal).

---

## 5. Qué pasarle a Claude

Cuando hayas capturado los tres escenarios, reúne la siguiente información y comparte con Claude:

### Datos por escenario

- **Escenario A (App Launch):**
  - Tiempo total hasta primer frame (ms).
  - Duración del signpost `AppInit` (ms).
  - ¿Hay trabajo en el hilo principal después del signpost?

- **Escenario B (Resumen):**
  - Duración del signpost `SummaryCalc` en cada cambio de mes (ms).
  - ¿Hay hangs detectados? ¿Duración y frecuencia?
  - Picos de CPU observados (%).

- **Escenario C (Movimientos):**
  - Duración del signpost `GroupByDay` (ms).
  - Dropped frames observados (número o %).
  - FPS mínimo alcanzado durante scroll.

### Entregar evidencia

- **Números anotados:** copiados directamente de Instruments (no estimaciones).
- **Capturas de pantalla:** del timeline de Instruments mostrando los signposts y los problemas detectados (hangs, caídas de FPS, CPU).
- **(Opcional) Archivo `.trace`:** exporta la sesión desde Instruments (**File > Save As**) y adjúntalo si la captura es difícil de explicar por texto.

Con esta información, Claude puede:
1. Identificar el cuello real (¿dónde está la mayoría del tiempo?).
2. Proponer optimizaciones específicas (threading, caching, algoritmo, etc.).
3. Medir antes/después de cada cambio para validar que la optimización funciona.

---

## Notas adicionales

- **Release vs. Debug:** siempre perfila en Release (`Product > Profile`, no `Product > Run`). Los builds Debug tienen overhead de logs y no son representativos.
- **iPhone real:** es importante medir en el iPhone físico, no en el simulador, porque el hardware es diferente y los resultados del simulador no reflejan el rendimiento real.
- **Limpieza entre pruebas:** si quieres repetir un escenario desde cero, usa "Borrar todos los movimientos" en Ajustes → Debug, genera los 5.000 de nuevo, y repite la captura.
- **Signposts en el código:** los signposts (`AppInit`, `SummaryCalc`, `GroupByDay`) están definidos en el código y emiten eventos en Instruments. Si no los ves, comprueba que el build es Release y que el iPhone está conectado.
