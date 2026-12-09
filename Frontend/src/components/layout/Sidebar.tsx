 export type SeccionTaller =
  | "resumen"
  | "servicios"
  | "vehiculos"
  | "clientes"
  | "catalogos"
  | "facturas";

interface SidebarProps {
  seccionActiva: SeccionTaller;
  onSeleccionar: (seccion: SeccionTaller) => void;
  serviciosAbiertos?: number;
}

const ITEMS: { id: SeccionTaller; etiqueta: string; badgeKey?: "serviciosAbiertos" }[] = [
  { id: "resumen", etiqueta: "Resumen" },
  { id: "servicios", etiqueta: "Servicios", badgeKey: "serviciosAbiertos" },
  { id: "vehiculos", etiqueta: "Vehículos" },
  { id: "clientes", etiqueta: "Clientes" },
  { id: "catalogos", etiqueta: "Repuestos y Mecánicos" },
  { id: "facturas", etiqueta: "Facturas" },
];

export function Sidebar({
  seccionActiva,
  onSeleccionar,
  serviciosAbiertos = 0,
}: SidebarProps) {
  return (
    <aside className="flex w-full flex-col border-b border-slate-200 bg-white md:min-h-screen md:w-60 md:border-r md:border-b-0">
      <div className="border-b border-slate-100 px-5 py-4">
        <p className="text-xs font-semibold tracking-wider text-slate-400 uppercase">
          Taller Mecánico
        </p>
        <h1 className="mt-0.5 text-base font-bold text-slate-900">
          bd_taller_v1
        </h1>
      </div>

      <nav aria-label="Navegación principal" className="flex-1 space-y-1 p-3">
        {ITEMS.map((item) => {
          const activa = seccionActiva === item.id;
          const badgeCount =
            item.badgeKey === "serviciosAbiertos" ? serviciosAbiertos : 0;

          return (
            <button
              key={item.id}
              type="button"
              onClick={() => onSeleccionar(item.id)}
              className={`flex w-full items-center justify-between rounded-lg px-3 py-2 text-left text-sm font-medium transition ${
                activa
                  ? "bg-slate-900 text-white"
                  : "text-slate-600 hover:bg-slate-100 hover:text-slate-900"
              }`}
            >
              <span>{item.etiqueta}</span>
              {badgeCount > 0 && (
                <span
                  className={`rounded-full px-2 py-0.5 text-xs font-semibold ${
                    activa
                      ? "bg-white/20 text-white"
                      : "bg-blue-100 text-blue-800"
                  }`}
                >
                  {badgeCount}
                </span>
              )}
            </button>
          );
        })}
      </nav>
    </aside>
  );
}