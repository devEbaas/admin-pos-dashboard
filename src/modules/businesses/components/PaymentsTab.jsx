import * as React from "react";
import { useState, useEffect } from "react";
import { useAuth } from "../../../context/AuthContext";
import { Badge } from "../../../components/Badge";

function dateTime(value) {
  if (!value) return "—";
  return new Date(value).toLocaleString("es-MX", {
    day: "numeric",
    month: "short",
    hour: "numeric",
    minute: "2-digit",
  });
}

const money = (cents) =>
  (cents / 100).toLocaleString("es-MX", { style: "currency", currency: "MXN" });

// Claves: `reviewReason` de backend-absolute-pos (docs/cobros-con-terminal.md).
const REVIEW_REASONS = {
  SALE_CANCELLED: "La venta se canceló",
  DUPLICATE_PAYMENT: "El cliente pagó dos veces",
  SALE_MISSING: "La venta no ha llegado",
  LATE_APPROVAL: "Se aprobó tarde",
  AMOUNT_MISMATCH: "Se cobró otro monto",
  UNRESOLVED: "Sin respuesta de Mercado Pago",
  ORDER_MISMATCH: "Respondió con otra orden",
  MANUAL_MISMATCH: "La caja dijo lo contrario que Mercado Pago",
};

// `outcome` de POST .../charges/:id/review.
const OUTCOMES = [
  ["ok", "Todo cuadra"],
  ["refunded", "Se devolvió el dinero"],
  ["sale_recorded", "Se registró la venta"],
  ["loss", "No se recuperó"],
  ["other", "Otra cosa"],
];

/** "Ana dijo que sí cobró" si la caja lo resolvió a mano. */
const manualText = (c) =>
  c.manualResolution && `${c.manualResolution.by ?? "La caja"} dijo que ${c.manualResolution.paid ? "sí" : "no"} cobró`;

// Todo lo que cobren las cajas del negocio llega a la cuenta que se aprueba
// aquí. Por eso se aprueba UNA cuenta concreta: si el dueño la cambia mientras
// se revisa, el backend responde ACCOUNT_CHANGED y no aprueba nada.
export function PaymentsTab({ business, payments, loadError, onChanged }) {
  const { call } = useAuth();
  const [confirming, setConfirming] = useState(false);
  const [saving, setSaving] = useState(false);
  const [error, setError] = useState("");
  const [changed, setChanged] = useState(false);

  if (!payments) {
    return (
      <p className={`text-sm ${loadError ? "text-danger" : "text-text-muted"}`}>
        {loadError || "Cargando..."}
      </p>
    );
  }

  const { account } = payments;

  const setEnabled = async (enabled) => {
    setError("");
    setChanged(false);
    setSaving(true);
    try {
      await call(`/admin/businesses/${business.id}/payments`, {
        method: "PATCH",
        body: enabled
          ? { enabled, externalAccountId: account.externalAccountId }
          : { enabled },
      });
    } catch (err) {
      if (err.code === "ACCOUNT_CHANGED") setChanged(true);
      else setError(err.message);
    } finally {
      setConfirming(false);
      setSaving(false);
      onChanged();
    }
  };

  const handleTurnOff = () => {
    if (window.confirm(`¿Apagar los cobros con terminal de "${business.name}"?`)) {
      setEnabled(false);
    }
  };

  return (
    <div className="flex flex-col gap-4">
      {changed && (
        <Notice variant="warning" title="La cuenta cambió mientras la revisabas">
          No se aprobó nada. Revisa al titular que aparece ahora.
        </Notice>
      )}
      {error && <Notice variant="danger" title="No se guardó el cambio">{error}</Notice>}
      {loadError && <Notice variant="danger" title="Estos datos pueden estar atrasados">{loadError}</Notice>}
      {account?.needsReconnect && (
        <Notice variant="danger" title="El dueño debe reconectar su cuenta">
          Mercado Pago ya no acepta renovar la conexión.{" "}
          {new Date(account.connectionExpiresAt) > new Date()
            ? `Los cobros funcionan hasta el ${dateTime(account.connectionExpiresAt)}. `
            : "Las cajas no pueden cobrar con terminal. "}
          Pídele que entre a su panel y pulse Reconectar.
        </Notice>
      )}
      {account?.liveMode === false && (
        <Notice variant="warning" title="Es una cuenta de prueba">
          Los cobros no moverán dinero. No la apruebes para un negocio real.
        </Notice>
      )}

      {!account && (
        <div className="px-5 py-9 text-center border border-dashed rounded-2xl border-border-strong">
          <div className="text-[14.5px] font-bold text-text-primary">
            Este negocio no ha conectado Mercado Pago
          </div>
          <div className="mt-1 text-[13.5px] text-text-secondary">
            {payments.available
              ? "El dueño lo hace desde su panel, en Configuración."
              : "Al servidor le faltan las credenciales de Mercado Pago: todavía nadie puede conectar."}
          </div>
        </div>
      )}

      {account?.pendingApproval && (
        <PendingAccount
          account={account}
          terminals={payments.terminals}
          onApprove={() => setConfirming(true)}
        />
      )}

      {account && !account.pendingApproval && (
        <div>
          <div className="flex flex-wrap items-center justify-between gap-4 px-[22px] py-5 border rounded-2xl bg-surface border-border">
            <div className="min-w-0">
              <div className="flex flex-wrap items-center gap-x-3 gap-y-1.5">
                <div className="text-base font-bold text-text-primary">
                  {account.holderName ?? "Titular desconocido"}
                </div>
                <Badge variant={account.enabled ? "success" : "neutral"}>
                  {account.enabled ? "Cobros activos" : "Apagados"}
                </Badge>
              </div>
              <div className="mt-1.5 text-[13px] text-text-secondary">
                Cuenta {account.externalAccountId}. {account.enabled ? "Aprobada" : "Apagada"} por{" "}
                {account.enabledChangedBy}, {dateTime(account.enabledChangedAt)}
              </div>
            </div>
            {account.enabled ? (
              <button
                onClick={handleTurnOff}
                disabled={saving}
                className="flex-shrink-0 px-[18px] py-2.5 text-[13.5px] font-bold rounded-lg bg-danger-soft text-danger hover:brightness-125 transition-all disabled:opacity-50"
              >
                Apagar cobros
              </button>
            ) : (
              <button
                onClick={() => setEnabled(true)}
                disabled={saving}
                className="flex-shrink-0 px-[18px] py-2.5 text-[13.5px] font-bold rounded-lg bg-accent text-bg hover:bg-accent-hover transition-all disabled:opacity-50"
              >
                Encender cobros
              </button>
            )}
          </div>
          <p className="px-0.5 mt-2.5 text-[13px] text-text-secondary">
            Apagar impide cobros nuevos. Los que ya están en la terminal terminan normal.
          </p>
        </div>
      )}

      {((account && !account.pendingApproval) || payments.chargesToReview > 0) && (
        <ChargesToReview businessId={business.id} count={payments.chargesToReview} onChanged={onChanged} />
      )}

      {confirming && account && (
        <ApproveModal
          business={business}
          account={account}
          saving={saving}
          onClose={() => setConfirming(false)}
          onConfirm={() => setEnabled(true)}
        />
      )}
    </div>
  );
}

function PendingAccount({ account, terminals, onApprove }) {
  const rows = [
    ["Número de cuenta", <span key="n" className="font-mono">{account.externalAccountId}</span>],
    ["La conectó", `${account.connectedBy}, ${dateTime(account.connectedAt)}`],
    ["Terminales", terminals.map((t) => t.label).join(", ") || "Todavía ninguna"],
  ];
  return (
    <div className="flex flex-col max-w-[720px] gap-[22px] p-[26px] border rounded-2xl bg-surface border-border">
      <div className="flex flex-col items-start gap-2.5">
        <Badge variant="warning">Por aprobar</Badge>
        <div className="text-xl font-bold leading-snug text-text-primary">
          ¿Esta cuenta es del negocio?
        </div>
      </div>
      <dl className="grid grid-cols-1 sm:grid-cols-[195px_1fr] gap-y-1 sm:gap-y-3.5 text-sm">
        <dt className="text-text-secondary">Titular en Mercado Pago</dt>
        <dd className="mb-2 text-[17px] font-bold text-text-primary sm:mb-0">
          {account.holderName ?? "Mercado Pago no dio el nombre: confirma el número"}
        </dd>
        {rows.map(([label, value]) => (
          <React.Fragment key={label}>
            <dt className="text-text-secondary">{label}</dt>
            <dd className="mb-2 text-text-primary sm:mb-0">{value}</dd>
          </React.Fragment>
        ))}
      </dl>
      <p className="pt-[18px] text-[13.5px] leading-relaxed border-t border-border-soft text-text-secondary">
        Confirma con el dueño por teléfono o en persona. Todo lo que cobren sus
        cajas llegará a esta cuenta.
      </p>
      <button
        onClick={onApprove}
        className="self-start px-5 py-3 text-sm font-bold rounded-lg bg-accent text-bg hover:bg-accent-hover transition-all"
      >
        Aprobar cuenta
      </button>
    </div>
  );
}

function ApproveModal({ business, account, saving, onClose, onConfirm }) {
  const [checked, setChecked] = useState(false);
  return (
    <div
      className="fixed inset-0 z-50 flex items-center justify-center p-4 bg-[oklch(0.1_0.01_260_/_0.6)]"
      onClick={onClose}
    >
      <div
        role="dialog"
        aria-modal="true"
        aria-labelledby="approve-title"
        onClick={(e) => e.stopPropagation()}
        className="flex flex-col gap-[18px] w-full max-w-[480px] bg-surface border border-border-strong rounded-2xl p-6 sm:p-7 animate-[scaleIn_0.25s_ease]"
      >
        <div id="approve-title" className="text-lg font-bold text-text-primary">
          Aprobar cobros de {business.name}
        </div>
        <div className="p-4 rounded-[10px] bg-surface-2">
          <div className="text-[15.5px] font-bold text-text-primary">
            {account.holderName ?? "Titular desconocido"}
          </div>
          <div className="mt-1 font-mono text-[13.5px] text-text-secondary">
            {account.externalAccountId}
          </div>
        </div>
        <label className="flex items-start gap-3 text-sm leading-normal cursor-pointer text-text-primary">
          <input
            type="checkbox"
            autoFocus
            checked={checked}
            onChange={(e) => setChecked(e.target.checked)}
            className="flex-shrink-0 w-5 h-5 mt-px accent-accent"
          />
          Confirmé con el dueño que esta cuenta es suya
        </label>
        <div className="flex justify-end gap-2.5 mt-1">
          <button
            onClick={onClose}
            className="px-4 py-3 text-sm font-semibold rounded-lg text-text-secondary hover:text-text-primary transition-colors"
          >
            Cancelar
          </button>
          <button
            onClick={onConfirm}
            disabled={!checked || saving}
            className="px-5 py-3 text-sm font-bold rounded-lg bg-accent text-bg hover:bg-accent-hover transition-all disabled:bg-neutral-soft disabled:text-text-secondary disabled:cursor-not-allowed"
          >
            {saving ? "Aprobando..." : "Aprobar cuenta"}
          </button>
        </div>
      </div>
    </div>
  );
}

function ChargesToReview({ businessId, count, onChanged }) {
  const { call } = useAuth();
  const [charges, setCharges] = useState(null);
  const [error, setError] = useState("");
  const [reviewing, setReviewing] = useState(null);
  const [version, setVersion] = useState(0);

  useEffect(() => {
    call(`/admin/businesses/${businessId}/payments/charges?review=true`)
      .then(setCharges)
      .catch((err) => setError(err.message));
  }, [call, businessId, count, version]);

  return (
    <div className="mt-2 overflow-hidden border rounded-2xl bg-surface border-border">
      <div className="px-[22px] py-4 text-sm font-bold text-text-primary">
        Cobros por revisar ({count})
      </div>
      {error || !charges?.length ? (
        <div className={`px-[22px] py-6 text-[13px] border-t border-border-soft ${error ? "text-danger" : "text-text-secondary"}`}>
          {error || (charges ? "Todo en orden." : "Cargando...")}
        </div>
      ) : (
        <div className="overflow-x-auto">
          <table className="w-full text-[13.5px] border-collapse">
            <thead>
              <tr className="border-t border-border-soft">
                {["Monto", "Fecha", "Caja", "Qué pasó", "Pago en Mercado Pago", ""].map((h) => (
                  <th key={h} className="px-[22px] py-2.5 text-[12.5px] font-semibold text-left text-text-secondary whitespace-nowrap">
                    {h}
                  </th>
                ))}
              </tr>
            </thead>
            <tbody>
              {charges.map((c) => (
                <tr key={c.id} className="border-t border-border-soft text-text-primary">
                  <td className="px-[22px] py-3.5 font-bold whitespace-nowrap">{money(c.amountCents)}</td>
                  <td className="px-[22px] py-3.5 whitespace-nowrap">{dateTime(c.createdAt)}</td>
                  <td className="px-[22px] py-3.5 whitespace-nowrap">{c.registerId}</td>
                  <td className="px-[22px] py-3.5">
                    {REVIEW_REASONS[c.reviewReason] ?? c.reviewReason}
                    {manualText(c) && (
                      <div className="mt-0.5 text-[12.5px] text-text-secondary">{manualText(c)}</div>
                    )}
                  </td>
                  <td className="px-[22px] py-3.5 font-mono text-[12.5px]">{c.providerPaymentId ?? "—"}</td>
                  <td className="px-[22px] py-3.5 text-right">
                    <button
                      onClick={() => setReviewing(c)}
                      className="px-3 py-2 text-[13px] font-bold rounded-lg text-accent hover:bg-surface-2 transition-colors whitespace-nowrap"
                    >
                      Atender
                    </button>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      )}
      {reviewing && (
        <ReviewModal
          businessId={businessId}
          charge={reviewing}
          onClose={() => setReviewing(null)}
          onReviewed={() => {
            setReviewing(null);
            setVersion((v) => v + 1);
            onChanged();
          }}
        />
      )}
    </div>
  );
}

// Lo saca de "por revisar" con cómo quedó y una nota; queda que fue soporte.
// No cambia el cobro: su estado solo lo decide Mercado Pago.
function ReviewModal({ businessId, charge, onClose, onReviewed }) {
  const { call } = useAuth();
  const [outcome, setOutcome] = useState(null);
  const [note, setNote] = useState("");
  const [saving, setSaving] = useState(false);
  const [error, setError] = useState("");
  const needsNote = outcome === "other" && !note.trim();

  const submit = async () => {
    setError("");
    setSaving(true);
    try {
      await call(`/admin/businesses/${businessId}/payments/charges/${charge.id}/review`, {
        method: "POST",
        body: { outcome, note: note.trim() || undefined },
      });
      onReviewed();
    } catch (err) {
      setError(err.message);
    } finally {
      setSaving(false);
    }
  };

  return (
    <div
      className="fixed inset-0 z-50 flex items-center justify-center p-4 bg-[oklch(0.1_0.01_260_/_0.6)]"
      onClick={onClose}
    >
      <div
        role="dialog"
        aria-modal="true"
        aria-labelledby="review-title"
        onClick={(e) => e.stopPropagation()}
        className="flex flex-col gap-[18px] w-full max-w-[480px] bg-surface border border-border-strong rounded-2xl p-6 sm:p-7 animate-[scaleIn_0.25s_ease]"
      >
        <div>
          <div id="review-title" className="text-lg font-bold text-text-primary">
            Atender cobro de {money(charge.amountCents)}
          </div>
          <div className="mt-1 text-[13.5px] text-text-secondary">
            {REVIEW_REASONS[charge.reviewReason] ?? charge.reviewReason}. El cobro no cambia: solo sale de la lista y
            queda que lo atendió soporte.
          </div>
        </div>
        <div className="flex flex-col gap-2">
          {OUTCOMES.map(([value, label]) => (
            <label key={value} className="flex items-center gap-3 text-sm cursor-pointer text-text-primary">
              <input
                type="radio"
                name="outcome"
                checked={outcome === value}
                onChange={() => setOutcome(value)}
                className="w-[18px] h-[18px] accent-accent"
              />
              {label}
            </label>
          ))}
        </div>
        <label className="flex flex-col gap-1.5 text-[13px] font-semibold text-text-primary">
          Nota {outcome === "other" ? "" : "(opcional)"}
          <textarea
            value={note}
            onChange={(e) => setNote(e.target.value)}
            maxLength={500}
            rows={3}
            className="px-3 py-2 text-sm font-normal border rounded-lg bg-surface-2 border-border text-text-primary"
          />
        </label>
        {error && <div className="text-[13px] text-danger">{error}</div>}
        <div className="flex justify-end gap-2.5 mt-1">
          <button
            onClick={onClose}
            className="px-4 py-3 text-sm font-semibold rounded-lg text-text-secondary hover:text-text-primary transition-colors"
          >
            Cancelar
          </button>
          <button
            onClick={submit}
            disabled={!outcome || needsNote || saving}
            className="px-5 py-3 text-sm font-bold rounded-lg bg-accent text-bg hover:bg-accent-hover transition-all disabled:bg-neutral-soft disabled:text-text-secondary disabled:cursor-not-allowed"
          >
            {saving ? "Guardando..." : "Marcar como atendido"}
          </button>
        </div>
      </div>
    </div>
  );
}

const NOTICE = {
  warning: ["border-warning-border bg-warning-soft", "text-warning"],
  danger: ["border-danger bg-danger-soft", "text-danger"],
};

function Notice({ variant, title, children }) {
  const [box, titleClass] = NOTICE[variant];
  return (
    <div role="alert" className={`px-5 py-4 border rounded-[14px] ${box}`}>
      <div className={`text-[14.5px] font-bold ${titleClass}`}>{title}</div>
      <div className="mt-1 text-[13.5px] leading-normal text-text-primary">{children}</div>
    </div>
  );
}
