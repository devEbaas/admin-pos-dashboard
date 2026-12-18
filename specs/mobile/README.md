# Admin móvil — specs de vistas

Cliente Flutter del mismo backend que `admin-pos-dashboard`. La web sigue igual: esta app es otra puerta, no un reemplazo.

Fuente de las pantallas: `src/` de este repo. Fuente de la API: `backend-absolute-pos` (controladores `admin/*`, `platform-admin` y `platform-admins`). Si una pantalla y el backend no coinciden, manda el backend.

## Qué no hace esta app

- No llama a `MASTER_API_KEY` ni a `POST /admin/platform-admins` (alta del primer admin, solo desde la terminal).
- No habla con el servidor de comandas. Comanda entra por `backend-absolute-pos` en `/admin/comanda/*`.
- No guarda la contraseña. La huella solo abre el token que ya guardó el teléfono.
- No trabaja sin red. Sin API se ve el error y se puede reintentar; no hay copia local de negocios ni de bandejas.

## Sesión

Todas las rutas de abajo, menos el login, llevan `Authorization: Bearer <token>`.

`POST /platform-admin/login` devuelve `{ token, admin: { id, name, username, email } }`. El JWT sale con `scope: "platform-admin"` y vence a las **12 horas** (`JwtModule` `signOptions.expiresIn: '12h'` en `src/auth/auth.module.ts`). `PlatformAdminsService.login` no pone otra caducidad.

Un `401` en cualquier llamada borra el token y vuelve al login con contraseña. La huella no renueva un token vencido. El mensaje de error es `message` del JSON (si viene en arreglo, unido por `, `), o `error`, o `Error <status>`.

## Catálogo

`GET /admin/apps` devuelve:

```json
{
  "apps": [{ "slug": "absolute-pos", "name": "", "tagline": "", "letter": "", "accent": "", "platforms": [], "sections": [], "stats": {} }],
  "platform": { "webQuotesToContact": 0 }
}
```

`stats`: `businesses`, `activeLicenses`, `licensesToApprove`, `leadsToContact`, `pending`. `businesses` y `activeLicenses` pueden ser `null` (Comanda no respondió, o Agro no los mide). En pantalla `null` es "—", distinto de 0.

Slugs: `absolute-pos`, `absolute-comanda`, `absolute-agro`. El acento de la app actual tiñe la barra y los botones.

| Sección | Etiqueta | Grupo | Quién la tiene |
|---|---|---|---|
| `overview` | Resumen | — | las tres |
| `businesses` | Negocios | Clientes | POS |
| `comanda-businesses` | Negocios y cajas | Clientes | Comanda |
| `license-requests` | Solicitudes de licencia | Licencias | POS |
| `offline-licenses` | Licencias offline | Licencias | POS y Comanda |
| `generate-key` | Generar clave | Licencias | POS y Comanda |
| `demo-requests` | Solicitudes de demo | Comercial | POS y Comanda |
| `metrics` | Métricas | Reportes | POS |

Agro solo tiene Resumen. Cotizaciones web, Administradores y Configuración son de plataforma: se ven desde cualquier app y no filtran por `app`.

## Navegación en el teléfono

Diseño y plan: [rediseno-plan.md](rediseno-plan.md). Solo modo oscuro; sin menú lateral.

- Arranque: splash del sistema y una intro animada con la marca. Después [00 — Acceso](00-acceso.md). Con sesión abierta, [01 — Todas las apps](01-hub.md).
- Desde el hub, Cotizaciones web, Administradores y Configuración se abren como pantallas apiladas, con botón de volver.
- Al elegir una app aparece la **barra flotante**: a la izquierda una burbuja con la letra de la app (vuelve a Todas las apps) y una cápsula con un tab por destino. Los tabs salen de `sections`:

| Tab | Si la app tiene | Contenido |
|---|---|---|
| Resumen | siempre | [02](02-resumen.md) |
| Negocios / Negocios y cajas | `businesses` / `comanda-businesses` | [03](03-negocios.md) o [05](05-comanda-negocios.md), con su detalle apilado |
| Licencias | `license-requests`, `offline-licenses` o `generate-key` | Control segmentado: Solicitudes [07](07-solicitudes-licencia.md), Offline [08](08-licencias-offline.md), Generar [09](09-generar-clave.md) |
| Leads | `demo-requests` | [10](10-demos.md) |
| Más | siempre | Métricas [12](12-metricas.md) si tiene `metrics`; Cotizaciones, Administradores, Configuración; Cambiar de app; Cerrar sesión |

- Cada tab conserva su pila y su scroll. Tocar el tab activo regresa a su raíz.
- Atrás (gesto o botón de Android): saca el último detalle; en la raíz de otro tab va a Resumen; en Resumen va al hub.
- Listas en tarjetas o grupos de filas, con los mismos datos que las tablas de la web. Tirar hacia abajo recarga.
- Acción destructiva (revocar, rechazar, cerrar sesión) pide confirmación en una hoja inferior antes del POST.

## Vistas

| Spec | Vista |
|---|---|
| [00-acceso](00-acceso.md) | Login y desbloqueo con huella |
| [01-hub](01-hub.md) | Todas las apps |
| [02-resumen](02-resumen.md) | Resumen de una app |
| [03-negocios](03-negocios.md) | Negocios POS y alta |
| [04-negocio](04-negocio.md) | Detalle POS: códigos, usuarios, licencias |
| [05-comanda-negocios](05-comanda-negocios.md) | Negocios y cajas |
| [06-comanda-negocio](06-comanda-negocio.md) | Detalle de un negocio de Comanda |
| [07-solicitudes-licencia](07-solicitudes-licencia.md) | Solicitudes de licencia (dispositivo emparejado) |
| [08-licencias-offline](08-licencias-offline.md) | Licencias offline |
| [09-generar-clave](09-generar-clave.md) | Generar clave manual |
| [10-demos](10-demos.md) | Solicitudes de demo |
| [11-cotizaciones](11-cotizaciones.md) | Cotizaciones web |
| [12-metricas](12-metricas.md) | Métricas |
| [13-administradores](13-administradores.md) | Administradores |
| [14-configuracion](14-configuracion.md) | Configuración de la cuenta |
