 import { useState, type FormEvent } from "react";
import { EmptyState } from "../components/ui/EmptyState";
import type {
  Mecanico,
  MecanicoPayload,
  Repuesto,
  RepuestoPayload,
} from "../types";

interface CatalogosPageProps {
  repuestos: Repuesto[];
  mecanicos: Mecanico[];
  loading: boolean;
  error: string | null;
  onCrearRepuesto: (payload: RepuestoPayload) => Promise<void>;
  onCrearMecanico: (payload: MecanicoPayload) => Promise<void>;
}

function formatearPrecio(precio: unknown): string {
  if (precio === undefined || precio === null || precio === "") return "—";
  const num = typeof precio === "number" ? precio : Number(precio);
  return Number.isFinite(num) ? `$${num.toFixed(2)}` : "—";
}

export function CatalogosPage({
  repuestos,
  mecanicos,
  loading,
  error,
  onCrearRepuesto,
  onCrearMecanico,
}: CatalogosPageProps) {
  const [nombreRep, setNombreRep] = useState("");
  const [existenciaRep, setExistenciaRep] = useState(1);
  const [precioRep, setPrecioRep] = useState("");

  const [nombreMec, setNombreMec] = useState("");
  const [apMec, setApMec] = useState("");
  const [celMec, setCelMec] = useState("");

  if (loading) {
    return (
      <div className="h-48 animate-pulse rounded-xl border border-slate-200 bg-white" />
    );
  }

  if (error) {
    return <EmptyState titulo="Error al cargar catálogos" descripcion={error} />;
  }

  const listaRepuestos = Array.isArray(repuestos) ? repuestos : [];
  const listaMecanicos = Array.isArray(mecanicos) ? mecanicos : [];

  const handleRepuesto = async (e: FormEvent) => {
    e.preventDefault();
    if (!nombreRep.trim()) return;
    await onCrearRepuesto({
      nombre: nombreRep.trim(),
      existencia: Number(existenciaRep) || 0,
      ...(precioRep.trim() ? { precio: Number(precioRep) } : {}),
    });
    setNombreRep("");
    setExistenciaRep(1);
    setPrecioRep("");
  };

  const handleMecanico = async (e: FormEvent) => {
    e.preventDefault();
    if (!nombreMec.trim() || !apMec.trim() || !celMec.trim()) return;
    await onCrearMecanico({
      nombre: nombreMec.trim(),
      ap: apMec.trim(),
      celular: celMec.trim(),
      disponible: true,
    });
    setNombreMec("");
    setApMec("");
    setCelMec("");
  };

  return (
    <div className="grid grid-cols-1 gap-6 lg:grid-cols-2">
      <section className="space-y-4 rounded-xl border border-slate-200 bg-white p-4">
        <h3 className="text-sm font-bold text-slate-900">Repuestos</h3>
        <form onSubmit={handleRepuesto} className="flex flex-wrap gap-2">
          <input
            type="text"
            placeholder="Nombre del repuesto"
            value={nombreRep}
            onChange={(e) => setNombreRep(e.target.value)}
            className="min-w-40 flex-1 rounded-lg border border-slate-300 px-3 py-1.5 text-sm"
            required
          />
          <input
            type="number"
            min={0}
            placeholder="Stock"
            value={existenciaRep}
            onChange={(e) => setExistenciaRep(Number(e.target.value))}
            className="w-24 rounded-lg border border-slate-300 px-3 py-1.5 text-sm"
            required
          />
          <input
            type="number"
            min={0}
            step="0.01"
            placeholder="Precio"
            value={precioRep}
            onChange={(e) => setPrecioRep(e.target.value)}
            className="w-28 rounded-lg border border-slate-300 px-3 py-1.5 text-sm"
          />
          <button
            type="submit"
            className="rounded-lg bg-slate-900 px-3 py-1.5 text-xs font-medium text-white hover:bg-slate-800"
          >
            Agregar
          </button>
        </form>

        <div className="overflow-x-auto rounded-lg border border-slate-200">
          <table className="min-w-full divide-y divide-slate-200 text-left text-sm">
            <thead className="bg-slate-50 text-xs font-semibold text-slate-500 uppercase">
              <tr>
                <th className="px-3 py-2">#</th>
                <th className="px-3 py-2">Nombre</th>
                <th className="px-3 py-2">Stock</th>
                <th className="px-3 py-2">Precio</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-slate-100">
              {listaRepuestos.length === 0 ? (
                <tr>
                  <td colSpan={4} className="px-3 py-4 text-center text-xs text-slate-500">
                    Sin repuestos registrados.
                  </td>
                </tr>
              ) : (
                listaRepuestos.map((r) => (
                  <tr key={r.id} className="hover:bg-slate-50/70">
                    <td className="px-3 py-2 text-slate-500">#{r.id}</td>
                    <td className="px-3 py-2 font-medium text-slate-800">{r.nombre}</td>
                    <td className="px-3 py-2 text-slate-700">{r.existencia ?? 0}</td>
                    <td className="px-3 py-2 text-slate-700">{formatearPrecio(r.precio)}</td>
                  </tr>
                ))
              )}
            </tbody>
          </table>
        </div>
      </section>

      <section className="space-y-4 rounded-xl border border-slate-200 bg-white p-4">
        <h3 className="text-sm font-bold text-slate-900">Mecánicos</h3>
        <form onSubmit={handleMecanico} className="flex flex-wrap gap-2">
          <input
            type="text"
            placeholder="Nombre"
            value={nombreMec}
            onChange={(e) => setNombreMec(e.target.value)}
            className="w-32 flex-1 rounded-lg border border-slate-300 px-3 py-1.5 text-sm"
            required
          />
          <input
            type="text"
            placeholder="Apellido"
            value={apMec}
            onChange={(e) => setApMec(e.target.value)}
            className="w-32 flex-1 rounded-lg border border-slate-300 px-3 py-1.5 text-sm"
            required
          />
          <input
            type="text"
            placeholder="Celular"
            value={celMec}
            onChange={(e) => setCelMec(e.target.value)}
            className="w-32 rounded-lg border border-slate-300 px-3 py-1.5 text-sm"
            required
          />
          <button
            type="submit"
            className="rounded-lg bg-slate-900 px-3 py-1.5 text-xs font-medium text-white hover:bg-slate-800"
          >
            Agregar
          </button>
        </form>

        <div className="overflow-x-auto rounded-lg border border-slate-200">
          <table className="min-w-full divide-y divide-slate-200 text-left text-sm">
            <thead className="bg-slate-50 text-xs font-semibold text-slate-500 uppercase">
              <tr>
                <th className="px-3 py-2">#</th>
                <th className="px-3 py-2">Nombre</th>
                <th className="px-3 py-2">Celular</th>
                <th className="px-3 py-2">Estado</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-slate-100">
              {listaMecanicos.length === 0 ? (
                <tr>
                  <td colSpan={4} className="px-3 py-4 text-center text-xs text-slate-500">
                    Sin mecánicos registrados.
                  </td>
                </tr>
              ) : (
                listaMecanicos.map((m) => (
                  <tr key={m.id} className="hover:bg-slate-50/70">
                    <td className="px-3 py-2 text-slate-500">#{m.id}</td>
                    <td className="px-3 py-2 font-medium text-slate-800">
                      {`${m.nombre ?? ""} ${m.ap ?? ""} ${m.am ?? ""}`.trim() || "—"}
                    </td>
                    <td className="px-3 py-2 text-slate-700">{m.celular ?? "—"}</td>
                    <td className="px-3 py-2 text-slate-600">
                      {m.disponible ? "Disponible" : "Ocupado"}
                    </td>
                  </tr>
                ))
              )}
            </tbody>
          </table>
        </div>
      </section>
    </div>
  );
}