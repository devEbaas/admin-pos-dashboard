# Rediseño móvil — plan de implementación

Diseño de referencia: canvas "Absolute Admin Mobile — Rediseño" (https://claude.ai/artifact/F1MNZBYan3DGggjETZRFBV). Navegación elegida: **opción D, burbuja de app + tabs flotantes**.

Este plan cambia el aspecto y la navegación. No cambia datos, endpoints ni reglas: las specs `00`–`14` siguen mandando en qué se muestra y qué se llama. Donde el plan contradice una spec en algo visual (título del login, "menú" lateral), se actualiza la spec en la fase 7.

## Decisiones fijas

- **Solo modo oscuro.** No hay tema claro, igual que la web.
- **Sin Drawer.** Dentro de una app manda la barra flotante. "Todas las apps" se abre con la burbuja.
- **Los colores no salen de las pantallas.** Las pantallas usan `Theme.of`, el `ThemeExtension` y los widgets de `widgets/`. Ninguna pantalla escribe un `Color(0x…)`.
- **El acento sigue viniendo del API** (`app.accent`). A nivel plataforma (login, huella, hub) se usa el azul de marca.
- **Las animaciones respetan "reducir movimiento"** (`MediaQuery.disableAnimationsOf`). Con eso activo todo aparece en su estado final.
- **Fuentes empaquetadas como assets** (Space Grotesk, Inter, JetBrains Mono). No se usa `google_fonts` en tiempo de ejecución: la app no debe depender de la red para pintar su tipografía, y así las capturas de prueba salen con texto real.

## Tabs por app

La barra no es fija: se arma con las `sections` de cada app.

| Tab | Aparece si la app tiene | Contenido |
|---|---|---|
| Resumen | siempre | [02](02-resumen.md) |
| Negocios / Negocios y cajas | `businesses` o `comanda-businesses` | [03](03-negocios.md) / [05](05-comanda-negocios.md) y sus detalles |
| Licencias | `license-requests`, `offline-licenses` o `generate-key` | Control segmentado con las que tenga: Solicitudes [07](07-solicitudes-licencia.md), Offline [08](08-licencias-offline.md), Generar [09](09-generar-clave.md) |
| Leads | `demo-requests` | [10](10-demos.md) |
| Más | siempre | Métricas [12](12-metricas.md) si tiene `metrics`; Cotizaciones web [11](11-cotizaciones.md), Administradores [13](13-administradores.md) y Configuración [14](14-configuracion.md); Cambiar de app; Cerrar sesión |

Con esto POS tiene 5 tabs, Comanda 5 (Licencias con Offline y Generar) y Agro 2 (Resumen y Más). La burbuja de la izquierda siempre muestra la `letter` de la app con su acento.

Desde el hub, Cotizaciones, Administradores y Configuración se abren como pantallas apiladas sin barra, con botón de volver.

---

## Fase 0 — Preparación

**Objetivo:** dejar listo lo que todas las fases usan.

- Rama `feat/mobile-redesign` desde `main`.
- `assets/fonts/`: Space Grotesk (500, 600, 700), Inter (400, 500, 600, 700), JetBrains Mono (500, 600), declaradas en `pubspec.yaml`. Licencias OFL en `assets/fonts/LICENSES/`.
- `assets/brand/`: marca de circuito en SVG (copiada de `src/assets/logo-icon.png`, redibujada en vectores) y PNG 1024 para el splash nativo.
- Dependencias: `flutter_native_splash` (dev), `flutter_svg`. No se agregan paquetes de estado ni de navegación: se queda `ChangeNotifier` + `AppScope`.
- Generar las capturas actuales como línea base antes de tocar nada.

**Listo cuando:** `flutter analyze` limpio y la app corre igual que hoy.

## Fase 1 — Tokens y tema

**Archivos:** `lib/theme/tokens.dart` (nuevo), `lib/theme/motion.dart` (nuevo), `lib/theme/app_theme.dart`.

- `AppColors`: fondo `#0B0F15`, superficie `#121821`, superficie elevada `#1A212C`, borde `#1F2733`, borde fuerte `#273141`, texto `#EEF2F7`, texto 2 `#B4BFCE`, secundario `#8E9AAD`, marca `#1C7FC4`, plataforma `#3D9BE9`, éxito `#4FE09A`, peligro `#FF9384`.
- `AppPalette extends ThemeExtension`: `accent`, `tint` (acento al 14 %), `ring` (30 %), `glass` y los de estado. Con `lerp` para que el cambio de app anime el color.
- `Motion`: `enter` 550 ms, `fast` 180 ms, `ease = Cubic(.2, .8, .2, 1)`, `spring = Cubic(.3, 1.35, .5, 1)`, `stagger` 55 ms. Un helper `Motion.of(context)` devuelve `Duration.zero` cuando reducir movimiento está activo.
- `buildTheme()`: `ColorScheme.dark` armado a mano (no `fromSeed`), `TextTheme` con Space Grotesk en display/headline/title y Inter en body/label, inputs rellenos de 16 de radio, cards sin elevación, `PageTransitionsTheme` propio (fase 6).
- `accentTheme()` también actualiza `AppPalette`, no solo `primary`.

**Listo cuando:** la app arranca oscura con las tipografías nuevas aunque las pantallas sigan con su layout viejo.

## Fase 2 — Componentes

**Archivos:** `lib/widgets/` dividido por tipo. `ui.dart` queda como barrel que exporta todo, así los imports de las pantallas no cambian.

| Archivo | Widgets |
|---|---|
| `cards.dart` | `AppCard` (escala 0.97 al presionar), `InfoCard` reescrito encima de `AppCard`, `StatTile`, `ListGroup` + `ListRow` (filas con divisor) |
| `buttons.dart` | `PrimaryButton`, `GhostButton`, `IconCircleButton`, todos de 44 px de alto como mínimo |
| `fields.dart` | `LabeledField` reestilado (borde y halo de acento con foco), `SearchField`, `MonoField` para hardware ID |
| `badges.dart` | `StatusBadge` con tonos `accent`, `success`, `danger`, `neutral` y punto |
| `segmented.dart` | `SegmentedTabs` con indicador que se desliza (`AnimatedAlign` + `Motion.spring`) |
| `feedback.dart` | `AppToast` (sale de arriba, reemplaza los `SnackBar`), `EmptyState`, `ErrorText` con Reintentar, `SectionLabel` (mayúsculas 11 px) |
| `reveal.dart` | `Reveal(index:)`: sube 14 px y aparece con retraso `index × stagger`. Se anima una sola vez por montaje |
| `brand_mark.dart` | `BrandMark(size:)` y `BrandMark.animated()` para el splash |

- Se mantienen nombres y firmas públicas (`InfoCard`, `StatusBadge`, `LabeledField`, `Muted`, `EmptyText`, `PageScroll`, `confirm`, `showSheet`, `showSecret`) para que las pantallas compilen sin cambios. Las pantallas se pasan a los widgets nuevos en la fase 5.
- `PageScroll` gana `padding.bottom` = alto de la barra + margen, para que el último elemento no quede tapado.
- `confirm` y `showSheet` usan una hoja inferior oscura con esquinas de 28 en lugar del `AlertDialog` de Material.

**Listo cuando:** todas las pantallas actuales se ven con tarjetas, badges y campos nuevos sin haber tocado su código.

## Fase 3 — Navegación: shell con la barra D

**Archivos:** `lib/navigation/app_tabs.dart` (nuevo), `lib/widgets/floating_tab_bar.dart` (nuevo), `lib/widgets/app_header.dart` (nuevo), `lib/app_model.dart`, `lib/screens/shell.dart`.

- `enum AppTab { overview, businesses, licenses, leads, more }` y `List<AppTab> tabsFor(Json app)`, que aplica la tabla de arriba. Es una función pura y lleva prueba unitaria.
- `AppModel`:
  - Reemplaza el `stack` único por `AppTab tab` + una pila de `Place` por tab (`Map<AppTab, List<Place>>`). Así cada tab recuerda dónde estaba.
  - `openApp(slug)` va a Resumen y limpia las pilas. `selectTab(tab)`: si ya estás en ese tab, regresa a su raíz (como iOS).
  - `openPlace` se conserva para los enlaces de Resumen ("Ver" → Licencias), traduciendo el lugar a tab + segmento.
  - Las pantallas de plataforma abiertas desde el hub van en una pila propia, sin tabs.
- `Shell`:
  - `Scaffold(extendBody: true)`, cuerpo con `IndexedStack` de un `Navigator` por tab (conserva el scroll y el estado de cada uno).
  - Encabezado `AppHeader`: chip de la app (letra, nombre, chevron que abre el hub) y campana. En pantallas de detalle, botón de volver y título.
  - Abajo, un degradado del fondo de 150 px para que el contenido se funda bajo la barra.
  - Back de Android con `PopScope`: primero saca de la pila del tab; en la raíz de un tab que no es Resumen, va a Resumen; en Resumen, va al hub.
- `FloatingTabBar` (variante D):
  - Burbuja de 60 px con la `letter` y anillo del acento → `openPlace('hub')`.
  - Cápsula de vidrio (`BackdropFilter` blur 22 dentro de `ClipRRect`) con un ícono por tab y la barrita de 16 × 3 px bajo el activo, que crece con `Motion.spring`.
  - `Semantics(selected:, label:)` en cada tab, área táctil de 52 × 52 y `HapticFeedback.selectionClick()` al cambiar.
  - Respeta el `SafeArea` inferior: 20 px sobre el borde, o sobre el indicador de gestos.
- Se borra `AppDrawer`.

**Listo cuando:** se puede ir de POS a Comanda y Agro con la burbuja, cada tab conserva su posición, Agro muestra 2 tabs y el back de Android sigue el orden de arriba.

## Fase 4 — Splash y acceso

**Archivos:** `flutter_native_splash.yaml`, `lib/screens/intro.dart` (nuevo), `lib/screens/login.dart`, `lib/screens/lock.dart`, `lib/main.dart`.

- **Splash nativo** (Android 12+ e iOS): fondo `#0B0F15` y la marca estática. Es lo que se ve mientras arranca el motor.
- **Intro animada** en Flutter, que reemplaza el `CircularProgressIndicator` de `_gate` mientras `!model.ready`:
  - El círculo entra con escala y giro, los trazos del circuito se dibujan con `PathMetric.extractPath`, aparecen los nodos y luego "Absolute Admin" y "ABSOLUTE SYSTEMS".
  - Dura entre 1.2 s y 2.6 s: termina cuando acaba la animación **y** `boot()` ya volvió. Un toque la salta.
  - Con reducir movimiento se muestra el cuadro final y se pasa en cuanto `ready`.
- **Login:** marca, "Entra a la consola", campos Servidor (mono), Usuario y Contraseña con ícono y botón de mostrar. Mensajes de error y "Ingresando..." como dice [00](00-acceso.md).
- **Huella:** botón de 112 px con dos anillos que pulsan, palomita al desbloquear, después "Entrar con contraseña" y "Cambiar servidor".
- La transición de intro → huella → hub usa `AnimatedSwitcher` con fundido y escala (`Motion.enter`).

**Listo cuando:** en el APK, con la app cerrada, se ve el splash nativo, luego la intro sin saltos de color, y la huella desbloquea con su animación.

## Fase 5 — Pantallas

Cada una pasa a los widgets de la fase 2 con `Reveal` en sus listas. El orden va de menor a mayor riesgo. La lógica (`_load`, `_act`, filtros) no se toca: cambia solo el `build`.

1. **Hub** ([01](01-hub.md)): título grande, totales en tiras, tarjetas por app con mosaico de la letra, pastillas de plataforma y cifras. Grupo "Plataforma" al final.
2. **Resumen** ([02](02-resumen.md)): "Por atender" en dos mosaicos (el de licencias teñido del acento), "Red de {app}" con cifras y barra de dispositivos de Métricas si existe, accesos rápidos a Generar clave y Nueva tienda. Agro muestra `EmptyState`.
3. **Negocios POS y Comanda** ([03](03-negocios.md), [05](05-comanda-negocios.md)): `SearchField`, contador, botón "Nueva tienda", filas con iniciales, slug y badge de estado. El alta va en hoja inferior.
4. **Detalle de negocio** ([04](04-negocio.md), [06](06-comanda-negocio.md)): pestañas subrayadas (Emparejar, Usuarios, Licencias), pastillas Escritorio/Móvil y vigencia, tarjeta de código con QR sobre blanco, cuenta regresiva con barra, historial.
5. **Licencias**: `SegmentedTabs` con los segmentos de la app y el contador de pendientes en cada uno. Tarjetas con acciones Rechazar/Activar; offline con hardware ID en mono, "Mover a…" y clave copiable después de activar. Generar clave con botón "Pegar" y tarjeta de clave que aparece con escala.
6. **Leads** ([10](10-demos.md)): tarjetas con avatar de iniciales, edición en pastilla y "Marcar contactada".
7. **Más**: tarjeta del admin, grupos Reportes y plataforma y Sesión (Cerrar sesión en color de peligro).
8. **Cotizaciones, Métricas, Administradores, Configuración** ([11](11-cotizaciones.md)–[14](14-configuracion.md)): mismas piezas. Confirmar en el detalle de cotización el arreglo que ya está en el APK.

**Listo cuando:** ninguna pantalla usa `ListTile`, `OutlinedButton` ni `TextButton` de Material sin estilo, y `grep -r "Color(0x" lib/screens` no devuelve nada.

## Fase 6 — Movimiento y pulido

- `PageTransitionsTheme`: al empujar un detalle, sube 18 px y aparece (`Motion.enter`, `Motion.ease`). Al salir, lo inverso, más corto.
- Al cambiar de tab: fundido de 220 ms del contenido; la barrita del activo con `spring`.
- Al cambiar de app: el acento anima de una app a otra con `AppPalette.lerp` (`AnimatedTheme`).
- Las acciones confirmadas (activar, rechazar, copiar) muestran `AppToast` y `HapticFeedback.lightImpact()`.
- Rendimiento: un solo `BackdropFilter` (el de la barra), `RepaintBoundary` alrededor de la barra y de la intro, revisar en modo profile que el scroll se quede en 60 fps en un Android de gama baja.
- Accesibilidad: contraste de 4.5:1 en texto (el gris secundario ya pasa sobre el fondo), escala de texto hasta 1.3 sin recortes, etiquetas de `Semantics` en botones de solo ícono.

**Listo cuando:** con reducir movimiento activo no se anima nada, y con escala de texto 1.3 ninguna pantalla se desborda.

## Fase 7 — Pruebas, capturas y specs

- `test/screenshots_test.dart`:
  - Cargar las fuentes de `assets/fonts` con `FontLoader` para que el texto salga real, no en bloques.
  - Quitar `05-menu`. Agregar `05-tabs-pos`, `05-tabs-agro` y una captura por segmento de Licencias.
  - Hacer `pumpAndSettle` o avanzar el reloj más allá de las animaciones (`Reveal`, intro) antes de cada captura.
- Pruebas unitarias: `tabsFor` con las tres apps del catálogo de respaldo, y la pila por tab de `AppModel` (cambiar de tab, tocar el tab activo y back).
- QA manual en el APK: los flujos de las 26 capturas, back de Android, rotación bloqueada en vertical, y cambio a segundo plano con bloqueo por huella.
- Specs: en `README.md`, "Navegación en el teléfono" pasa a describir la barra y la burbuja. En `00-acceso.md`, el título y subtítulo nuevos del login. Se enlaza este plan.

**Listo cuando:** `flutter test` pasa, las 26+ capturas se regeneran con texto legible y las specs describen la app como queda.

---

## Entregas sugeridas

| PR | Fases | Riesgo |
|---|---|---|
| 1 | 0, 1, 2 | Bajo: solo cambia el aspecto y la navegación sigue igual |
| 2 | 3 | Alto: cambia el modelo de navegación. Necesita las pruebas de `tabsFor` y de las pilas |
| 3 | 4 | Medio: toca el arranque y la huella |
| 4 | 5, 6 | Bajo por pantalla; se puede partir en varios PR |
| 5 | 7 | Bajo |
