import { useCallback, useEffect, useState } from "react";
import { resumenApi } from "../api/resumen";
import type { ResumenTaller } from "../types";

export function useResumenTaller() {
  const [resumen, setResumen] = useState<ResumenTaller | null>(null);
  const [loading, setLoading] = useState<boolean>(true);
  const [error, setError] = useState<string | null>(null);

  const recargar = useCallback(async () => {
    try {
      setLoading(true);
      setError(null);
      const data = await resumenApi.obtener();
      setResumen(data);
    } catch (err: unknown) {
      setError(
        err instanceof Error ? err.message : "Error al cargar el resumen."
      );
    } finally {
      setLoading(false);
    }
  }, []);

  useEffect(() => {
    void recargar();
  }, [recargar]);

  return { resumen, loading, error, recargar };
}