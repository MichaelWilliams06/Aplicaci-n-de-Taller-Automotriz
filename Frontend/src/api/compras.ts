import { apiRequest } from "./client";
import type { Compra, EstadoCompra } from "../types/compra.ts";

export interface FiltrosCompras {
  estado?: EstadoCompra | string;
  cliente?: string;
}

export type CrearCompraPayload = Omit<Compra, "id" | "fechaCreacion">;
export type ActualizarCompraPayload = Partial<CrearCompraPayload>;

const BASE_PATH = "/api/compras";

function buildQueryString(filtros?: FiltrosCompras): string {
  if (!filtros) return "";

  const params = new URLSearchParams();
  if (filtros.estado?.trim()) params.set("estado", filtros.estado.trim());
  if (filtros.cliente?.trim()) params.set("cliente", filtros.cliente.trim());

  const query = params.toString();
  return query ? `?${query}` : "";
}

export const comprasApi = {
  listar(filtros?: FiltrosCompras): Promise<Compra[]> {
    return apiRequest<Compra[]>(`${BASE_PATH}${buildQueryString(filtros)}`);
  },

  obtenerPorId(id: number | string): Promise<Compra> {
    return apiRequest<Compra>(`${BASE_PATH}/${encodeURIComponent(String(id))}`);
  },

  crear(payload: CrearCompraPayload): Promise<Compra> {
    return apiRequest<Compra>(BASE_PATH, {
      method: "POST",
      body: JSON.stringify(payload),
    });
  },

  actualizar(id: number | string, payload: ActualizarCompraPayload): Promise<Compra> {
    return apiRequest<Compra>(`${BASE_PATH}/${encodeURIComponent(String(id))}`, {
      method: "PATCH",
      body: JSON.stringify(payload),
    });
  },

  actualizarEstado(id: number | string, estado: EstadoCompra | string): Promise<Compra> {
    return this.actualizar(id, { estado });
  },
};