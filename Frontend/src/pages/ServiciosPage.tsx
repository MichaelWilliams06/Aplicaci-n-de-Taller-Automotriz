 import { useState } from "react";
import { StatusBadge } from "../components/ui/StatusBadge";
import { EmptyState } from "../components/ui/EmptyState";
import { ServicioFormModal } from "../components/taller/ServicioFormModal";
import { FacturaModal } from "../components/taller/FacturaModal";
import type {
  Cliente,
  EstadoServicio,
  FacturaCreatePayload,
  Mecanico,
  Repuesto,
  Servicio,
  ServicioPayload,
} from "../types";

interface ServiciosPageProps {
  servicios: Servicio[];
  mecanicos: Mecanico[];
  repuestos: Repuesto[];
  clientes: Cliente[];
  loading: boolean;
  error: string | null;
  modalAbierto: boolean;
  onAbrirNuevo: () => void;
  onCerrarModal: () => void;
  onGuardarServicio: (payload: ServicioPayload, id?: number) => Promise<void>;
  onCambiarEstado: (id: number, estado: Servicio["estado"]) => Promise<void>;
  onEliminarServicio: (id: number) => Promise<void>;
  onGenerarFactura: (payload: FacturaCreatePayload) => Promise<void>;
}

const ESTADOS_RAPIDOS: EstadoServicio[] = ["Pendiente", "En proceso", "Terminado"];

function normalizarEstado(estado: unknown): string {
  return typeof estado === "string" ? estado.trim().toLowerCase() : "";
}

function formatearFecha(fecha: unknown): string {
  if (typeof fecha === "string" && fecha.trim().length > 0) {
    return fecha.slice(0, 10);
  }
  return "—";
}

function formatearMoneda(monto: unknown): string {
  const valor = typeof monto === "number" ? monto : Number(monto);
  return `$${(Number.isFinite(valor) ? valor : 0).toFixed(2)}`;
}

export function ServiciosPage({
  servicios,
  mecanicos,
  repuestos,
  clientes,
  loading,
  error,
  modalAbierto,
  onAbrirNuevo,
  onCerrarModal,
  onGuardarServicio,
  onCambiarEstado,
  onEliminarServicio,
  onGenerarFactura,
}: ServiciosPageProps) {
  const [servicioEditando, setServicioEditando] = useState<Servicio | null>(null);
  const [servicioParaFactura, setServicioParaFactura] = useState<Servicio | null>(null);
  const [filtroEstado, setFiltroEstado] = useState<string>("Todos");

  const mecanicoPorId = new Map(
    mecanicos.map((m) => [m.id, `${m.nombre} ${m.ap}`])
  );
  const repuestoPorId = new Map(repuestos.map((r) => [r.id, r.nombre]));

  const serviciosFiltrados =
    filtroEstado === "Todos"
      ? servicios
      : servicios.filter(
          (s) => normalizarEstado(s.estado) === normalizarEstado(filtroEstado)
        );

  const handleEditar = (servicio: Servicio) => {
    setServicioEditando(servicio);
    onAbrirNuevo();
  };

  const handleCerrar = () => {
    setServicioEditando(null);
    onCerrarModal();
  };

  if (loading) {
    return (
      <div className="h-64 animate-pulse rounded-xl border border-slate-200 bg-white" />
    );
  }

  if (error) {
    return <EmptyState titulo="Error al cargar servicios" descripcion={error} />;
  }

  return (
    <div className="space-y-4">
      <div className="flex flex-wrap items-center gap-2">
        {["Todos", ...ESTADOS_RAPIDOS].map((estado) => (
          <button
            key={estado}
            type="button"
            onClick={() => setFiltroEstado(estado)}
            className={`rounded-lg px-3 py-1.5 text-xs font-medium transition ${
              filtroEstado === estado
                ? "bg-slate-900 text-white"
                : "border border-slate-200 bg-white text-slate-600 hover:bg-slate-50"
            }`}
          >
            {estado}
          </button>
        ))}
      </div>

      {serviciosFiltrados.length === 0 ? (
        <EmptyState
          titulo="No hay servicios para mostrar"
          descripcion="Cambia el filtro o registra una nueva orden de servicio."
          accionLabel="Nuevo servicio"
          onAccion={() => {
            setServicioEditando(null);
            onAbrirNuevo();
          }}
        />
      ) : (
        <div className="overflow-x-auto rounded-xl border border-slate-200 bg-white shadow-xs">
          <table className="min-w-full divide-y divide-slate-200 text-left text-sm">
            <thead className="bg-slate-50 text-xs font-semibold text-slate-500 uppercase">
              <tr>
                <th className="px-4 py-3">#</th>
                <th className="px-4 py-3">Fecha</th>
                <th className="px-4 py-3">Matrícula</th>
                <th className="px-4 py-3">Mecánico</th>
                <th className="px-4 py-3">Descripción</th>
                <th className="px-4 py-3">Repuesto</th>
                <th className="px-4 py-3">Mano obra</th>
                <th className="px-4 py-3">Estado</th>
                <th className="px-4 py-3 text-right">Acciones</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-slate-100">
              {serviciosFiltrados.map((s) => {
                const estadoActual = ESTADOS_RAPIDOS.find(
                  (est) => normalizarEstado(est) === normalizarEstado(s.estado)
                ) ?? "Pendiente";

                return (
                  <tr key={s.id} className="hover:bg-slate-50/70">
                    <td className="px-4 py-3 font-medium text-slate-700">#{s.id}</td>
                    <td className="px-4 py-3 text-slate-600">{formatearFecha(s.fecha)}</td>
                    <td className="px-4 py-3 font-semibold text-slate-900">
                      {s.matricula ?? "—"}
                    </td>
                    <td className="px-4 py-3 text-slate-700">
                      {mecanicoPorId.get(s.mecanico) ?? `ID ${s.mecanico ?? 0}`}
                    </td>
                    <td className="px-4 py-3 text-slate-700">{s.descripcion ?? ""}</td>
                    <td className="px-4 py-3 text-slate-600">
                      {s.repuesto
                        ? `${repuestoPorId.get(s.repuesto) ?? `#${s.repuesto}`} (${s.cant ?? 1})`
                        : "—"}
                    </td>
                    <td className="px-4 py-3 font-medium text-slate-800">
                      {formatearMoneda(s.mano)}
                    </td>
                    <td className="px-4 py-3">
                      <div className="flex items-center gap-2">
                        <StatusBadge estado={s.estado || "Pendiente"} />
                        <select
                          aria-label={`Cambiar estado del servicio ${s.id}`}
                          value={estadoActual}
                          onChange={(e) =>
                            void onCambiarEstado(s.id, e.target.value as EstadoServicio)
                          }
                          className="rounded border border-slate-200 bg-white px-1.5 py-0.5 text-xs text-slate-700"
                        >
                          {ESTADOS_RAPIDOS.map((est) => (
                            <option key={est} value={est}>
                              {est}
                            </option>
                          ))}
                        </select>
                      </div>
                    </td>
                    <td className="px-4 py-3 text-right">
                      <div className="inline-flex items-center gap-1.5">
                        <button
                          type="button"
                          onClick={() => handleEditar(s)}
                          className="rounded border border-slate-200 px-2 py-1 text-xs text-slate-700 hover:bg-slate-100"
                        >
                          Editar
                        </button>
                        <button
                          type="button"
                          onClick={() => setServicioParaFactura(s)}
                          className="rounded border border-emerald-200 bg-emerald-50 px-2 py-1 text-xs font-medium text-emerald-800 hover:bg-emerald-100"
                        >
                          Facturar
                        </button>
                        <button
                          type="button"
                          onClick={() => void onEliminarServicio(s.id)}
                          className="rounded border border-red-200 bg-red-50 px-2 py-1 text-xs text-red-700 hover:bg-red-100"
                        >
                          Eliminar
                        </button>
                      </div>
                    </td>
                  </tr>
                );
              })}
            </tbody>
          </table>
        </div>
      )}

      <ServicioFormModal
        abierto={modalAbierto}
        onCerrar={handleCerrar}
        onGuardar={onGuardarServicio}
        mecanicos={mecanicos}
        repuestos={repuestos}
        servicioInicial={servicioEditando}
      />

      <FacturaModal
        abierto={servicioParaFactura !== null}
        onCerrar={() => setServicioParaFactura(null)}
        onGenerar={onGenerarFactura}
        servicios={servicios}
        clientes={clientes}
        servicioPreseleccionado={servicioParaFactura}
      />
    </div>
  );
}