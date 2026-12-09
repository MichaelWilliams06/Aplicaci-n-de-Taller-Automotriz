import { useCallback, useEffect, useState } from "react";
import { clientesApi } from "../api/clientes";
import type { Cliente, ClientePayload } from "../types";

export function useClientes() {
  const [clientes, setClientes] = useState<Cliente[]>([]);
  const [loading, setLoading] = useState<boolean>(true);
  const [error, setError] = useState<string | null>(null);

  const recargar = useCallback(async () => {
    try {
      setLoading(true);
      setError(null);
      const data = await clientesApi.listar();
      setClientes(data);
    } catch (err: unknown) {
      setError(
        err instanceof Error ? err.message : "Error al cargar los clientes."
      );
    } finally {
      setLoading(false);
    }
  }, []);

  useEffect(() => {
    void recargar();
  }, [recargar]);

  const crearCliente = useCallback(async (payload: ClientePayload) => {
    const creado = await clientesApi.crear(payload);
    setClientes((prev) => [creado, ...prev]);
    return creado;
  }, []);

  const actualizarCliente = useCallback(
    async (dni: number, payload: Partial<ClientePayload>) => {
      const actualizado = await clientesApi.actualizar(dni, payload);
      setClientes((prev) =>
        prev.map((item) => (item.dni === dni ? actualizado : item))
      );
      return actualizado;
    },
    []
  );

  const eliminarCliente = useCallback(async (dni: number) => {
    await clientesApi.eliminar(dni);
    setClientes((prev) => prev.filter((item) => item.dni !== dni));
  }, []);

  return {
    clientes,
    loading,
    error,
    recargar,
    crearCliente,
    actualizarCliente,
    eliminarCliente,
  };
}