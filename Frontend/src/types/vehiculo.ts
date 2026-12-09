 export type EstadoVehiculo = "disponible" | "apartado" | "vendido" | "en_taller";

export interface Vehiculo {
  id: number | string;
  marca: string;
  modelo: string;
  anio: number | string;
  precio?: number;
  kilometraje?: number;
  estado?: EstadoVehiculo | (string & {});
  matricula?: number | string;
  dni?: number;
  color?: string | null;
}

export interface VehiculoPayload {
  id?: number | string;
  matricula?: number | string;
  dni?: number;
  marca?: string;
  modelo: string;
  anio: number | string;
  color?: string;
  precio?: number;
  kilometraje?: number;
  estado?: EstadoVehiculo | (string & {});
}