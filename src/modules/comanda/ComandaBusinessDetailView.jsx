import * as React from "react";
import { useState, useEffect, useCallback } from "react";
import { useParams, Link } from "react-router-dom";
import { useAuth } from "../../context/AuthContext";
import { Badge } from "../../components/Badge";
import { PairingCodeModal } from "./components/PairingCodeModal";
import { codeStatus, connectionLabel, formatDateTime, relativeTime } from "./format";

const thClass =
  "px-5 py-3 text-[11px] font-semibold tracking-wider text-left uppercase text-text-muted whitespace-nowrap";

export default function ComandaBusinessDetailView() {
  const { id } = useParams();
  const { call } = useAuth();
  const [business, setBusiness] = useState(null);
  const [codes, setCodes] = useState(null);
  const [error, setError] = useState("");
  const [actionError, setActionError] = useState("");
  const [showPairing, setShowPairing] = useState(false);
  const [revoking, setRevoking] = useState(false);

  const load = useCallback(async () => {
    try {
      const [businessData, codeData] = await Promise.all([
        call(`/admin/comanda/businesses/${id}`),
        call(`/admin/comanda/businesses/${id}/pairing-codes`),
      ]);
      setBusiness(businessData);
      setCodes(codeData);
      setError("");
    } catch (err) {
      setError(err.message);
    }
  }, [call, id]);

  useEffect(() => {
    load();
  }, [load]);

  if (error && !business) {
    return (
      <div className="max-w-[1120px] mx-auto">
        <BackLink />
        <p className="text-sm text-danger">{error}</p>
      </div>
    );
  }
  if (!business) return <p className="text-sm text-text-muted">Cargando...</p>;

  const cajas = business.cajas ?? [];
  const activeCaja = cajas.find((c) => !c.revokedAt) ?? null;
  const cajaName = (cajaId) => cajas.find((c) => c.id === cajaId)?.name;

  const revoke = async () => {
    if (
      !window.confirm(
        `¿Revocar la caja "${activeCaja.name}"? Se desconecta de inmediato y sus comanderas dejan de funcionar hasta que emparejes una caja nueva.`,
      )
    ) {
      return;
    }
    setActionError("");
    setRevoking(true);
    try {
      await call(`/admin/comanda/cajas/${activeCaja.id}/revoke`, { method: "POST" });
      await load();
    } catch (err) {
      setActionError(err.message);
    } finally {
      setRevoking(false);
    }
  };

  return (
    <div className="max-w-[1120px] mx-auto">
      <BackLink />
      <div className="flex flex-col items-start justify-between gap-3 mb-6 sm:flex-row sm:items-end">
        <div>
          <div className="flex items-center gap-3">
            <h1 className="m-0 text-2xl font-bold tracking-tight text-text-primary">{business.name}</h1>
            <span className="font-mono text-[11px] text-text-muted bg-surface border border-border px-2 py-0.5 rounded-md">
              {business.id.slice(0, 8)}
            </span>
          </div>
          <p className="mt-1 mb-0 text-[13px] text-text-muted">Alta: {formatDateTime(business.createdAt)}</p>
        </div>
        <button
          type="button"
          onClick={() => setShowPairing(true)}
          className="flex-shrink-0 px-[18px] py-2.5 text-[13.5px] font-bold rounded-[9px] bg-accent text-bg hover:bg-accent-hover active:scale-[0.97] transition-all"
        >
          {activeCaja ? "Generar código para otra caja" : "Generar código de emparejamiento"}
        </button>
      </div>

      {error && <div className="mb-4 text-[13px] text-danger">{error}</div>}

      <section aria-label="Caja activa" className="p-[22px] mb-6 border rounded-2xl bg-surface border-border">
        <div className="mb-3.5 text-[11px] font-bold tracking-wider uppercase text-text-muted">Caja activa</div>
        {activeCaja ? (
          <div className="flex flex-col justify-between gap-4 sm:flex-row sm:items-center">
            <div className="flex items-center gap-3.5">
              <div className="flex items-center justify-center w-11 h-11 rounded-xl bg-accent-soft text-accent-text">
                <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="1.8" aria-hidden="true">
                  <rect x="3" y="4" width="18" height="12" rx="2" />
                  <path d="M8 20h8M12 16v4" />
                </svg>
              </div>
              <div>
                <div className="text-[16px] font-bold text-text-primary">{activeCaja.name}</div>
                <div className="flex flex-wrap items-center gap-2 mt-1 text-xs text-text-muted">
                  <Badge variant={activeCaja.connected ? "success" : "neutral"}>{connectionLabel(activeCaja)}</Badge>
                  <span>Versión <span className="font-mono">{activeCaja.appVersion ?? "—"}</span></span>
                  <span aria-hidden="true">·</span>
                  <span>Emparejada {relativeTime(activeCaja.createdAt)}</span>
                </div>
              </div>
            </div>
            <button
              type="button"
              onClick={revoke}
              disabled={revoking}
              className="px-4 py-2.5 text-[13px] font-bold rounded-[9px] bg-danger-soft text-danger hover:brightness-125 transition-all disabled:opacity-50"
            >
              {revoking ? "Revocando..." : "Revocar caja"}
            </button>
          </div>
        ) : (
          <div className="text-[13.5px] text-text-secondary">
            Este negocio no tiene una caja emparejada. Genera un código y captúralo en la caja de Absolute Comanda.
          </div>
        )}
        {actionError && <div className="mt-3 text-xs text-danger">{actionError}</div>}
      </section>

      <div className="grid items-start grid-cols-1 gap-6 xl:grid-cols-2">
        <section aria-label="Historial de cajas" className="overflow-hidden border rounded-2xl bg-surface border-border">
          <div className="px-5 py-4 text-[13px] font-bold text-text-secondary border-b border-border-soft">Historial de cajas</div>
          {cajas.length === 0 ? (
            <div className="p-8 text-center text-[13px] text-text-muted">Aún no se ha emparejado ninguna caja.</div>
          ) : (
            <div className="overflow-x-auto">
              <table className="w-full text-sm border-collapse">
                <thead>
                  <tr className="border-b border-border-soft">
                    {["Caja", "Emparejada", "Últ. conexión", "Estado"].map((h) => (
                      <th key={h} className={thClass}>{h}</th>
                    ))}
                  </tr>
                </thead>
                <tbody>
                  {cajas.map((c) => (
                    <tr key={c.id} className="border-b border-border-soft last:border-0">
                      <td className="px-5 py-3.5 text-[13.5px] text-text-primary whitespace-nowrap">{c.name}</td>
                      <td className="px-5 py-3.5 text-xs text-text-muted whitespace-nowrap">{formatDateTime(c.createdAt)}</td>
                      <td className="px-5 py-3.5 text-xs text-text-muted whitespace-nowrap">
                        {c.connected ? "En línea" : relativeTime(c.lastSeenAt)}
                      </td>
                      <td className="px-5 py-3.5 whitespace-nowrap">
                        {c.revokedAt ? (
                          <span title={`Revocada ${formatDateTime(c.revokedAt)}`}>
                            <Badge variant="danger">Revocada</Badge>
                          </span>
                        ) : (
                          <Badge variant="success">Activa</Badge>
                        )}
                      </td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          )}
        </section>

        <section aria-label="Historial de códigos" className="overflow-hidden border rounded-2xl bg-surface border-border">
          <div className="px-5 py-4 text-[13px] font-bold text-text-secondary border-b border-border-soft">Historial de códigos</div>
          {!codes || codes.length === 0 ? (
            <div className="p-8 text-center text-[13px] text-text-muted">Aún no se han generado códigos.</div>
          ) : (
            <div className="overflow-x-auto">
              <table className="w-full text-sm border-collapse">
                <thead>
                  <tr className="border-b border-border-soft">
                    {["Generado", "Vence", "Estado", "Caja"].map((h) => (
                      <th key={h} className={thClass}>{h}</th>
                    ))}
                  </tr>
                </thead>
                <tbody>
                  {codes.map((row) => {
                    const status = codeStatus(row.status);
                    return (
                      <tr key={row.id} className="border-b border-border-soft last:border-0">
                        <td className="px-5 py-3 text-xs text-text-muted whitespace-nowrap">{formatDateTime(row.createdAt)}</td>
                        <td className="px-5 py-3 text-xs text-text-muted whitespace-nowrap">{formatDateTime(row.expiresAt)}</td>
                        <td className="px-5 py-3"><Badge variant={status.variant}>{status.label}</Badge></td>
                        <td className="px-5 py-3 text-xs text-text-secondary whitespace-nowrap">
                          {row.cajaId ? cajaName(row.cajaId) ?? row.cajaId.slice(0, 8) : "—"}
                        </td>
                      </tr>
                    );
                  })}
                </tbody>
              </table>
            </div>
          )}
        </section>
      </div>

      {showPairing && (
        <PairingCodeModal
          business={{ ...business, activeCaja }}
          onClose={() => {
            setShowPairing(false);
            load();
          }}
          onGenerated={load}
        />
      )}
    </div>
  );
}

function BackLink() {
  return (
    <Link
      to=".."
      relative="path"
      className="text-[13px] text-text-muted hover:text-text-primary transition-colors flex items-center gap-1.5 mb-4"
    >
      ← Volver a negocios
    </Link>
  );
}
