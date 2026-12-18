# 12 — Métricas

Fuente: `src/modules/metrics/MetricsView.jsx`. API: `GET /admin/metrics` (`MetricsService.getOverview`). Solo Absolute POS (sección `metrics`).

El endpoint no recibe `app`. Los números son toda la red de negocios POS (tabla `Business`, `User`, `Device`, `PairingCode`), no un filtro de la app elegida y no incluyen cajas de Comanda.

## Pantalla

Título **Métricas**. Texto: "Panorama general de la red Absolute POS".

Cuatro cifras, en este orden:

| Campo | Etiqueta |
|---|---|
| `totalClients` | Tiendas totales |
| `totalActiveLicenses` | Licencias activas (`Device` con `revokedAt` nulo) |
| `totalUsers` | Usuarios totales |
| `totalCodesGenerated` | Códigos generados (todos los pairing codes, no solo los activos) |

## Por tipo de dispositivo

Título **Licencias por tipo de dispositivo**. Dos barras:

| Campo | Etiqueta |
|---|---|
| `desktopLicenseCount` | Escritorio |
| `mobileLicenseCount` | Móvil |

El conteo es de **todos** los dispositivos de esa `platform`, activas y revocadas. El ancho de cada barra es su porcentaje sobre la suma de las dos. Si la suma es 0, se usa 1 como divisor para no dividir por cero (las dos barras quedan en 0 %).

Cargando: "Cargando...". Error: el `message`, sin cifras en cero.
