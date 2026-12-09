import { useState, type FormEvent } from "react";
import { EmptyState } from "../components/ui/EmptyState";
import type { Cliente, ClientePayload } from "../types";

interface ClientesPageProps {
  clientes: Cliente[];
  loading: boolean;
  error: string | null;
  onCrearCliente: (payload: ClientePayload) => Promise<void>;
  onEliminarCliente: (dni: number) => Promise<void>;
}

const INICIAL: ClientePayload = {
  dni: 0,
  nombre: "",
  ap: "",
  am: "",
  calle: "",
  numero: "",
  cp: "",
};

export function ClientesPage({
  clientes,
  loading,
  error,
  onCrearCliente,
  onEliminarCliente,
}: ClientesPageProps) {
  const [form, setForm] = useState<ClientePayload>(INICIAL);
  const [guardando, setGuardando] = useState(false);

  const handleSubmit = async (e: FormEvent) => {
    e.preventDefault();
    if (!form.dni || !form.nombre.trim() || !form.ap.trim()) return;
    setGuardando(true);
    try {
      await onCrearCliente({
        ...form,
        dni: Number(form.dni),
        nombre: form.nombre.trim(),
        ap: form.ap.trim(),
        am: form.am?.trim() || undefined,
      });
      setForm(INICIAL);
    } finally {
      setGuardando(false);
    }
  };

  if (loading) {
    return <div className="h-48 animate-pulse rounded-xl border border-slate-200 bg-white" />;
  }

  if (error) {
    return <EmptyState titulo="Error al cargar clientes" descripcion={error} />;
  }

  return (
    <div className="space-y-6">
      <form
        onSubmit={handleSubmit}
        className="grid grid-cols-1 gap-3 rounded-xl border border-slate-200 bg-white p-4 sm:grid-cols-2 lg:grid-cols-4"
      >
        <input
          type="number"
          placeholder="DNI"
          value={form.dni || ""}
          onChange={(e) => setForm({ ...form, dni: Number(e.target.value) })}
          className="rounded-lg border border-slate-300 px-3 py-2 text-sm"
          required
        />
        <input
          type="text"
          placeholder="Nombre"
          value={form.nombre}
          onChange={(e) => setForm({ ...form, nombre: e.target.value })}
          className="rounded-lg border border-slate-300 px-3 py-2 text-sm"
          required
        />
        <input
          type="text"
          placeholder="Apellido paterno"
          value={form.ap}
          onChange={(e) => setForm({ ...form, ap: e.target.value })}
          className="rounded-lg border border-slate-300 px-3 py-2 text-sm"
          required
        />
        <input
          type="text"
          placeholder="Apellido materno (opcional)"
          value={form.am ?? ""}
          onChange={(e) => setForm({ ...form, am: e.target.value })}
          className="rounded-lg border border-slate-300 px-3 py-2 text-sm"
        />
        <input
          type="text"
          placeholder="Calle"
          value={form.calle}
          onChange={(e) => setForm({ ...form, calle: e.target.value })}
          className="rounded-lg border border-slate-300 px-3 py-2 text-sm"
          required
        />
        <input
          type="text"
          placeholder="Número"
          value={form.numero}
          onChange={(e) => setForm({ ...form, numero: e.target.value })}
          className="rounded-lg border border-slate-300 px-3 py-2 text-sm"
          required
        />
        <input
          type="text"
          placeholder="Código postal"
          value={form.cp}
          onChange={(e) => setForm({ ...form, cp: e.target.value })}
          className="rounded-lg border border-slate-300 px-3 py-2 text-sm"
          required
        />
        <button
          type="submit"
          disabled={guardando}
          className="rounded-lg bg-slate-900 px-4 py-2 text-xs font-medium text-white hover:bg-slate-800 disabled:opacity-50"
        >
          {guardando ? "Guardando..." : "Agregar cliente"}
        </button>
      </form>

      {clientes.length === 0 ? (
        <EmptyState titulo="Sin clientes registrados" />
      ) : (
        <div className="overflow-x-auto rounded-xl border border-slate-200 bg-white">
          <table className="min-w-full divide-y divide-slate-200 text-left text-sm">
            <thead className="bg-slate-50 text-xs font-semibold text-slate-500 uppercase">
              <tr>
                <th className="px-4 py-3">DNI</th>
                <th className="px-4 py-3">Cliente</th>
                <th className="px-4 py-3">Dirección</th>
                <th className="px-4 py-3">C.P.</th>
                <th className="px-4 py-3 text-right">Acción</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-slate-100">
              {clientes.map((c) => (
                <tr key={c.dni}>
                  <td className="px-4 py-3 font-mono text-xs">{c.dni}</td>
                  <td className="px-4 py-3 font-medium">
                    {c.nombre} {c.ap} {c.am ?? ""}
                  </td>
                  <td className="px-4 py-3 text-slate-600">
                    {c.calle} #{c.numero}
                  </td>
                  <td className="px-4 py-3 text-slate-600">{c.cp}</td>
                  <td className="px-4 py-3 text-right">
                    <button
                      type="button"
                      onClick={() => void onEliminarCliente(c.dni)}
                      className="rounded border border-red-200 bg-red-50 px-2 py-1 text-xs text-red-700 hover:bg-red-100"
                    >
                      Eliminar
                    </button>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      )}
    </div>
  );
}