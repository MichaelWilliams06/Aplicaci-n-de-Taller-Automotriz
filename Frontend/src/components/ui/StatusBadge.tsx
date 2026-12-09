import type { Servicio } from "../../types";

interface StatusBadgeProps {
  estado: Servicio["estado"];
}

const STYLES: Record<string, string> = {
  Pendiente: "bg-amber-100 text-amber-800 border-amber-200",
  "En proceso": "bg-blue-100 text-blue-800 border-blue-200",
  Terminado: "bg-emerald-100 text-emerald-800 border-emerald-200",
};

export function StatusBadge({ estado }: StatusBadgeProps) {
  const style = STYLES[estado] ?? "bg-slate-100 text-slate-700 border-slate-200";

  return (
    <span
      className={`inline-flex items-center rounded-full border px-2.5 py-0.5 text-xs font-medium ${style}`}
    >
      {estado}
    </span>
  );
}