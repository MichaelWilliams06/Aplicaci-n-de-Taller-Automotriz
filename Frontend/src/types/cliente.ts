export interface ClientePayload {
  dni: number;
  nombre: string;
  ap: string;
  am?: string;
  calle: string;
  numero: string;
  cp: string;
}

export type Cliente = ClientePayload;