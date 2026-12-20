import { createBrowserRouter, Navigate } from "react-router";
import { SessionGate } from "./SessionGate";
import LoginPage from "@/core/login/LoginPage";
import PageHome from "@/layouts/Page/PageHome";
import PageDashboard from "@/modules/dashboard/PageDashboard";
import PageClientes from "@/modules/clientes/PageClientes";

export const router = createBrowserRouter([
  {
    element: <SessionGate publicOnly />,
    children: [{ path: "/login", element: <LoginPage /> }],
  },
  {
    element: <SessionGate />,
    children: [
      {
        path: "/",
        element: <PageHome />,
        children: [
          { index: true, element: <PageDashboard /> },
          { path: "clientes", element: <PageClientes /> },
        ],
      },
    ],
  },
  { path: "*", element: <Navigate to="/" replace /> },
]);
