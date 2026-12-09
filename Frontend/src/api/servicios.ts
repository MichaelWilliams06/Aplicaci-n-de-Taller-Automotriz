 import { apiRequest } from "./client";
import type {
  EstadoServicio,
  Servicio,
  ServicioPayload,
} from "../types/servicio";

export type { EstadoServicio, Servicio, ServicioPayload };

export const serviciosApi = {
  listar: () => apiRequest<Servicio[]>("/servicios"),
  crear: (payload: ServicioPayload) =>
    apiRequest<Servicio>("/servicios", {
      method: "POST",
      body: JSON.stringify(payload),
    }),
  actualizar: (id: number, payload: Partial<ServicioPayload>) =>
    apiRequest<Servicio>(`/servicios/${id}`, {
      method: "PUT",
      body: JSON.stringify(payload),
    }),
  cambiarEstado: (id: number, estado: Servicio["estado"]) =>
    apiRequest<Servicio>(`/servicios/${id}/estado`, {
      method: "PATCH",
      body: JSON.stringify({ estado }),
    }),
  eliminar: (id: number) =>
    apiRequest<void>(`/servicios/${id}`, {
      method: "DELETE",
    }),
};