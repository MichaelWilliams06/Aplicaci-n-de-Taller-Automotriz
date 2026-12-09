import { useCallback, useEffect, useState } from "react";
import { mecanicosApi, repuestosApi } from "../api/catalogos";
import type {
  Mecanico,
  MecanicoPayload,
  Repuesto,
  RepuestoPayload,
} from "../types";

export function useCatalogos() {
  const [repuestos, setRepuestos] = useState<Repuesto[]>([]);
  const [mecanicos, setMecanicos] = useState<Mecanico[]>([]);
  const [loading, setLoading] = useState<boolean>(true);
  const [error, setError] = useState<string | null>(null);

  const recargar = useCallback(async () => {
    try {
      setLoading(true);
      setError(null);
      const [listaRepuestos, listaMecanicos] = await Promise.all([
        repuestosApi.listar(),
        mecanicosApi.listar(),
      ]);
      setRepuestos(listaRepuestos);
      setMecanicos(listaMecanicos);
    } catch (err: unknown) {
      setError(
        err instanceof Error ? err.message : "Error al cargar los catálogos."
      );
    } finally {
      setLoading(false);
    }
  }, []);

  useEffect(() => {
    void recargar();
  }, [recargar]);

  const crearRepuesto = useCallback(async (payload: RepuestoPayload) => {
    const creado = await repuestosApi.crear(payload);
    setRepuestos((prev) => [creado, ...prev]);
    return creado;
  }, []);

  const actualizarRepuesto = useCallback(
    async (id: number, payload: Partial<RepuestoPayload>) => {
      const actualizado = await repuestosApi.actualizar(id, payload);
      setRepuestos((prev) =>
        prev.map((item) => (item.id === id ? actualizado : item))
      );
      return actualizado;
    },
    []
  );

  const eliminarRepuesto = useCallback(async (id: number) => {
    await repuestosApi.eliminar(id);
    setRepuestos((prev) => prev.filter((item) => item.id !== id));
  }, []);

  const crearMecanico = useCallback(async (payload: MecanicoPayload) => {
    const creado = await mecanicosApi.crear(payload);
    setMecanicos((prev) => [creado, ...prev]);
    return creado;
  }, []);

  const actualizarMecanico = useCallback(
    async (id: number, payload: Partial<MecanicoPayload>) => {
      const actualizado = await mecanicosApi.actualizar(id, payload);
      setMecanicos((prev) =>
        prev.map((item) => (item.id === id ? actualizado : item))
      );
      return actualizado;
    },
    []
  );

  const eliminarMecanico = useCallback(async (id: number) => {
    await mecanicosApi.eliminar(id);
    setMecanicos((prev) => prev.filter((item) => item.id !== id));
  }, []);

  return {
    repuestos,
    mecanicos,
    loading,
    error,
    recargar,
    crearRepuesto,
    actualizarRepuesto,
    eliminarRepuesto,
    crearMecanico,
    actualizarMecanico,
    eliminarMecanico,
  };
}