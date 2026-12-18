# 07 — Solicitudes de licencia

Fuente: `src/modules/license-requests/LicenseRequestsListView.jsx`. API: `LicensesAdminController` en `/admin/license-requests`. Solo Absolute POS (sección `license-requests`).

Son licencias pedidas por una instalación **ya emparejada** (`POST /devices/license/request` desde el dispositivo). No son el dispositivo de [04](04-negocio.md) ni la solicitud offline de [08](08-licencias-offline.md).

El listado de la web no manda `app`. El móvil hace lo mismo: `GET /admin/license-requests?status=pending`, y con **Ver todas** el GET sin query. El servidor filtra por `status` si viene.

## Tarjeta

- Negocio: `device.business.name`
- Dispositivo: "Móvil" si `device.platform` es `mobile`, si no "Escritorio", y `device.label`
- Solicitada: tiempo relativo de `requestedAt` (sin fecha: "nunca")
- Estado:

| `status` | Etiqueta |
|---|---|
| `pending` | Pendiente |
| `active` | Activa |
| `revoked` | Revocada |

Un estado distinto de esos tres se muestra como Pendiente, igual que la web.

## Acciones

**Activar**, solo si `pending`. Sin confirmación extra. En vuelo el botón dice "Activando...".

`POST /admin/license-requests/:id/approve`. El servidor guarda el id del platform admin (`req.platformAdmin.id`). Recarga la lista.

**Revocar**, solo si `active`. Confirmación: `¿Revocar la licencia de "{device.label}"?` En vuelo dice "Revocando...".

`POST /admin/license-requests/:id/revoke`. Recarga la lista.

Una fila `revoked` no tiene acción. Mientras una fila está en vuelo, sus botones no se pueden pulsar otra vez. El error queda arriba y la lista anterior sigue visible.

Vacío con el filtro de pendientes: "No hay solicitudes pendientes." Con todas: "Todavía no hay solicitudes de licencia."
