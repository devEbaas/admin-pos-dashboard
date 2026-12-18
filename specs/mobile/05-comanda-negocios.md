# 05 — Negocios y cajas (Absolute Comanda)

Fuente: `src/modules/comanda/ComandaBusinessesListView.jsx`, `NewComandaBusinessModal.jsx`. API: `ComandaAdminController`, guard `PlatformAdminGuard` (JWT de platform admin; la master key no entra). Solo la app `absolute-comanda`.

El teléfono no llama al servidor de comandas. Todo pasa por `backend-absolute-pos`, que reenvía con `COMANDA_ADMIN_API_KEY`.

## Lista

`GET /admin/comanda/businesses`.

Miga "Absolute Comanda › Negocios". Título **Negocios y cajas**. Texto: "Cada negocio tiene una caja activa; las comanderas se emparejan con esa caja." Botón **+ Nuevo negocio**.

Tres cifras calculadas en el teléfono sobre la lista:

| Etiqueta | Cálculo |
|---|---|
| Negocios | cantidad |
| Con caja emparejada | filas con `activeCaja` |
| Cajas en línea | filas con `activeCaja.connected` |

Buscador local por `name` (sin otro request). Vacío de búsqueda: no hay tarjetas. Vacío real: no hay negocios.

Tarjeta:

- `name` e `id` a 8 caracteres
- caja activa: nombre y versión, o "Sin caja" si no hay `activeCaja`
- conexión: "En línea" si `activeCaja.connected`; si no, "Última conexión {tiempo}". `lastSeenAt` lo actualiza comandas con un margen de minutos: no es al segundo. Sin fecha: "nunca"
- total de cajas

Tocar abre [06 — Detalle](06-comanda-negocio.md).

Error (comandas caído o sin configurar): el `message` y **Reintentar**. No se muestran cifras en cero para disimular el fallo.

## Alta

Hoja con un solo campo, **Nombre**. El teléfono recorta espacios. El servidor exige texto no vacío y como máximo 120 caracteres (`CreateComandaBusinessDto`). Mensajes: "El nombre es obligatorio", "El nombre no puede pasar de 120 caracteres".

`POST /admin/comanda/businesses` con `{ name }`.

Al crear, cierra la hoja y abre el detalle del negocio devuelto (`id`). No pide dueño, slug ni contraseña: eso es de POS.
