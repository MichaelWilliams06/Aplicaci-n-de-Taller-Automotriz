import { useCallback, useEffect, useState } from "react";
import { facturasApi } from "../api/facturas";
import type { Factura, FacturaCreatePayload } from "../types";

export function useFacturas() {
  const [facturas, setFacturas] = useState<Factura[]>([]);
  const [loading, setLoading] = useState<boolean>(true);
  const [error, setError] = useState<string | null>(null);

  const recargar = useCallback(async () => {
    try {
      setLoading(true);
      setError(null);
      const data = await facturasApi.listar();
      setFacturas(data);
    } catch (err: unknown) {
      setError(
        err instanceof Error ? err.message : "Error al cargar las facturas."
      );
    } finally {
      setLoading(false);
    }
  }, []);

  useEffect(() => {
    void recargar();
  }, [recargar]);

  const generarFactura = useCallback(async (payload: FacturaCreatePayload) => {
    const creada = await facturasApi.generar(payload);
    setFacturas((prev) => [creada, ...prev]);
    return creada;
  }, []);

  return {
    facturas,
    loading,
    error,
    recargar,
    generarFactura,
  };
}