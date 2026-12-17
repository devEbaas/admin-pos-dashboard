import * as React from "react";
import { Link } from "react-router-dom";
import { useApps } from "./AppsContext";
import { useCurrentApp } from "./AppScope";
import { AppMark } from "./AppSwitcher";
import { SECTIONS, appPath } from "./catalog";
import { activeLabel, fmtCount } from "./format";

// /apps/:app — Resumen de una app (tablero "2 · Resumen de una app").
export default function AppHome() {
  const { app } = useCurrentApp();
  const { loaded } = useApps();
  const s = app.stats ?? {};
  const has = (section) => app.sections.includes(section);
  const to = (section) => appPath(app.slug, SECTIONS[section].path);

  const todo = [
    has("license-requests") && { label: "Licencias por aprobar", value: s.licensesToApprove, to: to("license-requests") },
    !has("license-requests") && has("offline-licenses") && { label: "Licencias offline por aprobar", value: s.licensesToApprove, to: to("offline-licenses") },
    has("demo-requests") && { label: "Demos por contactar", value: s.leadsToContact, to: to("demo-requests") },
  ].filter(Boolean);

  const businessesSection = has("comanda-businesses") ? "comanda-businesses" : has("businesses") ? "businesses" : null;
  const network = [
    businessesSection && { label: "Negocios", value: s.businesses, to: to(businessesSection) },
    businessesSection && { label: activeLabel(app), value: s.activeLicenses },
  ].filter(Boolean);

  return (
    <div className="max-w-[1120px] mx-auto">
      <div className="flex items-center gap-2 mb-2 text-xs text-text-muted">
        <Link to="/" className="text-text-muted hover:text-text-primary">Apps</Link>
        <span aria-hidden="true">›</span>
        <span>{app.name}</span>
      </div>
      <div className="flex items-center gap-3.5 mb-7">
        <AppMark app={app} size={48} />
        <div>
          <h1 className="m-0 text-2xl font-bold tracking-tight text-text-primary">{app.name}</h1>
          <p className="mt-0.5 mb-0 text-[13.5px] text-text-muted">{app.tagline}</p>
        </div>
      </div>

      {todo.length === 0 && network.length === 0 && (
        <div className="p-10 text-center border border-dashed rounded-2xl border-border-strong text-[13.5px] text-text-muted">
          Esta app todavía no tiene negocios, licencias ni leads en la consola.
        </div>
      )}

      {todo.length > 0 && <Tiles title="Por atender" items={todo} loaded={loaded} accent />}
      {network.length > 0 && <Tiles title={`Red de ${app.name}`} items={network} loaded={loaded} />}
    </div>
  );
}

function Tiles({ title, items, loaded, accent }) {
  return (
    <section className="mb-8" aria-label={title}>
      <h2 className="m-0 mb-3 text-xs font-bold tracking-[0.08em] uppercase text-text-muted">{title}</h2>
      <div className="grid gap-4" style={{ gridTemplateColumns: "repeat(auto-fit, minmax(200px, 1fr))" }}>
        {items.map((item) => {
          const body = (
            <>
              <div className="mb-2 text-xs text-text-muted">{item.label}</div>
              <div className={`text-[28px] font-bold ${accent && item.value ? "text-accent-text" : "text-text-primary"}`}>
                {loaded ? fmtCount(item.value) : "…"}
              </div>
              {item.to && <div className="mt-2 text-[11.5px] text-text-muted">Ver →</div>}
            </>
          );
          const cls = "block p-5 border rounded-2xl bg-surface border-border";
          return item.to ? (
            <Link key={item.label} to={item.to} className={`${cls} hover:border-accent`}>{body}</Link>
          ) : (
            <div key={item.label} className={cls}>{body}</div>
          );
        })}
      </div>
    </section>
  );
}
