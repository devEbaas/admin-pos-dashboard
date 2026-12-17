# 10 — Solicitudes de demo

Fuente: `src/modules/demo-requests/DemoRequestsListView.jsx`, `src/lib/contactLink.js`. API: `GET /admin/demo-requests` y `POST /admin/demo-requests/:id/contacted`. POS y Comanda (sección `demo-requests`).

Leads del formulario público (`POST /demo-requests` en el sitio de marketing). Esta app no crea demos. No son una licencia ni un negocio.

## Lista

Siempre con la app actual:

- Pendientes: `GET /admin/demo-requests?app={slug}&contacted=false`
- **Ver todas**: el mismo GET sin `contacted`

Título **Solicitudes de demo**. Texto: "Leads enviados desde el formulario público del sitio de marketing".

## Tarjeta

- `name`
- `businessName` o "—"
- Contacto, con la regla de la sección Contacto de un lead
- Edición: si `app` viene y no es `absolute-pos`, el nombre de la app actual. Si no, la etiqueta de `edition`:

| `edition` | Etiqueta |
|---|---|
| `offline` | Absolute POS Offline |
| `cloud` | Absolute POS Cloud |
| `tablet` | Absolute POS Tablet |

Un `edition` desconocido se muestra tal cual.

- tiempo relativo de `createdAt`
- **Contactada** si `contacted`, si no **Pendiente**

## Acción

**Marcar contactada** solo si no lo está. `POST /admin/demo-requests/:id/contacted`. Recarga. No hay "desmarcar".

Vacío pendientes: "No hay solicitudes pendientes." Vacío todas: "Todavía no hay solicitudes de demo."

## Contacto de un lead

El `contact` es texto libre. La pantalla lo convierte así (la misma función que la web):

| Texto | Acción al tocar |
|---|---|
| vacío | "—" y no es enlace |
| tiene `@` y es un correo (`algo@algo.algo`) | abre el cliente de correo (`mailto:`) |
| tiene `@` pero no es un correo | texto, sin enlace |
| solo dígitos y separadores (`espacio + - . ( )`) | WhatsApp |
| cualquier otra cosa | texto, sin enlace |

WhatsApp: se dejan solo los dígitos. 10 dígitos y el texto no empezaba con `+` se toman como México y se antepone `52`. Entre 11 y 15, o 10 con `+`, se usan tal cual. Menos de 10 o más de 15 no abren WhatsApp: se muestran como texto. La URL es `https://wa.me/{dígitos}`.
