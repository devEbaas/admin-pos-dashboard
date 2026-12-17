import * as React from "react";
import { useEffect } from "react";
import { Navigate, Outlet, useMatch, useParams } from "react-router-dom";
import { useApps } from "./AppsContext";
import { DEFAULT_APP, appPath } from "./catalog";

// Valida el :app de la URL y lo recuerda como la app actual (el menú lo usa
// también en las páginas globales).
export function AppScope() {
  const { app } = useParams();
  const { findApp, setLastApp } = useApps();
  const current = findApp(app);

  useEffect(() => {
    if (current) setLastApp(current.slug);
  }, [current, setLastApp]);

  if (!current) return <Navigate to={appPath(DEFAULT_APP)} replace />;
  return <Outlet />;
}

// Solo deja pasar si la app actual tiene esa sección; si no, a su inicio.
export function RequireSection({ section, children }) {
  const { app } = useParams();
  const { findApp } = useApps();
  const current = findApp(app);
  if (!current?.sections.includes(section)) return <Navigate to={appPath(app)} replace />;
  return children;
}

// La app de la URL (/apps/:app/…) o, en páginas globales, la última usada.
// Usa useMatch y no useParams para funcionar también desde el Layout, que
// está por encima de la ruta /apps/:app.
export function useCurrentApp() {
  const match = useMatch("/apps/:app/*");
  const { findApp, lastApp } = useApps();
  return {
    app: findApp(match?.params.app) ?? findApp(lastApp) ?? findApp(DEFAULT_APP),
    inApp: !!match,
  };
}
