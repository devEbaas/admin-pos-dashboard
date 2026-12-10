// Convierte el `contact` de texto libre de las bandejas de leads (solicitudes de demo y cotizaciones web) en un enlace:
// correo → mailto:, teléfono → WhatsApp (wa.me). Cualquier otra cosa se muestra como texto, sin enlace.
// El backend solo exige "al menos 7 dígitos o una @" (validación suave), así que aquí se decide con reglas propias.

const EMAIL_RE = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
// Solo dígitos y separadores comunes de teléfono: espacios, + - . ( )
const PHONE_CHARS_RE = /^[\d\s+\-.()]+$/;

/**
 * @param {string | null | undefined} contact
 * @returns {{ href: string, label: string, kind: "email" | "whatsapp" } | { href: null, label: string, kind: "text" } | null}
 *   null cuando no hay contacto (la vista muestra «—»).
 */
export function contactLink(contact) {
  const label = typeof contact === "string" ? contact.trim() : "";
  if (!label) return null;

  if (label.includes("@")) {
    return EMAIL_RE.test(label)
      ? { href: `mailto:${label}`, label, kind: "email" }
      : { href: null, label, kind: "text" };
  }

  if (PHONE_CHARS_RE.test(label)) {
    const digits = label.replace(/\D/g, "");
    const whatsapp = toWhatsAppNumber(digits, label.startsWith("+"));
    if (whatsapp) {
      return { href: `https://wa.me/${whatsapp}`, label, kind: "whatsapp" };
    }
  }

  return { href: null, label, kind: "text" };
}

// 10 dígitos sin lada = número de México → se antepone 52. Con lada (+..., 52..., 521..., u 11–15 dígitos) va tal cual.
// Menos de 10 o más de 15 dígitos no es un número de WhatsApp utilizable.
function toWhatsAppNumber(digits, hasPlus) {
  if (digits.length < 10 || digits.length > 15) return null;
  if (digits.length === 10 && !hasPlus) return `52${digits}`;
  return digits;
}
