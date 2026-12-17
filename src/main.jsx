import * as React from "react";
import { StrictMode } from "react";
import { createRoot } from "react-dom/client";
import { BrowserRouter, Routes, Route, Navigate } from "react-router-dom";
import "./index.css";
import { AuthProvider } from "./context/AuthContext";
import { AppsProvider } from "./apps/AppsContext";
import { AppScope, RequireSection } from "./apps/AppScope";
import { BusinessesSection, LegacyRedirect } from "./apps/routes";
import AppHome from "./apps/AppHome";
import { DEFAULT_APP, appPath } from "./apps/catalog";
import { ProtectedRoute } from "./components/ProtectedRoute";
import { Layout } from "./components/Layout";
import LoginView from "./modules/auth/LoginView";
import LicenseRequestsListView from "./modules/license-requests/LicenseRequestsListView";
import OfflineLicenseRequestsListView from "./modules/offline-license-requests/OfflineLicenseRequestsListView";
import GenerateLicenseKeyView from "./modules/license-requests/GenerateLicenseKeyView";
import DemoRequestsListView from "./modules/demo-requests/DemoRequestsListView";
import WebQuoteRequestsListView from "./modules/web-quote-requests/WebQuoteRequestsListView";
import AdminsView from "./modules/admins/AdminsView";
import MetricsView from "./modules/metrics/MetricsView";
import SettingsView from "./modules/settings/SettingsView";

const POS = (sub) => appPath(DEFAULT_APP, sub);

createRoot(document.getElementById("root")).render(
  <StrictMode>
    <BrowserRouter>
      <AuthProvider>
        <Routes>
          <Route path="/login" element={<LoginView />} />

          <Route
            element={
              <ProtectedRoute>
                <AppsProvider>
                  <Layout />
                </AppsProvider>
              </ProtectedRoute>
            }
          >
            {/* Fase 2 · F2: aquí va el hub "Todas las apps". */}
            <Route index element={<Navigate to={POS()} replace />} />

            <Route path="/apps/:app" element={<AppScope />}>
              <Route index element={<AppHome />} />
              <Route path="businesses" element={<BusinessesSection />} />
              <Route path="businesses/:id" element={<BusinessesSection detail />} />
              <Route path="license-requests" element={<RequireSection section="license-requests"><LicenseRequestsListView /></RequireSection>} />
              <Route path="offline-licenses" element={<RequireSection section="offline-licenses"><OfflineLicenseRequestsListView /></RequireSection>} />
              <Route path="generate-key" element={<RequireSection section="generate-key"><GenerateLicenseKeyView /></RequireSection>} />
              <Route path="demo-requests" element={<RequireSection section="demo-requests"><DemoRequestsListView /></RequireSection>} />
              <Route path="metrics" element={<RequireSection section="metrics"><MetricsView /></RequireSection>} />
              <Route path="*" element={<Navigate to=".." relative="path" replace />} />
            </Route>

            {/* Globales (Plataforma) */}
            <Route path="/web-quote-requests" element={<WebQuoteRequestsListView />} />
            <Route path="/admins" element={<AdminsView />} />
            <Route path="/settings" element={<SettingsView />} />

            {/* Rutas anteriores a la consola multi-app */}
            <Route path="/businesses" element={<LegacyRedirect to={POS("businesses")} />} />
            <Route path="/businesses/:id" element={<LegacyRedirect to={POS("businesses")} />} />
            <Route path="/license-requests" element={<Navigate to={POS("license-requests")} replace />} />
            <Route path="/offline-license-requests" element={<Navigate to={POS("offline-licenses")} replace />} />
            <Route path="/generate-license" element={<Navigate to={POS("generate-key")} replace />} />
            <Route path="/demo-requests" element={<Navigate to={POS("demo-requests")} replace />} />
            <Route path="/metrics" element={<Navigate to={POS("metrics")} replace />} />
            <Route path="/comanda/businesses" element={<LegacyRedirect to={appPath("absolute-comanda", "businesses")} />} />
            <Route path="/comanda/businesses/:id" element={<LegacyRedirect to={appPath("absolute-comanda", "businesses")} />} />
          </Route>

          <Route path="*" element={<Navigate to="/" replace />} />
        </Routes>
      </AuthProvider>
    </BrowserRouter>
  </StrictMode>,
);
