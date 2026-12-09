export type EstadoServicio = "Pendiente" | "En proceso" | "Terminado";

export interface Servicio {
  id: number;
  fecha: string;
  matricula: string;
  mecanico: number;
  descripcion: string;
  mano: number;
  repuesto?: number | null;
  cant?: number;
  estado: EstadoServicio | (string & {});
}

export type ServicioPayload = Omit<Servicio, "id">;