# Plan: cobro con terminal, panel del operador

Estado al 30 de diciembre de 2026. Rama `feat/tarjeta-manual-y-caja`, PR #10 en borrador.
El plan completo está en `absolute-electron-pos`, en este mismo archivo y rama.

**No hacer merge antes que `backend-absolute-pos` (PR #31):** cada push a `main` publica en
producción y esta pantalla necesita sus rutas.

## Hecho (`2c424d5`)

- Pestaña **Pagos** en el detalle del negocio: titular, cuenta y quién la conectó.
- Aprobar exige confirmar que se habló con el dueño, y aprueba solo la cuenta que se está
  viendo.
- Encender y apagar cobros. Apagar no interrumpe los que ya están en la terminal.
- Cobros por revisar, y avisos de reconexión y de cuenta de prueba.
- La lista de negocios marca los que tienen una cuenta por aprobar.

Código en `src/modules/businesses/components/PaymentsTab.jsx`. Según el PR, se recorrió en
Chrome contra el backend y un Mercado Pago simulado.

## Pendiente

- [x] Recorrer la aprobación con una cuenta de vendedor de prueba (30 de diciembre, en local).
      Ojo: Mercado Pago manda `live_mode = true` también en cuentas de prueba, así que el aviso
      de «cuenta de prueba» no aparece con ellas.
- [x] «Atender» un cobro por revisar (cómo quedó y nota; queda que fue soporte), y ver qué
      dijo la caja si lo resolvió a mano (`MANUAL_MISMATCH`).
- [ ] Publicar, después del backend.

La app móvil (`mobile/`) queda fuera de esta versión.

## Aceptación

`npm run lint && npm run build`. Este repo no tiene pruebas automáticas, así que cada cambio
se recorre en el navegador.
