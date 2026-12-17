import * as React from "react";
import { Navigate } from "react-router-dom";
import { useCurrentApp } from "./AppScope";
import { SECTIONS } from "./catalog";

// /apps/:app — hasta que exista el Resumen por app (fase 2, F2) abre su
// primera sección; una app sin secciones todavía muestra un estado vacío.
export default function AppHome() {
  const { app } = useCurrentApp();
  const first = app.sections.find((s) => s !== "overview");
  if (first) return <Navigate to={SECTIONS[first].path} replace />;

  return (
    <div className="max-w-[1120px] mx-auto">
      <h1 className="m-0 text-2xl font-bold tracking-tight text-text-primary">{app.name}</h1>
      <p className="mt-1 text-[13.5px] text-text-muted">{app.tagline}</p>
      <div className="p-10 mt-6 text-center border border-dashed rounded-2xl border-border-strong text-[13.5px] text-text-muted">
        Esta app todavía no tiene negocios, licencias ni leads en la consola.
      </div>
    </div>
  );
}
