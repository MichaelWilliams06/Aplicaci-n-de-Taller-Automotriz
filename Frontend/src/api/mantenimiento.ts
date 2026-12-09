import { apiRequest } from "./client";
import type { EstadoOrden, OrdenServicio } from "../types/ordenServicio.ts";

export interface FiltrosOrdenesServicio {
  estado?: EstadoOrden | string;
  vehiculoId?: number | string;
  cliente?: string;
}

export type CrearOrdenServicioPayload = Omit<OrdenServicio, "id" | "fechaIngreso">;
export type ActualizarOrdenServicioPayload = Partial<CrearOrdenServicioPayload>;

const BASE_PATH = "/api/mantenimiento/ordenes";

function buildQueryString(filtros?: FiltrosOrdenesServicio): string {
  if (!filtros) return "";

  const params = new URLSearchParams();
  if (filtros.estado?.trim()) params.set("estado", filtros.estado.trim());
  if (filtros.vehiculoId !== undefined && filtros.vehiculoId !== "") {
    params.set("vehiculoId", String(filtros.vehiculoId));
  }
  if (filtros.cliente?.trim()) params.set("cliente", filtros.cliente.trim());

  const query = params.toString();
  return query ? `?${query}` : "";
}

export const mantenimientoApi = {
  listar(filtros?: FiltrosOrdenesServicio): Promise<OrdenServicio[]> {
    return apiRequest<OrdenServicio[]>(`${BASE_PATH}${buildQueryString(filtros)}`);
  },

  obtenerPorId(id: number | string): Promise<OrdenServicio> {
    return apiRequest<OrdenServicio>(`${BASE_PATH}/${encodeURIComponent(String(id))}`);
  },

  crear(payload: CrearOrdenServicioPayload): Promise<OrdenServicio> {
    return apiRequest<OrdenServicio>(BASE_PATH, {
      method: "POST",
      body: JSON.stringify(payload),
    });
  },

  actualizar(
    id: number | string,
    payload: ActualizarOrdenServicioPayload
  ): Promise<OrdenServicio> {
    return apiRequest<OrdenServicio>(`${BASE_PATH}/${encodeURIComponent(String(id))}`, {
      method: "PATCH",
      body: JSON.stringify(payload),
    });
  },

  actualizarEstado(
    id: number | string,
    estado: EstadoOrden | string
  ): Promise<OrdenServicio> {
    return this.actualizar(id, { estado });
  },
};