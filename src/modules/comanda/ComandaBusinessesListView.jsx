import * as React from "react";
import { useState, useEffect, useCallback } from "react";
import { Link, useNavigate } from "react-router-dom";
import { useAuth } from "../../context/AuthContext";
import { Badge } from "../../components/Badge";
import { NewComandaBusinessModal } from "./components/NewComandaBusinessModal";
import { connectionLabel } from "./format";

export default function ComandaBusinessesListView() {
  const { call } = useAuth();
  const navigate = useNavigate();
  const [businesses, setBusinesses] = useState(null);
  const [error, setError] = useState("");
  const [query, setQuery] = useState("");
  const [showNewModal, setShowNewModal] = useState(false);

  const load = useCallback(async () => {
    setError("");
    try {
      setBusinesses(await call("/admin/comanda/businesses"));
    } catch (err) {
      setError(err.message);
    }
  }, [call]);

  useEffect(() => {
    load();
  }, [load]);

  const handleCreated = (business) => {
    setShowNewModal(false);
    navigate(`/comanda/businesses/${business.id}`);
  };

  const q = query.trim().toLowerCase();
  const visible = businesses?.filter((b) => !q || b.name.toLowerCase().includes(q));
  const online = businesses?.filter((b) => b.activeCaja?.connected).length ?? 0;
  const withCaja = businesses?.filter((b) => b.activeCaja).length ?? 0;

  return (
    <div className="max-w-[1120px] mx-auto">
      <div className="flex items-center gap-2 mb-2 text-xs text-text-muted">
        <span>Absolute Comanda</span>
        <span aria-hidden="true">›</span>
        <span>Negocios</span>
      </div>
      <div className="flex flex-col items-start justify-between gap-3 mb-6 sm:flex-row sm:items-end">
        <div>
          <h1 className="m-0 text-2xl font-bold tracking-tight text-text-primary">Negocios y cajas</h1>
          <p className="mt-1 mb-0 text-[13.5px] text-text-muted">
            Cada negocio tiene una caja activa; las comanderas se emparejan con esa caja.
          </p>
        </div>
        <button
          type="button"
          onClick={() => setShowNewModal(true)}
          className="flex-shrink-0 px-[18px] py-2.5 text-[13.5px] font-bold rounded-[9px] bg-comanda text-bg hover:bg-comanda-hover active:scale-[0.97] transition-all"
        >
          + Nuevo negocio
        </button>
      </div>

      {businesses && (
        <div className="grid gap-4 mb-6" style={{ gridTemplateColumns: "repeat(auto-fit, minmax(180px, 1fr))" }}>
          <Stat label="Negocios" value={businesses.length} />
          <Stat label="Con caja emparejada" value={withCaja} />
          <Stat label="Cajas en línea" value={online} accent />
        </div>
      )}

      {error && (
        <div className="flex items-center gap-3 mb-4 text-[13px] text-danger">
          {error}
          <button type="button" onClick={load} className="font-semibold underline text-text-secondary">
            Reintentar
          </button>
        </div>
      )}

      {businesses === null && !error && <p className="text-sm text-text-muted">Cargando...</p>}

      {businesses?.length === 0 && (
        <div className="p-10 text-center border border-dashed rounded-2xl border-border-strong text-[13.5px] text-text-muted">
          Todavía no hay negocios de Absolute Comanda. Crea uno para emparejar su caja.
        </div>
      )}

      {businesses?.length > 0 && (
        <>
          <label className="relative block mb-4 max-w-[320px]">
            <span className="sr-only">Buscar negocio</span>
            <input
              type="search"
              value={query}
              onChange={(e) => setQuery(e.target.value)}
              placeholder="Buscar negocio"
              className="w-full px-3 py-2.5 text-[13px] rounded-[9px] bg-surface-2 border border-border-strong text-text-primary outline-none focus:border-comanda"
            />
          </label>
          <div className="overflow-hidden border rounded-2xl bg-surface border-border">
            <div className="overflow-x-auto">
              <table className="w-full text-sm border-collapse">
                <thead>
                  <tr className="border-b border-border-soft">
                    {["Negocio", "Caja activa", "Versión", "Conexión", "Cajas"].map((h) => (
                      <th key={h} className="px-5 py-3 text-[11px] font-semibold tracking-wider text-left uppercase text-text-muted whitespace-nowrap">
                        {h}
                      </th>
                    ))}
                  </tr>
                </thead>
                <tbody>
                  {visible.map((b) => (
                    <tr key={b.id} className="border-b border-border-soft last:border-0 hover:bg-surface-2">
                      <td className="px-5 py-3.5 whitespace-nowrap">
                        <Link to={`/comanda/businesses/${b.id}`} className="text-[13.5px] font-semibold text-text-primary hover:text-comanda-text">
                          {b.name}
                        </Link>
                      </td>
                      <td className="px-5 py-3.5 text-[13px] text-text-secondary whitespace-nowrap">
                        {b.activeCaja ? b.activeCaja.name : <span className="text-text-muted">Sin caja</span>}
                      </td>
                      <td className="px-5 py-3.5 font-mono text-xs text-text-muted whitespace-nowrap">
                        {b.activeCaja?.appVersion ?? "—"}
                      </td>
                      <td className="px-5 py-3.5 whitespace-nowrap">
                        {b.activeCaja ? (
                          <Badge variant={b.activeCaja.connected ? "success" : "neutral"}>
                            {connectionLabel(b.activeCaja)}
                          </Badge>
                        ) : (
                          <span className="text-xs text-text-muted">—</span>
                        )}
                      </td>
                      <td className="px-5 py-3.5 text-xs text-text-muted whitespace-nowrap">{b.cajasTotal}</td>
                    </tr>
                  ))}
                  {visible.length === 0 && (
                    <tr>
                      <td colSpan={5} className="p-8 text-center text-[13px] text-text-muted">
                        Ningún negocio coincide con “{query}”.
                      </td>
                    </tr>
                  )}
                </tbody>
              </table>
            </div>
          </div>
        </>
      )}

      {showNewModal && (
        <NewComandaBusinessModal onClose={() => setShowNewModal(false)} onCreated={handleCreated} />
      )}
    </div>
  );
}

function Stat({ label, value, accent }) {
  return (
    <div className="p-5 border rounded-2xl bg-surface border-border">
      <div className="mb-2 text-xs text-text-muted">{label}</div>
      <div className={`text-[28px] font-bold ${accent ? "text-comanda-text" : "text-text-primary"}`}>{value}</div>
    </div>
  );
}
