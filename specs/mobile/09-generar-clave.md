# 09 — Generar clave manual

Fuente: `src/modules/license-requests/GenerateLicenseKeyView.jsx`. API: `POST /admin/license-requests/generate-key` (`GenerateLicenseKeyDto`). POS y Comanda (sección `generate-key`).

Para una instalación offline a la que el admin le dicta el hardware ID desde la pantalla de licencia del cliente. No crea fila de solicitud: firma y devuelve la clave. La firma vive en el servidor (`OFFLINE_LICENSE_PRIVATE_KEY` o la llave de esa app). El teléfono no firma.

## Pantalla

Título **Generar licencia manual**. Texto: "Para instalaciones de {nombre de la app} offline puro (sin pairing) — pega el hardware ID que muestra la pantalla de licencia del cliente y genera su clave."

Un campo **Hardware ID**, monoespacio, placeholder `A1B2C3D4E5F6G7H8I9J0K1L2M3N4O5P6`. Botón **Generar clave**, deshabilitado si el campo está vacío o si ya está pidiendo.

## Request

Se manda el texto recortado.

| App actual | Body |
|---|---|
| `absolute-pos` | `{ hardwareId }` sin `app`, igual que la web, para seguir valiendo con un backend que aún no lea `app` |
| Cualquier otra | `{ hardwareId, app: slug }` |

`hardwareId` tiene que cumplir `^[A-F0-9]{32}$` sin distinguir mayúsculas. Si no: "hardwareId debe ser un hash hexadecimal de 32 caracteres".

Respuesta usada por la pantalla: `licenseKey` (prefijo `POS2-` y la firma). Se muestra en monoespacio, con salto de línea si no cabe, y **Copiar**. Al generar de nuevo se limpia la clave anterior y el estado de copiado.

El error del servidor sustituye a la clave, no se apila debajo de una clave vieja.
