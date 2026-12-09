export type EstadoOrden = "programada" | "recepcion" | "diagnostico" | "en_reparacion" | "lista" | "entregada";

export interface OrdenServicio {
  id: number | string;
  vehiculoId?: number | string;
  clienteNombre: string;
  motivo: string;
  diagnostico?: string;
  costoEstimado?: number;
  estado: EstadoOrden | (string & {});
  fechaIngreso?: string;
}