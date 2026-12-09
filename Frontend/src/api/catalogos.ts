import { apiRequest } from "./client";
import type {
  Mecanico,
  MecanicoPayload,
  Repuesto,
  RepuestoPayload,
} from "../types/catalogos";

export type { Mecanico, MecanicoPayload, Repuesto, RepuestoPayload };

export const repuestosApi = {
  listar: () => apiRequest<Repuesto[]>("/repuestos"),
  crear: (payload: RepuestoPayload) =>
    apiRequest<Repuesto>("/repuestos", {
      method: "POST",
      body: JSON.stringify(payload),
    }),
  actualizar: (id: number, payload: Partial<RepuestoPayload>) =>
    apiRequest<Repuesto>(`/repuestos/${id}`, {
      method: "PUT",
      body: JSON.stringify(payload),
    }),
  eliminar: (id: number) =>
    apiRequest<void>(`/repuestos/${id}`, {
      method: "DELETE",
    }),
};

export const mecanicosApi = {
  listar: () => apiRequest<Mecanico[]>("/mecanicos"),
  crear: (payload: MecanicoPayload) =>
    apiRequest<Mecanico>("/mecanicos", {
      method: "POST",
      body: JSON.stringify(payload),
    }),
  actualizar: (id: number, payload: Partial<MecanicoPayload>) =>
    apiRequest<Mecanico>(`/mecanicos/${id}`, {
      method: "PUT",
      body: JSON.stringify(payload),
    }),
  eliminar: (id: number) =>
    apiRequest<void>(`/mecanicos/${id}`, {
      method: "DELETE",
    }),
};