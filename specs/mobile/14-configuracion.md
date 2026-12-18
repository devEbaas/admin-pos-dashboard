# 14 — Configuración

Fuente: `src/modules/settings/SettingsView.jsx`. API: `GET /platform-admins/me` y `PATCH /platform-admins/me` (`UpdatePlatformAdminDto`). Entrada de plataforma. Es la cuenta que inició sesión, no un negocio.

## Cuenta

Título **Configuración**. Texto: "Ajustes de la cuenta administradora".

Al abrir, `GET /platform-admins/me` rellena:

| Campo | Body del PATCH | Regla |
|---|---|---|
| Nombre del administrador | `name` | opcional en el API, hasta 200. La pantalla manda lo que haya en el campo |
| Correo | `email` | opcional; si viene, email válido |

El username no se edita. No hay cambio de contraseña de platform admin en este API.

**Guardar** hace `PATCH /platform-admins/me` con `{ name, email }`. Éxito: "Guardado" unos segundos y se actualiza el `admin` guardado en el teléfono (el nombre del menú). Error: el `message`, sin borrar lo que el usuario escribió.

El logo de la web es un hueco ("LOGO 240×80", "Se integrará más adelante"). En el móvil no hay carga de logo.

## Este teléfono

Bloque aparte, solo de la app. No llama al API.

- Si hay biometría: "Entras con huella. La contraseña vuelve a pedirse si cierras sesión o si el acceso vence (12 horas)."
- Si no hay: "Este dispositivo no tiene huella. La sesión sigue abierta hasta que venza o cierres sesión."

**Cerrar sesión** borra token y admin del almacenamiento seguro y abre el [login](00-acceso.md). No hay endpoint de logout: el JWT sigue válido hasta las 12 horas, pero este teléfono ya no lo usa.
