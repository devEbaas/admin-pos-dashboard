// "—" cuando el backend no mide ese contador (null), distinto de 0.
export const fmtCount = (n) => (n === null || n === undefined ? "—" : String(n));

// Las "licencias activas" de Comanda son sus cajas emparejadas.
export const activeLabel = (app) =>
  app.sections.includes("comanda-businesses") ? "Cajas activas" : "Licencias activas";

export const sumKnown = (values) => {
  const known = values.filter((v) => typeof v === "number");
  return known.length ? known.reduce((a, b) => a + b, 0) : null;
};
