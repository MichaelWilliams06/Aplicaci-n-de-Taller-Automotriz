import { useEffect, useState, type FormEvent } from "react";
import { Modal } from "../ui/Modal";
import type {
  EstadoServicio,
  Mecanico,
  Repuesto,
  Servicio,
  ServicioPayload,
} from "../../types";

interface ServicioFormModalProps {
  abierto: boolean;
  onCerrar: () => void;
  onGuardar: (payload: ServicioPayload, servicioId?: number) => Promise<void> | void;
  mecanicos: Mecanico[];
  repuestos: Repuesto[];
  servicioInicial?: Servicio | null;
}

const ESTADOS: EstadoServicio[] = ["Pendiente", "En proceso", "Terminado"];

function obtenerFechaHoy(): string {
  return new Date().toISOString().slice(0, 10);
}

function crearEstadoInicial(
  servicio?: Servicio | null,
  primerMecanicoId?: number
): ServicioPayload {
  if (servicio) {
    return {
      fecha: servicio.fecha ? servicio.fecha.slice(0, 10) : obtenerFechaHoy(),
      matricula: servicio.matricula ? String(servicio.matricula) : "",
      mecanico: Number(servicio.mecanico) || primerMecanicoId || 0,
      descripcion: servicio.descripcion ?? "",
      mano: Number(servicio.mano) || 0,
      repuesto: servicio.repuesto ?? null,
      cant: servicio.cant ?? 1,
      estado: servicio.estado ?? "Pendiente",
    };
  }

  return {
    fecha: obtenerFechaHoy(),
    matricula: "",
    mecanico: primerMecanicoId ?? 0,
    descripcion: "",
    mano: 0,
    repuesto: null,
    cant: 1,
    estado: "Pendiente",
  };
}

export function ServicioFormModal({
  abierto,
  onCerrar,
  onGuardar,
  mecanicos,
  repuestos,
  servicioInicial,
}: ServicioFormModalProps) {
  const [form, setForm] = useState<ServicioPayload>(() =>
    crearEstadoInicial(servicioInicial, mecanicos[0]?.id)
  );
  const [enviando, setEnviando] = useState(false);
  const [error, setError] = useState<string | null>(null);

  useEffect(() => {
    if (abierto) {
      setForm(crearEstadoInicial(servicioInicial, mecanicos[0]?.id));
      setError(null);
      setEnviando(false);
    }
  }, [abierto, servicioInicial, mecanicos]);

  const handleSubmit = async (e: FormEvent) => {
    e.preventDefault();

    const matriculaTexto = String(form.matricula ?? "").trim();
    const descripcionTexto = String(form.descripcion ?? "").trim();

    if (!matriculaTexto) {
      setError("Ingresa la matrícula del vehículo.");
      return;
    }

    const matriculaNum = Number(matriculaTexto);
    if (Number.isNaN(matriculaNum) || matriculaNum <= 0) {
      setError("Ingresa una matrícula numérica válida.");
      return;
    }

    if (!form.mecanico) {
      setError("Selecciona un mecánico asignado.");
      return;
    }
    if (!descripcionTexto) {
      setError("Describe el servicio a realizar.");
      return;
    }
    if (Number(form.mano) < 0) {
      setError("El costo de mano de obra no puede ser negativo.");
      return;
    }

    const payloadLimpio: ServicioPayload = {
      ...form,
      matricula: matriculaNum as unknown as string,
      descripcion: descripcionTexto,
      mano: Number(form.mano) || 0,
      repuesto: form.repuesto ? Number(form.repuesto) : null,
      cant: form.repuesto ? Math.max(1, Number(form.cant) || 1) : 0,
    };

    try {
      setEnviando(true);
      setError(null);
      await onGuardar(payloadLimpio, servicioInicial?.id);
      onCerrar();
    } catch (err: unknown) {
      setError(
        err instanceof Error ? err.message : "No se pudo guardar el servicio."
      );
    } finally {
      setEnviando(false);
    }
  };

  return (
    <Modal
      abierto={abierto}
      onCerrar={onCerrar}
      titulo={servicioInicial ? `Editar servicio #${servicioInicial.id}` : "Nuevo servicio"}
    >
      <form onSubmit={handleSubmit} className="space-y-4">
        {error && (
          <div className="rounded-lg border border-red-200 bg-red-50 px-3 py-2 text-xs text-red-700">
            {error}
          </div>
        )}

        <div className="grid grid-cols-1 gap-4 sm:grid-cols-2">
          <div>
            <label className="mb-1 block text-xs font-medium text-slate-700">
              Fecha
            </label>
            <input
              type="date"
              value={form.fecha}
              onChange={(e) => setForm({ ...form, fecha: e.target.value })}
              className="w-full rounded-lg border border-slate-300 px-3 py-2 text-sm text-slate-900 focus:border-slate-500 focus:outline-none"
              required
            />
          </div>

          <div>
            <label className="mb-1 block text-xs font-medium text-slate-700">
              Matrícula / Placa
            </label>
            <input
              type="text"
              placeholder="Ej. 101"
              value={form.matricula}
              onChange={(e) => setForm({ ...form, matricula: e.target.value })}
              className="w-full rounded-lg border border-slate-300 px-3 py-2 text-sm text-slate-900 focus:border-slate-500 focus:outline-none"
              required
            />
          </div>
        </div>

        <div className="grid grid-cols-1 gap-4 sm:grid-cols-2">
          <div>
            <label className="mb-1 block text-xs font-medium text-slate-700">
              Mecánico
            </label>
            <select
              value={form.mecanico}
              onChange={(e) =>
                setForm({ ...form, mecanico: Number(e.target.value) })
              }
              className="w-full rounded-lg border border-slate-300 bg-white px-3 py-2 text-sm text-slate-900 focus:border-slate-500 focus:outline-none"
            >
              <option value={0} disabled>
                Selecciona un mecánico
              </option>
              {mecanicos.map((m) => (
                <option key={m.id} value={m.id}>
                  {m.nombre} {m.ap} {m.disponible ? "" : "(No disponible)"}
                </option>
              ))}
            </select>
          </div>

          <div>
            <label className="mb-1 block text-xs font-medium text-slate-700">
              Estado
            </label>
            <select
              value={form.estado}
              onChange={(e) =>
                setForm({ ...form, estado: e.target.value as EstadoServicio })
              }
              className="w-full rounded-lg border border-slate-300 bg-white px-3 py-2 text-sm text-slate-900 focus:border-slate-500 focus:outline-none"
            >
              {ESTADOS.map((est) => (
                <option key={est} value={est}>
                  {est}
                </option>
              ))}
            </select>
          </div>
        </div>

        <div>
          <label className="mb-1 block text-xs font-medium text-slate-700">
            Descripción del trabajo
          </label>
          <textarea
            rows={2}
            placeholder="Cambio de balatas delanteras, revisión de frenos..."
            value={form.descripcion}
            onChange={(e) => setForm({ ...form, descripcion: e.target.value })}
            className="w-full rounded-lg border border-slate-300 px-3 py-2 text-sm text-slate-900 focus:border-slate-500 focus:outline-none"
            required
          />
        </div>

        <div className="grid grid-cols-1 gap-4 sm:grid-cols-3">
          <div>
            <label className="mb-1 block text-xs font-medium text-slate-700">
              Mano de obra ($)
            </label>
            <input
              type="number"
              min={0}
              step="0.01"
              value={form.mano}
              onChange={(e) =>
                setForm({ ...form, mano: Number(e.target.value) })
              }
              className="w-full rounded-lg border border-slate-300 px-3 py-2 text-sm text-slate-900 focus:border-slate-500 focus:outline-none"
            />
          </div>

          <div>
            <label className="mb-1 block text-xs font-medium text-slate-700">
              Repuesto
            </label>
            <select
              value={form.repuesto ?? ""}
              onChange={(e) => {
                const val = e.target.value;
                setForm({
                  ...form,
                  repuesto: val === "" ? null : Number(val),
                  cant: val === "" ? 0 : Math.max(1, form.cant || 1),
                });
              }}
              className="w-full rounded-lg border border-slate-300 bg-white px-3 py-2 text-sm text-slate-900 focus:border-slate-500 focus:outline-none"
            >
              <option value="">Sin repuesto</option>
              {repuestos.map((r) => (
                <option key={r.id} value={r.id}>
                  {r.nombre} (Stock: {r.existencia})
                </option>
              ))}
            </select>
          </div>

          <div>
            <label className="mb-1 block text-xs font-medium text-slate-700">
              Cantidad
            </label>
            <input
              type="number"
              min={1}
              disabled={!form.repuesto}
              value={form.repuesto ? form.cant ?? 1 : 0}
              onChange={(e) =>
                setForm({ ...form, cant: Number(e.target.value) })
              }
              className="w-full rounded-lg border border-slate-300 px-3 py-2 text-sm text-slate-900 disabled:bg-slate-100 disabled:text-slate-400 focus:border-slate-500 focus:outline-none"
            />
          </div>
        </div>

        <div className="flex justify-end gap-2 border-t border-slate-100 pt-4">
          <button
            type="button"
            onClick={onCerrar}
            disabled={enviando}
            className="rounded-lg border border-slate-300 px-4 py-2 text-xs font-medium text-slate-700 transition hover:bg-slate-50 disabled:opacity-50"
          >
            Cancelar
          </button>
          <button
            type="submit"
            disabled={enviando}
            className="rounded-lg bg-slate-900 px-4 py-2 text-xs font-medium text-white transition hover:bg-slate-800 disabled:opacity-50"
          >
            {enviando ? "Guardando..." : "Guardar servicio"}
          </button>
        </div>
      </form>
    </Modal>
  );
}