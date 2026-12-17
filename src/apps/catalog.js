// Catálogo de apps de respaldo — el mismo que sirve GET /admin/apps
// (backend-absolute-pos/src/apps/apps.catalog.ts). El dashboard pinta con
// esto mientras carga, o si el endpoint falla, para que la navegación nunca
// dependa de la red.
export const FALLBACK_APPS = [
  {
    slug: "absolute-pos",
    name: "Absolute POS",
    tagline: "Punto de venta · escritorio y móvil",
    letter: "P",
    accent: "#4d9cff",
    platforms: ["Escritorio", "Móvil", "Nube"],
    sections: ["overview", "businesses", "license-requests", "offline-licenses", "generate-key", "demo-requests", "metrics"],
  },
  {
    slug: "absolute-comanda",
    name: "Absolute Comanda",
    tagline: "Pizzería · caja y comanderas",
    letter: "C",
    accent: "#b48cff",
    platforms: ["Windows", "Android", "Offline"],
    sections: ["overview", "comanda-businesses", "offline-licenses", "generate-key", "demo-requests"],
  },
  {
    slug: "absolute-agro",
    name: "Absolute Agro",
    tagline: "Ganadería · Android",
    letter: "A",
    accent: "#e0a63a",
    platforms: ["Android", "Offline"],
    sections: ["overview"],
  },
];

export const DEFAULT_APP = "absolute-pos";

// Sección → ruta relativa a /apps/:app y su grupo en el menú.
export const SECTIONS = {
  overview: { label: "Resumen", path: "", group: null },
  businesses: { label: "Negocios", path: "businesses", group: "Clientes" },
  "comanda-businesses": { label: "Negocios y cajas", path: "businesses", group: "Clientes" },
  "license-requests": { label: "Solicitudes de licencia", path: "license-requests", group: "Licencias" },
  "offline-licenses": { label: "Licencias offline", path: "offline-licenses", group: "Licencias" },
  "generate-key": { label: "Generar clave", path: "generate-key", group: "Licencias" },
  "demo-requests": { label: "Solicitudes de demo", path: "demo-requests", group: "Comercial" },
  metrics: { label: "Métricas", path: "metrics", group: "Reportes" },
};

export const PLATFORM_NAV = [
  { to: "/", label: "Todas las apps", end: true },
  { to: "/web-quote-requests", label: "Cotizaciones web" },
  { to: "/admins", label: "Administradores" },
  { to: "/settings", label: "Configuración" },
];

// Acento por app como tripletas RGB para las variables CSS que usa
// tailwind.config.js (`rgb(var(--accent) / <alpha>)`).
const ACCENTS = {
  "absolute-pos": { accent: "77 156 255", hover: "115 176 255", text: "169 206 255" },
  "absolute-comanda": { accent: "180 140 255", hover: "196 163 255", text: "205 180 255" },
  "absolute-agro": { accent: "224 166 58", hover: "235 184 90", text: "240 198 116" },
};

export function accentVars(slug) {
  const a = ACCENTS[slug] ?? ACCENTS[DEFAULT_APP];
  return { "--accent": a.accent, "--accent-hover": a.hover, "--accent-text": a.text };
}

export const appPath = (slug, sub = "") => `/apps/${slug}${sub ? `/${sub}` : ""}`;
