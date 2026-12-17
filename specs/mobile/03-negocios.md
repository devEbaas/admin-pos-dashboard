# 03 — Negocios (Absolute POS)

Fuente: `src/modules/businesses/BusinessesListView.jsx`, `NewBusinessModal.jsx`. API: `BusinessesController` en `/admin/businesses`. Solo la app `absolute-pos` (sección `businesses`).

## Lista

`GET /admin/businesses`.

Título **Negocios**. Texto: "Tiendas registradas en Absolute POS". Botón **+ Nueva tienda**.

Cada tarjeta:

- `name`
- `id` recortado a 8 caracteres, en monoespacio
- `/{slug}` en color de acento
- `userCount` con etiqueta "Usuarios"
- `activeLicenseCount` con etiqueta "Licencias activas"

Tocar la tarjeta abre [04 — Detalle](04-negocio.md).

Vacío: "Todavía no hay negocios registrados." Cargando: "Cargando...". Error: el `message` del servidor.

## Alta

Hoja **Nueva tienda**. Campos:

| Campo | Regla | Body |
|---|---|---|
| Nombre | obligatorio, hasta 200 | `name` |
| Slug | se rellena solo al escribir el nombre (minúsculas, sin acentos, lo que no sea `a-z0-9` pasa a `-`, sin guiones en los extremos). Si el usuario lo edita, deja de reescribirse. El servidor exige `^[a-z0-9-]+$`, máximo 60 | `slug` |
| Nombre del dueño | obligatorio, hasta 200 | `ownerName` |
| Correo del dueño | email | `ownerEmail` |
| Teléfono | obligatorio, hasta 30 | `ownerPhone` |
| Contraseña | opcional. Si se escribe, mínimo 6. Vacía: no se manda y el servidor genera una | `password` solo si hay texto |

`POST /admin/businesses`. El servidor crea el negocio y su primer usuario con `role: admin`.

La respuesta incluye al dueño. Si la contraseña la generó el servidor, viene una sola vez en `owner.temporaryPassword`. Si la escribió el admin, el servidor no la devuelve: la hoja muestra la que se acaba de capturar.

La hoja de resultado no se cierra sola. Muestra usuario y contraseña, y **Copiar** arma:

```text
Usuario: {owner.username}
Contraseña: {contraseña}
```

Texto visible: no se puede recuperar después. **Listo** cierra y recarga la lista.

Error de validación (slug, email, campos vacíos): se queda en el formulario con el `message`.
