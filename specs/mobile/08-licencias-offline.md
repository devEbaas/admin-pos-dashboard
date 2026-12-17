# 08 — Licencias offline

Fuente: `src/modules/offline-license-requests/OfflineLicenseRequestsListView.jsx`. API: `OfflineLicensesAdminController` en `/admin/offline-license-requests`. La tienen POS y Comanda (sección `offline-licenses`).

Las pide una instalación **sin emparejar**, con el fingerprint de hardware (`POST /offline-licenses/request`, público, no lo llama esta app).

## Lista

Siempre con la app actual:

- Pendientes: `GET /admin/offline-license-requests?app={slug}&status=pending`
- **Ver todas** / **Ver solo pendientes**: el mismo GET sin `status`

`app` es `absolute-pos`, `absolute-comanda` o `absolute-agro`. Sin `app` el servidor devuelve todas; esta pantalla no omite el parámetro. Un slug distinto responde 400: "app debe ser una de: absolute-pos, absolute-comanda, absolute-agro".

Título **Licencias offline**. Texto: "Activaciones pedidas desde instalaciones de {nombre de la app} sin emparejar (fingerprint de hardware)".

## Tarjeta

- `hardwareId`
- `businessName`, o si no viene `contactName`, o "—"
- tiempo relativo de `requestedAt` (sin fecha: "nunca")
- estado:

| `status` | Etiqueta |
|---|---|
| `pending` | Pendiente |
| `approved` | Aprobada |
| `rejected` | Rechazada |

- si hay `licenseKey`, la clave en monoespacio y **Copiar**. "Copiada" durante 2 segundos. Si el portapapeles falla, la clave sigue en pantalla.

## Acciones

Las dos acciones solo si `pending`. Mientras la fila está en vuelo, Activar dice "Activando..." y Rechazar queda deshabilitado.

**Activar.** `POST /admin/offline-license-requests/:id/approve`. El servidor firma la clave y la asocia al admin. Recarga: la tarjeta pasa a Aprobada y muestra `licenseKey` para copiarla al cliente.

**Rechazar.** Confirmación: `¿Rechazar la solicitud de "{hardwareId}"?`

`POST /admin/offline-license-requests/:id/reject`.

Vacío pendientes: "No hay solicitudes pendientes." Vacío todas: "Todavía no hay solicitudes."
