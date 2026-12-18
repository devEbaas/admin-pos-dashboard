# 01 — Todas las apps

Fuente: `src/apps/HubView.jsx`. API: `GET /admin/apps` (`AppsController.overview`).

Primera pantalla con sesión. No pertenece a una app: el acento es el de la plataforma, no el de POS ni el de Comanda.

## Carga

Al entrar llama `GET /admin/apps`. Mientras no hay respuesta, los números se muestran como "…". Si falla, el mensaje del servidor y **Reintentar**. Tirar hacia abajo vuelve a llamar.

Si el endpoint falla, la navegación igual puede abrir las tres apps con el catálogo de respaldo (el mismo de `src/apps/catalog.js` / `apps.catalog.ts`): nombres, acentos y secciones, con contadores en "—". No se inventan cifras.

## Cabecera

- Título **Todas las apps**.
- Texto: "Cada app tiene sus propios negocios, licencias y leads. Elige una para administrarla."

## Totales

Cuatro cifras, en este orden:

| Etiqueta | Cálculo |
|---|---|
| Apps | cantidad de `apps` |
| Licencias por aprobar | suma de `stats.licensesToApprove` que sean número. Si ninguna lo es, "—" |
| Leads por atender | igual, con `stats.leadsToContact` |
| Cotizaciones web por contactar | `platform.webQuotesToContact`. Toca y abre [11 — Cotizaciones](11-cotizaciones.md). Pie: "Globales, de Absolute Systems" |

Bajo licencias y leads, si hay desglose, una línea "POS 2 · Comanda 1" (nombre sin el prefijo "Absolute ", solo apps cuyo contador es distinto de 0).

## Tarjetas de proyecto

Una tarjeta por app, en el orden del API. Franja del color `accent`.

- Letra (`letter`) en un círculo del acento, nombre, y una pastilla si `stats.pending` es mayor que 0.
- `tagline`.
- Pastillas de `platforms` y, en monoespacio, el `slug`.
- Tres cifras: **Negocios** (`stats.businesses`), **Licencias por aprobar**, **Leads por atender**. `null` se ve "—".
- Pie: "Licencias activas" o, si la app tiene la sección `comanda-businesses`, "Cajas activas", y `stats.activeLicenses`.

Tocar la tarjeta abre [02 — Resumen](02-resumen.md) de ese slug y deja esa app como actual.
