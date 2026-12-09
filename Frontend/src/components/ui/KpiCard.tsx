interface KpiCardProps {
  titulo: string;
  valor: number | string;
  subtitulo?: string;
  alerta?: boolean;
}

export function KpiCard({
  titulo,
  valor,
  subtitulo,
  alerta = false,
}: KpiCardProps) {
  return (
    <div
      className={`rounded-xl border p-4 shadow-sm transition-colors ${
        alerta
          ? "border-red-200 bg-red-50/60"
          : "border-slate-200 bg-white"
      }`}
    >
      <p className="text-sm font-medium text-slate-500">{titulo}</p>
      <p
        className={`mt-1 text-2xl font-bold ${
          alerta ? "text-red-700" : "text-slate-900"
        }`}
      >
        {valor}
      </p>
      {subtitulo && (
        <p className="mt-1 text-xs text-slate-500">{subtitulo}</p>
      )}
    </div>
  );
}