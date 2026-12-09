import { useCallback, useEffect, useState } from "react";
import { serviciosApi } from "../api/servicios";
import type { Servicio, ServicioPayload } from "../types";

export function useServicios() {
  const [servicios, setServicios] = useState<Servicio[]>([]);
  const [loading, setLoading] = useState<boolean>(true);
  const [error, setError] = useState<string | null>(null);

  const recargar = useCallback(async () => {
    try {
      setLoading(true);
      setError(null);
      const data = await serviciosApi.listar();
      setServicios(data);
    } catch (err: unknown) {
      setError(
        err instanceof Error ? err.message : "Error al cargar los servicios."
      );
    } finally {
      setLoading(false);
    }
  }, []);

  useEffect(() => {
    void recargar();
  }, [recargar]);

  const crearServicio = useCallback(
    async (payload: ServicioPayload) => {
      const creado = await serviciosApi.crear(payload);
      setServicios((prev) => [creado, ...prev]);
      return creado;
    },
    []
  );

  const actualizarServicio = useCallback(
    async (id: number, payload: Partial<ServicioPayload>) => {
      const actualizado = await serviciosApi.actualizar(id, payload);
      setServicios((prev) =>
        prev.map((item) => (item.id === id ? actualizado : item))
      );
      return actualizado;
    },
    []
  );

  const cambiarEstadoServicio = useCallback(
  async (id: number, estado: Servicio["estado"]) => {
    const resp = await serviciosApi.cambiarEstado(id, estado);
    const nuevoEstado =
      resp && typeof resp.estado === "string" && resp.estado.trim()
        ? (resp.estado as Servicio["estado"])
        : estado;

    setServicios((prev) =>
      prev.map((item) =>
        item.id === id ? { ...item, estado: nuevoEstado } : item
      )
    );
  },
  []
);

  const eliminarServicio = useCallback(async (id: number) => {
    await serviciosApi.eliminar(id);
    setServicios((prev) => prev.filter((item) => item.id !== id));
  }, []);

  return {
    servicios,
    loading,
    error,
    recargar,
    crearServicio,
    actualizarServicio,
    cambiarEstadoServicio,
    eliminarServicio,
  };
}