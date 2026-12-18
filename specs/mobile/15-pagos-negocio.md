# 15 · Pagos del negocio

**Fuente:** `lib/screens/billing.dart`, `lib/widgets/billing_card.dart`, `lib/billing.dart`
**API:** `backend-absolute-pos` → `src/billing/` (solo JWT de platform admin)
**Diseño:** https://claude.ai/artifact/SufmY6gm2K21vV5LMuoULj

Registro **informativo** de los pagos de cada negocio (Absolute POS y Absolute Comanda).
Es opcional y **nunca bloquea** el negocio, sus cajas ni sus licencias: ningún otro módulo
del backend lee estas tablas.

## Decisiones (18 dic 2026)

- Solo **MXN**.
- Frecuencias: **mensual** y **anual** (anual: anclado al mes del primer vencimiento).
- Sin pagos sueltos: primero se configura el plan.
- Sin abonos parciales: cada pago cubre periodos completos; el monto real se guarda aunque
  difiera del acordado (la hoja avisa "Distinto al acordado").
- Un pago mal registrado se **anula** (queda tachado en el historial); no se borra.
- Dejar de dar seguimiento = **pausar** el plan.
- WhatsApp firmado por **Absolute Systems**, sin datos bancarios.

## API

| Método | Ruta | Uso |
|---|---|---|
| GET | `/admin/billing/accounts/:app/:businessId` | Plan, estado, pago sugerido e historial. Sin plan → `plan: null`, `status.status = "no_plan"` |
| PUT | `/admin/billing/accounts/:app/:businessId/plan` | Crea o edita el plan. Comanda manda `businessName`; POS lo toma de `businesses` |
| POST | `/admin/billing/accounts/:app/:businessId/payments` | Registra un pago (`amount`, `paidAt`, `coversFrom`, `periods`, `method`, `reference`, `note`) |
| POST | `/admin/billing/payments/:id/void` | Anula un pago (`reason` opcional) |
| GET | `/admin/billing/summary?app=` | Estado por negocio con plan (para avisos en listas; aún sin usar en la app) |

Todas las escrituras responden la cuenta completa: la pantalla se repinta sin otra llamada.
Montos como texto (`"450.00"`), fechas sin hora (`YYYY-MM-DD`).

## Estado (lo calcula el backend, zona America/Mexico_City)

| status | Regla | Etiqueta | Tono |
|---|---|---|---|
| `no_plan` | sin plan | Sin plan | neutral |
| `paused` | plan pausado | Pausado | neutral |
| `overdue` | algún vencimiento pasado sin pagar | Vencido (· N) | danger |
| `due_soon` | próximo vencimiento en ≤ `reminderDays` días (incluye hoy) | Vence pronto / Vence hoy | warning |
| `ahead` | hay periodos pagados con fecha futura | Adelantado (· N) | success |
| `current` | lo demás | Al corriente | success |

Día 31 en meses cortos → último día del mes (sin "correrse"). La cobertura se mide por rango de
fechas, así que cambiar el día de pago no rompe el historial.

## Pantallas

- **Tarjeta "Pagos"** en el detalle de negocio POS (encima de las pestañas) y de Comanda (antes de
  emparejar). Carga aparte; si falla dice "Pagos no disponibles" sin romper el detalle. Abre la
  pantalla de pagos (`Place('billing', id, app, title, phone)`).
- **Pagos:** tarjeta de estado, botones *Registrar pago* y *Recordar/WhatsApp*, plan (Editar),
  historial (tocar un pago → detalle con *Anular pago*). Sin plan: estado vacío + *Configurar plan
  de pago*.
- **Hoja Plan de pago:** monto, Mensual/Anual, día 1–31, primer vencimiento (selector de fecha en
  español), aviso (mismo día/3/5/7), contacto, WhatsApp (en POS se prellena con el teléfono del
  primer admin), nota, pausar (al editar).
- **Hoja Registrar pago:** desde qué periodo (vencidos y próximos sin pagar), periodos (1–24),
  monto (se recalcula hasta que se edita), fecha (Hoy/Ayer/Otra…), método, referencia, nota.
- **Recordar:** vista previa del mensaje, *Abrir WhatsApp* (`wa.me`, 10 dígitos → +52) y *Copiar
  mensaje*. Sin WhatsApp válido abre la hoja del plan.

## Mensajes

Vencido:

> Hola {contacto}, te saludamos de Absolute Systems.
> Notamos pendiente el pago de {app} para \*{negocio}\*: {N periodo(s)} por \*{monto} MXN\* (desde el {15 de diciembre de 2026}).
> Si ya realizaste el pago, por favor compártenos tu comprobante. ¡Gracias!

Otro estado:

> Hola {contacto}, te saludamos de Absolute Systems.
> Te recordamos que el pago de {app} para \*{negocio}\* por \*{monto} MXN\* vence el {15 de enero de 2027}.
> ¡Gracias por tu preferencia!
