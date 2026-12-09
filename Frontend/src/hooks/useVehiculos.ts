import { useCallback, useEffect, useState } from "react";
import { apiRequest } from "../api/client";
import type { Vehiculo, VehiculoPayload } from "../types";

export function useVehiculos() {
  const [vehiculos, setVehiculos] = useState<Vehiculo[]>([]);
  const [loading, setLoading] = useState<boolean>(true);
  const [error, setError] = useState<string | null>(null);

  const recargar = useCallback(async () => {
    try {
      setLoading(true);
      setError(null);
      const data = await apiRequest<Vehiculo[]>("/vehiculos");
      setVehiculos(Array.isArray(data) ? data : []);
    } catch (err: unknown) {
      setError(
        err instanceof Error ? err.message : "Error al cargar los vehículos."
      );
    } finally {
      setLoading(false);
    }
  }, []);

  useEffect(() => {
    void recargar();
  }, [recargar]);

  const crearVehiculo = useCallback(async (payload: VehiculoPayload) => {
    const creado = await apiRequest<Vehiculo>("/vehiculos", {
      method: "POST",
      body: JSON.stringify(payload),
    });
    setVehiculos((prev) => [creado, ...prev]);
    return creado;
  }, []);

  const actualizarVehiculo = useCallback(
    async (matricula: number, payload: Partial<VehiculoPayload>) => {
      const actualizado = await apiRequest<Vehiculo>(`/vehiculos/${matricula}`, {
        method: "PUT",
        body: JSON.stringify(payload),
      });
      setVehiculos((prev) =>
        prev.map((item) => (item.matricula === matricula ? actualizado : item))
      );
      return actualizado;
    },
    []
  );

  const eliminarVehiculo = useCallback(async (matricula: number) => {
    await apiRequest<void>(`/vehiculos/${matricula}`, {
      method: "DELETE",
    });
    setVehiculos((prev) => prev.filter((item) => item.matricula !== matricula));
  }, []);

  return {
    vehiculos,
    loading,
    error,
    recargar,
    crearVehiculo,
    actualizarVehiculo,
    eliminarVehiculo,
  };
}