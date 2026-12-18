# 06 — Detalle de un negocio de Comanda

Fuente: `src/modules/comanda/ComandaBusinessDetailView.jsx`, `PairingCodeModal.jsx`, `format.js`. API: `GET/POST /admin/comanda/businesses/:id` y `.../pairing-codes`, `POST /admin/comanda/cajas/:id/revoke`.

## Carga

En paralelo:

- `GET /admin/comanda/businesses/:id`
- `GET /admin/comanda/businesses/:id/pairing-codes`

**← Volver**. Nombre, `id` a 8 caracteres, "Alta: {fecha es-MX}". Si el GET falla y no hay negocio en memoria, solo el error.

La caja activa es la primera de `cajas` sin `revokedAt`.

## Caja activa

Bloque **Caja activa**.

Con caja:

- nombre, versión, conexión con la misma regla que la lista ("En línea" o "Última conexión …")
- **Revocar caja**

Confirmación: `¿Revocar la caja "{nombre}"? Se desconecta de inmediato y sus comanderas dejan de funcionar hasta que emparejes una caja nueva.`

`POST /admin/comanda/cajas/:id/revoke`. Recarga detalle y códigos. El error de esta acción no borra lo que ya se veía.

Sin caja: texto de que todavía no hay caja emparejada.

## Generar código

Botón **Generar código de emparejamiento**, o **Generar código para otra caja** si ya hay una activa. Generar uno nuevo anula el anterior. La caja actual se desconecta solo cuando otra caja canjea el código, no al generar.

Hoja con vigencia, un valor de esta lista (el API acepta cualquier entero de 1 a 1440):

| Minutos | Etiqueta |
|---|---|
| 15 | 15 min (valor inicial) |
| 60 | 1 h |
| 240 | 4 h |
| 1440 | 24 h |

`POST /admin/comanda/businesses/:id/pairing-codes` con `{ minutes }`. Respuesta `Cache-Control: no-store`. El código en claro (`code`, formato `XXXX-XXXX`) solo viene en este POST: comandas guarda el hash. Si se cierra la hoja sin copiarlo, hay que generar otro.

En la hoja: el código, **Copiar**, y cuenta regresiva hasta `expiresAt` (con horas si pasa de 60 minutos: `h:mm:ss`; si no, `m:ss`). Al vencer, "expirado".

## Historial

**Cajas:** nombre, alta, estado (activa o revocada según `revokedAt`).

**Códigos:** código enmascarado o el identificador que devuelva el listado (el claro no está), vigencia, y estado que ya trae el API:

| `status` | Etiqueta |
|---|---|
| `active` | Activo |
| `used` | Usado |
| `expired` | Expirado |
| `invalidated` | Anulado |

Un estado desconocido se muestra tal cual.
