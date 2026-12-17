import * as React from "react";
import { useEffect, useRef, useState } from "react";
import { Link, useLocation } from "react-router-dom";
import { useApps } from "./AppsContext";
import { appPath } from "./catalog";

export function AppMark({ app, size = 34 }) {
  return (
    <span
      aria-hidden="true"
      className="flex items-center justify-center flex-shrink-0 font-extrabold rounded-[10px]"
      style={{
        width: size,
        height: size,
        fontSize: Math.round(size * 0.44),
        color: app.accent,
        background: `${app.accent}2e`,
        boxShadow: `inset 0 0 0 1px ${app.accent}59`,
      }}
    >
      {app.letter}
    </span>
  );
}

export function PendingPill({ app }) {
  const n = app.stats?.pending;
  if (!n) return null;
  return (
    <span
      className="min-w-[20px] px-[7px] py-px rounded-full text-[10.5px] font-bold text-center text-bg"
      style={{ background: app.accent }}
      aria-label={`${n} pendientes`}
    >
      {n}
    </span>
  );
}

// Selector de app arriba del menú (tablero "5 · Selector de app abierto").
export function AppSwitcher({ current }) {
  const { apps } = useApps();
  const [open, setOpen] = useState(false);
  const ref = useRef(null);
  const location = useLocation();

  useEffect(() => setOpen(false), [location.pathname]);

  useEffect(() => {
    if (!open) return undefined;
    const onDown = (e) => {
      if (ref.current && !ref.current.contains(e.target)) setOpen(false);
    };
    const onKey = (e) => {
      if (e.key === "Escape") setOpen(false);
    };
    document.addEventListener("mousedown", onDown);
    document.addEventListener("keydown", onKey);
    return () => {
      document.removeEventListener("mousedown", onDown);
      document.removeEventListener("keydown", onKey);
    };
  }, [open]);

  return (
    <div ref={ref} className="relative">
      <button
        type="button"
        aria-expanded={open}
        aria-haspopup="true"
        onClick={() => setOpen((v) => !v)}
        className="flex items-center w-full gap-2.5 p-2 text-left border rounded-xl bg-surface-2 border-border-soft hover:border-border-strong"
      >
        <AppMark app={current} />
        <span className="flex-1 min-w-0">
          <span className="block text-[10.5px] font-semibold tracking-[0.06em] uppercase text-text-muted">App</span>
          <span className="block text-[13.5px] font-bold truncate text-text-primary">{current.name}</span>
        </span>
        <svg
          width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" aria-hidden="true"
          className={`text-text-muted transition-transform ${open ? "rotate-180" : ""}`}
        >
          <path d="M6 9l6 6 6-6" />
        </svg>
      </button>

      {open && (
        <div
          role="menu"
          aria-label="Cambiar de app"
          className="absolute inset-x-0 z-20 p-1.5 mt-2 border rounded-xl top-full bg-surface border-border-strong shadow-[0_24px_48px_rgba(0,0,0,0.45)] animate-[scaleIn_0.15s_ease]"
        >
          <Link role="menuitem" to="/" className="flex items-center gap-2.5 p-2 rounded-[9px] hover:bg-surface-2">
            <span aria-hidden="true" className="flex items-center justify-center w-7 h-7 rounded-lg bg-neutral-soft text-text-secondary">
              <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="1.8"><path d="M4 4h6v6H4zM14 4h6v6h-6zM4 14h6v6H4zM14 14h6v6h-6z" /></svg>
            </span>
            <span className="flex-1 text-[13px] font-semibold text-text-secondary">Todas las apps</span>
          </Link>
          <div className="h-px my-1 bg-border-soft" />
          {apps.map((app) => (
            <Link
              key={app.slug}
              role="menuitem"
              to={appPath(app.slug)}
              className={`flex items-center gap-2.5 p-2 rounded-[9px] hover:bg-surface-2 ${
                app.slug === current.slug ? "bg-surface-2" : ""
              }`}
            >
              <AppMark app={app} size={28} />
              <span className="flex-1 min-w-0">
                <span className="block text-[13px] font-semibold text-text-primary">{app.name}</span>
                <span className="block text-[11px] truncate text-text-muted">{app.tagline}</span>
              </span>
              <PendingPill app={app} />
              {app.slug === current.slug && (
                <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke={app.accent} strokeWidth="2.2" aria-hidden="true">
                  <path d="M5 13l4 4L19 7" />
                </svg>
              )}
            </Link>
          ))}
        </div>
      )}
    </div>
  );
}
