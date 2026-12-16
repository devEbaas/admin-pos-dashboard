import * as React from "react";
import { useState, useEffect } from "react";
import { useAuth } from "../../../context/AuthContext";
import { formatCountdown } from "../format";

const MINUTE_OPTIONS = [
  { value: 15, label: "15 min" },
  { value: 60, label: "1 h" },
  { value: 240, label: "4 h" },
  { value: 1440, label: "24 h" },
];

// El código en claro solo existe en la respuesta del POST: comandas guarda
// su SHA-256. Si se cierra el modal sin copiarlo, hay que generar otro.
export function PairingCodeModal({ business, onClose, onGenerated }) {
  const { call } = useAuth();
  const [minutes, setMinutes] = useState(15);
  const [current, setCurrent] = useState(null); // { code, expiresAt }
  const [error, setError] = useState("");
  const [generating, setGenerating] = useState(false);
  const [copied, setCopied] = useState(false);
  const [now, setNow] = useState(Date.now());

  useEffect(() => {
    if (!current) return;
    const interval = setInterval(() => setNow(Date.now()), 1000);
    return () => clearInterval(interval);
  }, [current]);

  const generate = async () => {
    setError("");
    setGenerating(true);
    try {
      const result = await call(`/admin/comanda/businesses/${business.id}/pairing-codes`, {
        method: "POST",
        body: { minutes },
      });
      setCurrent(result);
      setNow(Date.now());
      setCopied(false);
      onGenerated?.();
    } catch (err) {
      setError(err.message);
    } finally {
      setGenerating(false);
    }
  };

  const copy = async () => {
    try {
      await navigator.clipboard.writeText(current.code);
      setCopied(true);
      setTimeout(() => setCopied(false), 2000);
    } catch {
      // Sin permiso de portapapeles: el código sigue visible para copiarlo a mano.
    }
  };

  const remainingMs = current ? new Date(current.expiresAt).getTime() - now : 0;
  const hasActiveCaja = !!business.activeCaja;

  return (
    <div
      className="fixed inset-0 z-50 flex items-center justify-center p-4 bg-[oklch(0.1_0.01_260_/_0.6)]"
      onClick={onClose}
    >
      <div
        role="dialog"
        aria-modal="true"
        aria-labelledby="pairing-code-title"
        onClick={(e) => e.stopPropagation()}
        className="w-full max-w-[440px] max-h-[90vh] overflow-y-auto bg-surface border border-border-strong rounded-2xl p-6 sm:p-7 animate-[scaleIn_0.25s_ease]"
      >
        <div id="pairing-code-title" className="mb-1 text-[17px] font-bold text-text-primary">
          Código para emparejar la caja
        </div>
        <div className="mb-5 text-[12.5px] text-text-muted">{business.name}</div>

        {current ? (
          <div className="p-5 mb-4 text-center border rounded-xl bg-surface-2 border-border animate-[scaleIn_0.3s_ease]">
            <div className="font-mono text-[32px] font-bold tracking-[0.12em] text-text-primary mb-1.5 select-all">
              {current.code}
            </div>
            <div className={`text-xs ${remainingMs > 0 ? "text-text-muted" : "text-danger"}`}>
              {remainingMs > 0 ? `Vence en ${formatCountdown(remainingMs)}` : "El código venció"}
            </div>
            <button
              type="button"
              onClick={copy}
              disabled={remainingMs <= 0}
              className="mt-3.5 px-4 py-2 text-[12.5px] font-semibold rounded-lg bg-comanda-soft text-comanda-text hover:brightness-125 transition-all disabled:opacity-50"
            >
              {copied ? "¡Copiado!" : "Copiar código"}
            </button>
            <div className="mt-3.5 text-[11.5px] text-text-muted">
              Captúralo en la caja de Absolute Comanda. Se usa una sola vez y no se puede volver a ver.
            </div>
          </div>
        ) : (
          <div className="mb-4">
            <div className="mb-2 text-xs text-text-muted" id="pairing-minutes-label">Vigencia del código</div>
            <div className="flex gap-2" role="radiogroup" aria-labelledby="pairing-minutes-label">
              {MINUTE_OPTIONS.map((opt) => (
                <button
                  key={opt.value}
                  type="button"
                  role="radio"
                  aria-checked={minutes === opt.value}
                  onClick={() => setMinutes(opt.value)}
                  className={`flex-1 py-2.5 rounded-[7px] text-[12.5px] font-semibold transition-colors border ${
                    minutes === opt.value
                      ? "bg-comanda-soft border-comanda text-comanda-text"
                      : "bg-surface-2 border-border-strong text-text-secondary"
                  }`}
                >
                  {opt.label}
                </button>
              ))}
            </div>
          </div>
        )}

        <ul className="flex flex-col gap-1.5 mb-4 text-[12px] text-text-secondary list-disc pl-4">
          {hasActiveCaja && (
            <li className="text-comanda-text">
              Al emparejar una caja con este código, la caja actual ({business.activeCaja.name}) se desconecta.
            </li>
          )}
          <li>Generar un código nuevo anula el anterior.</li>
        </ul>

        {error && <div className="mb-3 text-xs text-danger">{error}</div>}

        <div className="flex gap-2.5">
          <button
            type="button"
            onClick={onClose}
            className="flex-1 py-2.5 text-[13.5px] font-semibold rounded-lg bg-neutral-soft text-text-secondary hover:brightness-125 transition-all"
          >
            {current ? "Listo" : "Cancelar"}
          </button>
          <button
            type="button"
            onClick={generate}
            disabled={generating}
            className="flex-1 py-2.5 text-[13.5px] font-bold rounded-lg bg-comanda text-bg hover:bg-comanda-hover transition-all disabled:opacity-50"
          >
            {generating ? "Generando..." : current ? "Generar otro" : "Generar código"}
          </button>
        </div>
      </div>
    </div>
  );
}
