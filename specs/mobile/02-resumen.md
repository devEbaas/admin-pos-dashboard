# 02 — Resumen de una app

Fuente: `src/apps/AppHome.jsx`. Datos: el objeto de esa app en `GET /admin/apps` (no hay otro endpoint).

## Cabecera

Miga "Apps › {nombre}". Tocar "Apps" vuelve al [hub](01-hub.md). Marca con `letter` y `accent`, nombre y `tagline`. A partir de aquí el acento de la interfaz es el de esta app.

## Por atender

Solo las filas que la app tiene en `sections`:

| Condición | Etiqueta | Destino |
|---|---|---|
| tiene `license-requests` | Licencias por aprobar | [07](07-solicitudes-licencia.md) |
| no tiene `license-requests` y sí `offline-licenses` | Licencias offline por aprobar | [08](08-licencias-offline.md) |
| tiene `demo-requests` | Demos por contactar | [10](10-demos.md) |

Valor: `stats.licensesToApprove` o `stats.leadsToContact`. Con dato cargado y valor distinto de 0, el número usa el color de acento. Cada fila dice "Ver" y navega. Mientras `GET /admin/apps` no ha vuelto, el número es "…".

POS muestra la fila de licencias de dispositivo emparejado, no la de offline: el contador `licensesToApprove` de POS ya suma las dos (solicitudes de dispositivo pendientes más offline pendientes). Comanda no tiene `license-requests`, así que su fila apunta a offline.

## Red

Si tiene `businesses` o `comanda-businesses`:

| Etiqueta | Valor | Destino |
|---|---|---|
| Negocios | `stats.businesses` | [03](03-negocios.md) o [05](05-comanda-negocios.md), según la sección |
| Licencias activas, o Cajas activas si es Comanda | `stats.activeLicenses` | ninguno: no es un enlace |

`null` se muestra "—". Agro no tiene ninguna de estas secciones.

## Vacío

Si no hay filas en "Por atender" ni en "Red" (hoy, Agro):

"Esta app todavía no tiene negocios, licencias ni leads en la consola."

El menú de Agro solo ofrece Resumen, más las entradas de plataforma.
