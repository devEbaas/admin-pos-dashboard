import * as React from "react";
import { useState } from "react";
import { useAuth } from "../../../context/AuthContext";

const inputClass =
  "px-2.5 py-2.5 text-[13.5px] rounded-[7px] bg-surface-2 border border-border-strong text-text-primary outline-none focus:border-comanda";

export function NewComandaBusinessModal({ onClose, onCreated }) {
  const { call } = useAuth();
  const [name, setName] = useState("");
  const [error, setError] = useState("");
  const [saving, setSaving] = useState(false);

  const handleSubmit = async (e) => {
    e.preventDefault();
    setError("");
    setSaving(true);
    try {
      const business = await call("/admin/comanda/businesses", {
        method: "POST",
        body: { name: name.trim() },
      });
      onCreated(business);
    } catch (err) {
      setError(err.message);
      setSaving(false);
    }
  };

  return (
    <div
      className="fixed inset-0 z-50 flex items-center justify-center p-4 bg-[oklch(0.1_0.01_260_/_0.6)]"
      onClick={onClose}
    >
      <form
        onSubmit={handleSubmit}
        onClick={(e) => e.stopPropagation()}
        autoComplete="off"
        className="w-full max-w-[420px] bg-surface border border-border-strong rounded-2xl p-6 sm:p-7 animate-[scaleIn_0.25s_ease]"
      >
        <div className="mb-1 text-[17px] font-bold text-text-primary">Nuevo negocio</div>
        <div className="mb-5 text-[12.5px] text-text-muted">
          Después generas un código para emparejar su caja.
        </div>

        {error && <div className="mb-3 text-xs text-danger">{error}</div>}

        <div className="flex flex-col gap-1.5">
          <label htmlFor="comanda-business-name" className="text-[11.5px] font-semibold text-text-secondary">
            Nombre del negocio
          </label>
          <input
            id="comanda-business-name"
            type="text"
            required
            autoFocus
            maxLength={120}
            value={name}
            onChange={(e) => setName(e.target.value)}
            placeholder="Pizzería Don Beto"
            className={inputClass}
          />
        </div>

        <div className="flex gap-2.5 mt-[22px]">
          <button
            type="button"
            onClick={onClose}
            className="flex-1 py-2.5 text-[13.5px] font-semibold rounded-lg bg-neutral-soft text-text-secondary hover:brightness-125 transition-all"
          >
            Cancelar
          </button>
          <button
            type="submit"
            disabled={saving || !name.trim()}
            className="flex-1 py-2.5 text-[13.5px] font-bold rounded-lg bg-comanda text-bg hover:bg-comanda-hover transition-all disabled:opacity-50"
          >
            {saving ? "Creando..." : "Crear negocio"}
          </button>
        </div>
      </form>
    </div>
  );
}
