 import { apiRequest } from "./client";
import type { EstadoVehiculo, Vehiculo } from "../types/vehiculo.ts";

export interface FiltrosVehiculos {
  marca?: string;
  modelo?: string;
  anio?: number;
  estado?: EstadoVehiculo | string;
  q?: string;
}

export type CrearVehiculoPayload = Omit<Vehiculo, "id">;
export type ActualizarVehiculoPayload = Partial<CrearVehiculoPayload>;

const BASE_PATH = "/api/vehiculos";

function buildQueryString(filtros?: FiltrosVehiculos): string {
  if (!filtros) return "";

  const params = new URLSearchParams();
  if (filtros.marca?.trim()) params.set("marca", filtros.marca.trim());
  if (filtros.modelo?.trim()) params.set("modelo", filtros.modelo.trim());
  if (typeof filtros.anio === "number" && !Number.isNaN(filtros.anio)) {
    params.set("anio", String(filtros.anio));
  }
  if (filtros.estado?.trim()) params.set("estado", filtros.estado.trim());
  if (filtros.q?.trim()) params.set("q", filtros.q.trim());

  const query = params.toString();
  return query ? `?${query}` : "";
}

export const vehiculosApi = {
  listar(filtros?: FiltrosVehiculos): Promise<Vehiculo[]> {
    return apiRequest<Vehiculo[]>(`${BASE_PATH}${buildQueryString(filtros)}`);
  },

  obtenerPorId(id: number | string): Promise<Vehiculo> {
    return apiRequest<Vehiculo>(`${BASE_PATH}/${encodeURIComponent(String(id))}`);
  },

  crear(payload: CrearVehiculoPayload): Promise<Vehiculo> {
    return apiRequest<Vehiculo>(BASE_PATH, {
      method: "POST",
      body: JSON.stringify(payload),
    });
  },

  actualizar(id: number | string, payload: ActualizarVehiculoPayload): Promise<Vehiculo> {
    return apiRequest<Vehiculo>(`${BASE_PATH}/${encodeURIComponent(String(id))}`, {
      method: "PATCH",
      body: JSON.stringify(payload),
    });
  },

  eliminar(id: number | string): Promise<void> {
    return apiRequest<void>(`${BASE_PATH}/${encodeURIComponent(String(id))}`, {
      method: "DELETE",
    });
  },
};