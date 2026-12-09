 import { KpiCard } from "../components/ui/KpiCard";
import { EmptyState } from "../components/ui/EmptyState";
import type { ResumenTaller } from "../types";

interface ResumenPageProps {
  resumen: ResumenTaller | null;
  loading: boolean;
  error: string | null;
  onRecargar: () => Promise<void> | void;
  onNuevoServicio: () => void;
}

function contarElementos(valor: unknown): number {
  if (typeof valor === "number") return valor;
  if (Array.isArray(valor)) return valor.length;
  return 0;
}

export function ResumenPage({
  resumen,
  loading,
  error,
  onRecargar,
  onNuevoServicio,
}: ResumenPageProps) {
  if (loading) {
    return (
      <div className="grid grid-cols-1 gap-4 sm:grid-cols-2 lg:grid-cols-4">
        {Array.from({ length: 6 }).map((_, idx) => (
          <div
            key={idx}
            className="h-24 animate-pulse rounded-xl border border-slate-200 bg-white p-4"
          />
        ))}
      </div>
    );
  }

  if (error) {
    return (
      <EmptyState
        titulo="No se pudo cargar el resumen"
        descripcion={error}
        accionLabel="Reintentar"
        onAccion={() => void onRecargar()}
      />
    );
  }

  if (!resumen) {
    return (
      <EmptyState
        titulo="Sin datos de resumen disponibles"
        descripcion="Registra tu primer servicio para comenzar a ver métricas del taller."
        accionLabel="Nuevo servicio"
        onAccion={onNuevoServicio}
      />
    );
  }

  const totalServicios = contarElementos(resumen.servicios);
  const abiertos =
    typeof resumen.servicios_abiertos === "number"
      ? resumen.servicios_abiertos
      : Array.isArray(resumen.servicios)
        ? resumen.servicios.filter((s) => s.estado !== "Terminado").length
        : 0;
  const bajoStock =
    typeof resumen.bajo_stock === "number"
      ? resumen.bajo_stock
      : Array.isArray(resumen.repuestos)
        ? resumen.repuestos.filter((r) => (r.existencia ?? 0) <= 3).length
        : 0;

  return (
    <div className="space-y-6">
      <div className="grid grid-cols-1 gap-4 sm:grid-cols-2 lg:grid-cols-4">
        <KpiCard titulo="Servicios registrados" valor={totalServicios} />
        <KpiCard
          titulo="Servicios abiertos"
          valor={abiertos}
          subtitulo="Pendientes o en proceso"
          alerta={abiertos > 0}
        />
        <KpiCard
          titulo="Repuestos con bajo stock"
          valor={bajoStock}
          subtitulo="Requieren reposición"
          alerta={bajoStock > 0}
        />
        <KpiCard
          titulo="Facturas emitidas"
          valor={contarElementos(resumen.facturas)}
        />
        <KpiCard titulo="Clientes" valor={contarElementos(resumen.clientes)} />
        <KpiCard
          titulo="Vehículos"
          valor={contarElementos(resumen.vehiculos)}
        />
        <KpiCard
          titulo="Repuestos en catálogo"
          valor={contarElementos(resumen.repuestos)}
        />
        <KpiCard
          titulo="Mecánicos"
          valor={contarElementos(resumen.mecanicos)}
        />
      </div>
    </div>
  );
}