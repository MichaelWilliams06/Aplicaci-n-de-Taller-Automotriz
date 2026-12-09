export type EstadoCompra = "cotizacion" | "apartado" | "en_proceso" | "completada" | "cancelada";

export interface Compra {
  id: number | string;
  vehiculoId: number | string;
  clienteNombre: string;
  clienteContacto?: string;
  montoTotal?: number;
  estado: EstadoCompra | (string & {});
  fechaCreacion?: string;
}