export type RolTaller = "admin" | "mostrador" | "mecanico";

export type SeccionTaller =
  | "inicio"
  | "clientes"
  | "vehiculos"
  | "repuestos"
  | "mecanicos"
  | "servicios"
  | "facturas";

export type NivelAcceso = "rw" | "r" | "";

export type EstadoServicio = "Pendiente" | "En proceso" | "Terminado" | string;

export interface ResumenTaller {
  clientes: number;
  vehiculos: number;
  repuestos: number;
  mecanicos: number;
  servicios: number;
  facturas: number;
  bajo_stock?: number;
  servicios_abiertos?: number;
}

export interface Cliente {
  dni: number;
  nombre: string;
  ap: string;
  am?: string;
  calle: string;
  numero: string;
  cp: string;
}

export type ClientePayload = Cliente;
export type ClienteUpdatePayload = Partial<Omit<Cliente, "dni">>;

export interface Vehiculo {
  matricula: string;
  dni: number;
  modelo: string;
  anio: number;
  color: string;
}

export type VehiculoPayload = Vehiculo;
export type VehiculoUpdatePayload = Partial<Omit<Vehiculo, "matricula">>;

export interface Repuesto {
  id: number;
  nombre: string;
  existencia: number;
  precio?: number;
}

export type RepuestoPayload = Omit<Repuesto, "id">;
export type RepuestoUpdatePayload = Partial<RepuestoPayload>;

export interface Mecanico {
  id: number;
  nombre: string;
  ap: string;
  am?: string;
  celular: string;
  disponible: boolean;
}

export type MecanicoPayload = Omit<Mecanico, "id">;
export type MecanicoUpdatePayload = Partial<MecanicoPayload>;

export interface Servicio {
  id: number;
  fecha: string;
  matricula: string;
  mecanico: number;
  descripcion: string;
  mano: number;
  repuesto?: number | null;
  cant?: number;
  estado: EstadoServicio;
}

export type ServicioPayload = Omit<Servicio, "id">;
export type ServicioUpdatePayload = Partial<ServicioPayload>;

export interface Factura {
  id: number;
  servicio: number;
  dni: number;
  iva: number;
  total: number;
  dolar: number;
}

export interface FacturaCreatePayload {
  servicio: number;
  dni?: number;
  tipo_cambio?: number;
}