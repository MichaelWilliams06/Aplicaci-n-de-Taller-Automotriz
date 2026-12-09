export interface Repuesto {
  id: number;
  nombre: string;
  existencia: number;
  precio?: number;
}

export type RepuestoPayload = Omit<Repuesto, "id">;

export interface Mecanico {
  id: number;
  nombre: string;
  ap: string;
  am?: string;
  celular: string;
  disponible: boolean;
}

export type MecanicoPayload = Omit<Mecanico, "id">;