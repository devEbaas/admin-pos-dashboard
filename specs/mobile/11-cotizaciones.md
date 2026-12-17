# 11 — Cotizaciones web

Fuente: `src/modules/web-quote-requests/WebQuoteRequestsListView.jsx`. API: `WebQuoteRequestsAdminController` en `/admin/web-quote-requests`. Entrada de plataforma: se abre desde el hub y desde el menú, en cualquier app. No lleva `?app=`.

Las manda el formulario de una cotización publicada (`POST /web-quote-requests`). No las crea esta app. "Confirmada" lo marca el admin a mano: la confirmación real suele llegar por WhatsApp o en persona, y es independiente de "contactada".

## Lista

- Pendientes: `GET /admin/web-quote-requests?contacted=false`
- **Ver todas**: `GET /admin/web-quote-requests`

Título **Cotizaciones web**. Texto: "Confirmaciones enviadas desde una cotización del sitio de marketing".

El número del hub (`platform.webQuotesToContact`) es el mismo conjunto que el filtro de pendientes.

## Tarjeta

- `name`
- `contact`, con la misma regla que [10 — Contacto de un lead](10-demos.md#contacto-de-un-lead)
- `quoteCode`
- `message` en una línea, o "—". Tocar el mensaje o **Ver** abre el detalle
- tiempo relativo de `createdAt`
- **Pendiente** o **Contactada**, y si `confirmed` también **Confirmada**

## Detalle

Hoja con nombre, `{quoteCode} · {fecha es-MX de createdAt}`, las dos pastillas, contacto y el mensaje completo (`whitespace` respetado). Sin mensaje: "Sin mensaje."

Acciones, en la tarjeta y en la hoja, solo si todavía no están hechas:

| Botón | API |
|---|---|
| Marcar contactada | `POST /admin/web-quote-requests/:id/contacted` |
| Marcar confirmada | `POST /admin/web-quote-requests/:id/confirmed` |

No hay desmarcar. Al terminar se recarga la lista; si la hoja sigue abierta, muestra el estado nuevo. Un ítem que deja de cumplir el filtro (se marcó contactada y la lista está en pendientes) desaparece y la hoja se cierra.

Vacío pendientes: "No hay confirmaciones pendientes." Vacío todas: "Todavía no hay cotizaciones confirmadas." El texto de vacío de "todas" es el de la web, aunque la lista incluya las que no están confirmadas.
