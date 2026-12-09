interface EmptyStateProps {
  titulo: string;
  descripcion?: string;
  accionLabel?: string;
  onAccion?: () => void;
}

export function EmptyState({
  titulo,
  descripcion,
  accionLabel,
  onAccion,
}: EmptyStateProps) {
  return (
    <div className="flex flex-col items-center justify-center rounded-xl border border-dashed border-slate-300 bg-slate-50/70 px-6 py-10 text-center">
      <p className="text-sm font-semibold text-slate-800">{titulo}</p>
      {descripcion && (
        <p className="mt-1 max-w-md text-xs text-slate-500">{descripcion}</p>
      )}
      {accionLabel && onAccion && (
        <button
          type="button"
          onClick={onAccion}
          className="mt-4 rounded-lg bg-slate-900 px-3.5 py-2 text-xs font-medium text-white transition hover:bg-slate-800"
        >
          {accionLabel}
        </button>
      )}
    </div>
  );
}