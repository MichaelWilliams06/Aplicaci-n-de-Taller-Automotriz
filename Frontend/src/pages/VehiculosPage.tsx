 import { useState, type FormEvent } from "react";
import { EmptyState } from "../components/ui/EmptyState";
import type { Cliente, Vehiculo, VehiculoPayload } from "../types";

interface VehiculosPageProps {
  vehiculos: Vehiculo[];
  clientes: Cliente[];
  loading: boolean;
  error: string | null;
  onCrearVehiculo: (payload: VehiculoPayload) => Promise<void>;
  onEliminarVehiculo: (id: number | string) => Promise<void>;
}

export function VehiculosPage({
  vehiculos,
  clientes,
  loading,
  error,
  onCrearVehiculo,
  onEliminarVehiculo,
}: VehiculosPageProps) {
  const [matricula, setMatricula] = useState("");
  const [dni, setDni] = useState<number | "">("");
  const [marca, setMarca] = useState("");
  const [modelo, setModelo] = useState("");
  const [anio, setAnio] = useState("");
  const [color, setColor] = useState("");
  const [guardando, setGuardando] = useState(false);

  const clientePorDni = new Map<number, string>(
    clientes.map((c) => [
      Number(c.dni),
      `${c.nombre ?? ""} ${c.ap ?? ""} ${c.am ?? ""}`.trim() || `DNI ${c.dni}`,
    ])
  );

  if (loading) {
    return (
      <div className="h-64 animate-pulse rounded-xl border border-slate-200 bg-white" />
    );
  }

  if (error) {
    return <EmptyState titulo="Error al cargar vehículos" descripcion={error} />;
  }

  const handleSubmit = async (e: FormEvent) => {
    e.preventDefault();
    if (!matricula.trim() || dni === "" || !modelo.trim()) return;

    const matriculaNum = Number(matricula);
    const payload: VehiculoPayload = {
      id: matriculaNum,
      matricula: matriculaNum,
      dni: Number(dni),
      marca: marca.trim() || "General",
      modelo: modelo.trim(),
      anio: anio.trim() || new Date().getFullYear(),
      ...(color.trim() ? { color: color.trim() } : {}),
    };

    try {
      setGuardando(true);
      await onCrearVehiculo(payload);
      setMatricula("");
      setDni("");
      setMarca("");
      setModelo("");
      setAnio("");
      setColor("");
    } finally {
      setGuardando(false);
    }
  };

  return (
    <div className="space-y-6">
      <section className="rounded-xl border border-slate-200 bg-white p-4 shadow-xs">
        <h3 className="mb-3 text-sm font-bold text-slate-900">
          Registrar vehículo
        </h3>
        <form onSubmit={handleSubmit} className="grid grid-cols-1 gap-3 sm:grid-cols-6">
          <input
            type="number"
            placeholder="Matrícula / ID"
            value={matricula}
            onChange={(e) => setMatricula(e.target.value)}
            className="rounded-lg border border-slate-300 px-3 py-1.5 text-sm"
            required
          />
          <select
            aria-label="Propietario del vehículo"
            value={dni}
            onChange={(e) => setDni(e.target.value ? Number(e.target.value) : "")}
            className="rounded-lg border border-slate-300 bg-white px-3 py-1.5 text-sm sm:col-span-2"
            required
          >
            <option value="">Selecciona propietario (DNI)...</option>
            {clientes.map((c) => (
              <option key={c.dni} value={c.dni}>
                {c.dni} — {`${c.nombre ?? ""} ${c.ap ?? ""}`.trim()}
              </option>
            ))}
          </select>
          <input
            type="text"
            placeholder="Marca (ej. Honda)"
            value={marca}
            onChange={(e) => setMarca(e.target.value)}
            className="rounded-lg border border-slate-300 px-3 py-1.5 text-sm"
          />
          <input
            type="text"
            placeholder="Modelo (ej. Civic)"
            value={modelo}
            onChange={(e) => setModelo(e.target.value)}
            className="rounded-lg border border-slate-300 px-3 py-1.5 text-sm"
            required
          />
          <div className="flex gap-2">
            <input
              type="text"
              maxLength={4}
              placeholder="Año"
              value={anio}
              onChange={(e) => setAnio(e.target.value)}
              className="w-20 rounded-lg border border-slate-300 px-3 py-1.5 text-sm"
            />
            <input
              type="text"
              placeholder="Color"
              value={color}
              onChange={(e) => setColor(e.target.value)}
              className="w-full rounded-lg border border-slate-300 px-3 py-1.5 text-sm"
            />
            <button
              type="submit"
              disabled={guardando}
              className="shrink-0 rounded-lg bg-slate-900 px-3.5 py-1.5 text-xs font-medium text-white hover:bg-slate-800 disabled:opacity-50"
            >
              Agregar
            </button>
          </div>
        </form>
      </section>

      {vehiculos.length === 0 ? (
        <EmptyState
          titulo="No hay vehículos registrados"
          descripcion="Registra la primera unidad vinculándola al DNI de un cliente."
        />
      ) : (
        <div className="overflow-x-auto rounded-xl border border-slate-200 bg-white shadow-xs">
          <table className="min-w-full divide-y divide-slate-200 text-left text-sm">
            <thead className="bg-slate-50 text-xs font-semibold text-slate-500 uppercase">
              <tr>
                <th className="px-4 py-3">Matrícula / ID</th>
                <th className="px-4 py-3">Propietario</th>
                <th className="px-4 py-3">DNI</th>
                <th className="px-4 py-3">Marca / Modelo</th>
                <th className="px-4 py-3">Año</th>
                <th className="px-4 py-3">Color</th>
                <th className="px-4 py-3 text-right">Acciones</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-slate-100">
              {vehiculos.map((v) => {
                const claveEliminacion = v.id ?? v.matricula ?? "";
                const nombrePropietario =
                  v.dni !== undefined && v.dni !== null
                    ? clientePorDni.get(Number(v.dni)) ?? "Sin nombre"
                    : "Sin nombre";

                return (
                  <tr key={String(v.id ?? v.matricula)} className="hover:bg-slate-50/70">
                    <td className="px-4 py-3 font-semibold text-slate-900">
                      {v.matricula ?? v.id}
                    </td>
                    <td className="px-4 py-3 text-slate-800">{nombrePropietario}</td>
                    <td className="px-4 py-3 text-slate-600">{v.dni ?? "—"}</td>
                    <td className="px-4 py-3 text-slate-700">
                      {`${v.marca ?? ""} ${v.modelo ?? ""}`.trim() || "—"}
                    </td>
                    <td className="px-4 py-3 text-slate-700">{v.anio ?? "—"}</td>
                    <td className="px-4 py-3 text-slate-700">{v.color ?? "—"}</td>
                    <td className="px-4 py-3 text-right">
                      <button
                        type="button"
                        onClick={() => void onEliminarVehiculo(claveEliminacion)}
                        className="rounded border border-red-200 bg-red-50 px-2.5 py-1 text-xs text-red-700 hover:bg-red-100"
                      >
                        Eliminar
                      </button>
                    </td>
                  </tr>
                );
              })}
            </tbody>
          </table>
        </div>
      )}
    </div>
  );
}