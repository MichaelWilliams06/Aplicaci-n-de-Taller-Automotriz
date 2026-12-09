import { apiRequest } from "./client";
import type { Cliente, ClientePayload } from "../types/cliente";

export type { Cliente, ClientePayload };

export const clientesApi = {
  listar: () => apiRequest<Cliente[]>("/clientes"),
  crear: (payload: ClientePayload) =>
    apiRequest<Cliente>("/clientes", {
      method: "POST",
      body: JSON.stringify(payload),
    }),
  actualizar: (dni: number, payload: Partial<ClientePayload>) =>
    apiRequest<Cliente>(`/clientes/${dni}`, {
      method: "PUT",
      body: JSON.stringify(payload),
    }),
  eliminar: (dni: number) =>
    apiRequest<void>(`/clientes/${dni}`, {
      method: "DELETE",
    }),
};