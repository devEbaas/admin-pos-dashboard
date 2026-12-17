import * as React from "react";
import { Link } from "react-router-dom";
import { useApps } from "./AppsContext";
import { AppMark, PendingPill } from "./AppSwitcher";
import { appPath } from "./catalog";
import { activeLabel, fmtCount, sumKnown } from "./format";

// "/" — Todas las apps (tablero "1 · Todas las apps (hub)").
export default function HubView() {
  const { apps, platform, loaded } = useApps();
  const toApprove = sumKnown(apps.map((a) => a.stats?.licensesToApprove));
  const leads = sumKnown(apps.map((a) => a.stats?.leadsToContact));
  const breakdown = (key) =>
    apps
      .filter((a) => a.stats?.[key])
      .map((a) => `${a.name.replace("Absolute ", "")} ${a.stats[key]}`)
      .join(" · ");

  return (
    <div className="max-w-[1120px] mx-auto">
      <h1 className="m-0 text-2xl font-bold tracking-tight text-text-primary">Todas las apps</h1>
      <p className="mt-1.5 mb-7 text-[13.5px] text-text-muted">
        Cada app tiene sus propios negocios, licencias y leads. Elige una para administrarla.
      </p>

      <div className="grid gap-4 mb-9" style={{ gridTemplateColumns: "repeat(auto-fit, minmax(190px, 1fr))" }}>
        <Stat label="Apps" value={apps.length} />
        <Stat label="Licencias por aprobar" value={fmtCount(loaded ? toApprove : null)} hint={breakdown("licensesToApprove")} />
        <Stat label="Leads por atender" value={fmtCount(loaded ? leads : null)} hint={breakdown("leadsToContact")} />
        <Stat
          label="Cotizaciones web por contactar"
          value={fmtCount(platform?.webQuotesToContact)}
          to="/web-quote-requests"
          hint="Globales, de Absolute Systems"
        />
      </div>

      <h2 className="m-0 mb-3.5 text-xs font-bold tracking-[0.08em] uppercase text-text-muted">Proyectos</h2>
      <div className="grid gap-4" style={{ gridTemplateColumns: "repeat(auto-fill, minmax(300px, 1fr))" }}>
        {apps.map((app) => (
          <Link
            key={app.slug}
            to={appPath(app.slug)}
            className="relative flex flex-col p-5 overflow-hidden transition-all border rounded-2xl bg-surface border-border hover:border-border-strong hover:-translate-y-0.5"
          >
            <span aria-hidden="true" className="absolute inset-x-0 top-0 h-[3px]" style={{ background: app.accent }} />
            <div className="flex items-start gap-3 mb-4">
              <AppMark app={app} size={44} />
              <div className="flex-1 min-w-0">
                <div className="flex items-center gap-2">
                  <span className="text-[16px] font-bold text-text-primary">{app.name}</span>
                  <PendingPill app={app} />
                </div>
                <div className="text-[12.5px] text-text-muted">{app.tagline}</div>
              </div>
            </div>
            <div className="flex flex-wrap gap-1.5 mb-[18px]">
              {app.platforms.map((p) => (
                <span key={p} className="px-2 py-[3px] rounded-md text-[11px] font-semibold bg-surface-2 text-text-secondary">{p}</span>
              ))}
              <span className="px-2 py-[3px] rounded-md text-[11px] font-mono bg-surface-2 text-text-muted">{app.slug}</span>
            </div>
            <div className="grid grid-cols-3 gap-3 pt-4 mt-auto border-t border-border-soft">
              <Mini value={app.stats?.businesses} label="Negocios" />
              <Mini value={app.stats?.licensesToApprove} label="Licencias por aprobar" accent={app.accent} />
              <Mini value={app.stats?.leadsToContact} label="Leads por atender" accent={app.accent} />
            </div>
            <div className="mt-3 text-[11.5px] text-text-muted">
              {activeLabel(app)}: {fmtCount(app.stats?.activeLicenses)}
            </div>
          </Link>
        ))}
      </div>
    </div>
  );
}

function Stat({ label, value, hint, to }) {
  const body = (
    <>
      <div className="mb-2 text-xs text-text-muted">{label}</div>
      <div className="text-[28px] font-bold text-text-primary">{value}</div>
      {hint && <div className="mt-2 text-[11.5px] text-text-muted">{hint}</div>}
    </>
  );
  const cls = "p-5 border rounded-2xl bg-surface border-border";
  return to ? (
    <Link to={to} className={`${cls} hover:border-border-strong`}>{body}</Link>
  ) : (
    <div className={cls}>{body}</div>
  );
}

function Mini({ value, label, accent }) {
  const highlight = accent && value > 0;
  return (
    <div>
      <div className={`text-[18px] font-bold ${highlight ? "" : "text-text-primary"}`} style={highlight ? { color: accent } : undefined}>
        {fmtCount(value)}
      </div>
      <div className="text-[11px] text-text-muted">{label}</div>
    </div>
  );
}
