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