import * as React from "react";
import { Navigate, useParams } from "react-router-dom";
import { RequireSection, useCurrentApp } from "./AppScope";
import BusinessesListView from "../modules/businesses/BusinessesListView";
import BusinessDetailView from "../modules/businesses/BusinessDetailView";
import ComandaBusinessesListView from "../modules/comanda/ComandaBusinessesListView";
import ComandaBusinessDetailView from "../modules/comanda/ComandaBusinessDetailView";

// "Negocios" es una sección distinta en cada app: POS (backend propio) y
// Comanda (servidor de comandas vía /admin/comanda).
export function BusinessesSection({ detail }) {
  const { app } = useCurrentApp();
  if (app.sections.includes("comanda-businesses")) {
    return detail ? <ComandaBusinessDetailView /> : <ComandaBusinessesListView />;
  }
  return (
    <RequireSection section="businesses">
      {detail ? <BusinessDetailView /> : <BusinessesListView />}
    </RequireSection>
  );
}

// Redirige una ruta vieja conservando su :id.
export function LegacyRedirect({ to }) {
  const { id } = useParams();
  return <Navigate to={id ? `${to}/${id}` : to} replace />;
}
