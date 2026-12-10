import * as React from "react";
import { contactLink } from "../lib/contactLink";

// Muestra el contacto de un lead como enlace (WhatsApp o correo) o como texto; «—» si no hay.
// Siempre se muestra el texto tal como lo escribió la persona; la normalización solo va en el href.
export function ContactLink({ contact }) {
  const link = contactLink(contact);
  if (!link) return <span className="text-text-muted">—</span>;
  if (!link.href) return <span>{link.label}</span>;

  const external = link.kind === "whatsapp";
  return (
    <a
      href={link.href}
      target={external ? "_blank" : undefined}
      rel={external ? "noopener noreferrer" : undefined}
      title={external ? "Abrir en WhatsApp" : "Enviar correo"}
      className="text-accent-text hover:underline"
      onClick={(e) => e.stopPropagation()}
    >
      {link.label}
    </a>
  );
}
