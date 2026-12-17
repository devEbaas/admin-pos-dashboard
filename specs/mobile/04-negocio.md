# 04 — Detalle de un negocio POS

Fuente: `src/modules/businesses/BusinessDetailView.jsx` y las pestañas `PairingTab`, `UsersTab`, `LicensesTab`, `AddUserModal`. API: negocios, `DevicesAdminController`, `UsersAdminController`.

## Carga

En paralelo, con el `id` de la ruta:

- `GET /admin/businesses/:id`
- `GET /admin/businesses/:id/devices`
- `GET /admin/businesses/:id/devices/pairing-codes`
- `GET /admin/businesses/:id/users`

**← Volver a negocios**. Nombre, `id` a 8 caracteres y `/{slug}`. Tres pestañas: **Pairing codes**, **Usuarios**, **Licencias**. Si el negocio no carga, solo el error.

## Pairing codes

Quien genera el código elige el tipo. El dispositivo que empareja no lo cambia.

Selector: **Escritorio** (`desktop`, valor inicial) o **Móvil** (`mobile`).

`POST /admin/businesses/:id/devices/pairing-codes` con `{ deviceType }`. `deviceType` es opcional en el API; si no se manda, el servidor usa `desktop`. Esta pantalla siempre lo manda.

La respuesta trae el código en claro y `expiresAt` (30 minutos en el producto actual). Se muestra:

- el código en texto, para dictarlo en el escritorio
- un QR con `absolutepos://pair?slug={slug}&code={code}`
- cuenta regresiva `m:ss` hasta `expiresAt`; al pasar, "expirado"

El código nuevo se queda en pantalla hasta salir de la pestaña o generar otro. El historial se vuelve a pedir al generar.

Historial (`GET .../pairing-codes`), cada fila:

| Estado | Cuándo |
|---|---|
| Usado | tiene `usedAt` |
| Expirado | no usado y `expiresAt` ya pasó |
| Activo | el resto |

También: código, tipo (Escritorio / Móvil según `platform`) y tiempo relativo de creación ("hace N min", "hace N h", "hace N d"; menos de un minuto: "hace un momento").

## Usuarios

`GET /admin/businesses/:id/users`. Filas: `name`, contacto (email o teléfono), rol **Admin** o **Cajero**, estado **Activo** / **Inactivo**.

**Agregar usuario.** La hoja no pide contraseña. Campos: nombre, correo, teléfono, rol (`cashier` por defecto, o `admin`).

`POST /admin/businesses/:id/users` con `{ name, username: email, email, phone, role }`. El `username` que usa hoy la web es el correo. Sin `password`, el servidor genera una y la devuelve una sola vez.

La hoja de resultado muestra usuario y `temporaryPassword`, con **Copiar** (`Usuario` / `Contraseña`) y el aviso de que no se vuelve a mostrar. **Listo** recarga la pestaña.

## Licencias

Aquí "licencia" es un `Device` emparejado, no la solicitud de [07](07-solicitudes-licencia.md). Texto: "Licencias vinculadas a dispositivos de esta tienda".

Cada fila: icono según `platform` (móvil o escritorio), `label`, fecha de activación, última conexión en tiempo relativo (sin fecha: "nunca"), estado **Activa** o **Revocada** (`revokedAt`).

**Revocar** solo en activas. Confirmación: `¿Revocar "{label}"? Dejará de sincronizar de inmediato.`

`POST /admin/businesses/:id/devices/:deviceId/revoke`. No hay reactivar: para volver a usar ese equipo se genera otro pairing code. Tras revocar se recargan los cuatro recursos.

No hay fecha de vencimiento de esta licencia. El único estado además de Activa es Revocada.
