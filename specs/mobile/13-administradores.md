# 13 — Administradores

Fuente: `src/modules/admins/AdminsView.jsx`. API: `PlatformAdminsController` en `/platform-admins` (JWT de platform admin). Entrada de plataforma.

No usa `POST /admin/platform-admins`. Ese alta pide la master key y no existe en la app ni en la web.

## Lista

`GET /platform-admins`.

Título **Administradores**. Texto: "Operadores con acceso a pos-root-dashboard".

Cada fila: `name`, `username` en monoespacio, `email` o "—". No se muestra la contraseña ni el hash. No hay baja ni edición de otro admin en este API.

## Alta

Formulario en la misma pantalla:

| Campo | Body | Regla |
|---|---|---|
| Nombre | `name` | obligatorio, hasta 200 |
| Usuario | `username` | obligatorio, hasta 100 |
| Correo | `email` | opcional; si viene, tiene que ser email |
| Contraseña | `password` | mínimo 6 |

`POST /platform-admins`. Si sale bien, el formulario se vacía y se recarga la lista. La contraseña no se vuelve a mostrar: quien la escribió ya la tiene. Si el username o el email ya existen, se muestra el `message` y el formulario no se limpia.

Cargando la lista: la tabla vacía hasta que llegue. Error: el `message` arriba.
