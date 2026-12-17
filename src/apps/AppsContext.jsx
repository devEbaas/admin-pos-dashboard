import * as React from "react";
import { createContext, useCallback, useContext, useEffect, useMemo, useState } from "react";
import { useAuth } from "../context/AuthContext";
import { DEFAULT_APP, FALLBACK_APPS } from "./catalog";

const AppsContext = createContext(null);
const LAST_APP_KEY = "lastApp";
const REFRESH_MS = 60_000;

function readLastApp() {
  try {
    return localStorage.getItem(LAST_APP_KEY) || DEFAULT_APP;
  } catch {
    return DEFAULT_APP;
  }
}

// Catálogo + contadores (GET /admin/apps). Si el endpoint falla, el menú
// sigue funcionando con FALLBACK_APPS y sin pastillas de pendientes.
export function AppsProvider({ children }) {
  const { call } = useAuth();
  const [data, setData] = useState(null);
  const [lastApp, setLastAppState] = useState(readLastApp);

  const refresh = useCallback(async () => {
    try {
      setData(await call("/admin/apps"));
    } catch {
      // Sin contadores: no es crítico para navegar.
    }
  }, [call]);

  useEffect(() => {
    refresh();
    const id = setInterval(refresh, REFRESH_MS);
    return () => clearInterval(id);
  }, [refresh]);

  const setLastApp = useCallback((slug) => {
    setLastAppState(slug);
    try {
      localStorage.setItem(LAST_APP_KEY, slug);
    } catch {
      // localStorage bloqueado: solo se pierde el recordatorio.
    }
  }, []);

  const value = useMemo(() => {
    const apps = data?.apps ?? FALLBACK_APPS;
    return {
      apps,
      platform: data?.platform ?? null,
      loaded: !!data,
      refresh,
      lastApp,
      setLastApp,
      findApp: (slug) => apps.find((a) => a.slug === slug) ?? null,
    };
  }, [data, refresh, lastApp, setLastApp]);

  return <AppsContext.Provider value={value}>{children}</AppsContext.Provider>;
}

export function useApps() {
  const ctx = useContext(AppsContext);
  if (!ctx) throw new Error("useApps debe usarse dentro de un AppsProvider");
  return ctx;
}
