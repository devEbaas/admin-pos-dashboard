export function relativeTime(dateString) {
  if (!dateString) return "nunca";
  const diffMs = Date.now() - new Date(dateString).getTime();
  const minutes = Math.floor(diffMs / 60000);
  if (minutes < 1) return "hace un momento";
  if (minutes < 60) return `hace ${minutes} min`;
  const hours = Math.floor(minutes / 60);
  if (hours < 24) return `hace ${hours} h`;
  return `hace ${Math.floor(hours / 24)} d`;
}

export function formatDateTime(dateString) {
  if (!dateString) return "—";
  return new Date(dateString).toLocaleString("es-MX", {
    day: "numeric",
    month: "short",
    year: "numeric",
    hour: "2-digit",
    minute: "2-digit",
  });
}

export function formatCountdown(ms) {
  if (ms <= 0) return "expirado";
  const totalSeconds = Math.floor(ms / 1000);
  const hours = Math.floor(totalSeconds / 3600);
  const minutes = Math.floor((totalSeconds % 3600) / 60);
  const seconds = totalSeconds % 60;
  const mmss = `${String(minutes).padStart(hours ? 2 : 1, "0")}:${String(seconds).padStart(2, "0")}`;
  return hours ? `${hours}:${mmss}` : mmss;
}

// `lastSeenAt` lo actualiza comandas con un margen de unos minutos: no es
// exacto al segundo. `connected` sí es en vivo (socket abierto ahora).
export function connectionLabel(caja) {
  if (caja.connected) return "En línea";
  return `Última conexión ${relativeTime(caja.lastSeenAt)}`;
}

const CODE_STATUS = {
  active: { label: "Activo", variant: "success" },
  used: { label: "Usado", variant: "comanda" },
  expired: { label: "Expirado", variant: "neutral" },
  invalidated: { label: "Anulado", variant: "danger" },
};

export function codeStatus(status) {
  return CODE_STATUS[status] ?? { label: status, variant: "neutral" };
}
