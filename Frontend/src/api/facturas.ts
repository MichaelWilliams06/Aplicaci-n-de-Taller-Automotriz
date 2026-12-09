import { apiRequest } from "./client";
import type { Factura, FacturaCreatePayload } from "../types/factura";

export type { Factura, FacturaCreatePayload };

export const facturasApi = {
  listar: () => apiRequest<Factura[]>("/facturas"),
  generar: (payload: FacturaCreatePayload) =>
    apiRequest<Factura>("/facturas", {
      method: "POST",
      body: JSON.stringify(payload),
    }),
};