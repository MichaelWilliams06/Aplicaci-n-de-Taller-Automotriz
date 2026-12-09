 import { useEffect, useState, type FormEvent } from "react";
import { Modal } from "../ui/Modal";
import type { Cliente, FacturaCreatePayload, Servicio } from "../../types";

interface FacturaModalProps {
  abierto: boolean;
  onCerrar: () => void;
  onGenerar: (payload: FacturaCreatePayload) => Promise<void> | void;
  onFacturaEmitida?: (facturaId?: number | string) => void;
  servicios: Servicio[];
  clientes: Cliente[];
  servicioPreseleccionado?: Servicio | null;
}

export function FacturaModal({
  abierto,
  onCerrar,
  onGenerar,
  onFacturaEmitida,
  servicios,
  clientes,
  servicioPreseleccionado,
}: FacturaModalProps) {
  const [servicioId, setServicioId] = useState<number>(0);
  const [dni, setDni] = useState<string>("");
  const [tipoCambio, setTipoCambio] = useState<string>("");
  const [enviando, setEnviando] = useState(false);
  const [error, setError] = useState<string | null>(null);

  useEffect(() => {
    if (abierto) {
      const inicialId =
        servicioPreseleccionado?.id ?? servicios[0]?.id ?? 0;
      setServicioId(inicialId);
      setDni("");
      setTipoCambio("");
      setError(null);
      setEnviando(false);
    }
  }, [abierto, servicioPreseleccionado, servicios]);

  const servicioSeleccionado = servicios.find((s) => s.id === servicioId);

  const handleSubmit = async (e: FormEvent) => {
    e.preventDefault();

    if (!servicioId) {
      setError("Selecciona un servicio para facturar.");
      return;
    }

    const dniNum = dni.trim() ? Number(dni) : undefined;
    const tcNum = tipoCambio.trim() ? Number(tipoCambio) : undefined;

    if (dniNum !== undefined && (Number.isNaN(dniNum) || dniNum <= 0)) {
      setError("Ingresa un DNI válido o déjalo vacío.");
      return;
    }

    if (tcNum !== undefined && (Number.isNaN(tcNum) || tcNum <= 0)) {
      setError("El tipo de cambio debe ser un número mayor que 0.");
      return;
    }

    const payload: FacturaCreatePayload = {
      servicio: servicioId,
      ...(dniNum !== undefined ? { dni: dniNum } : {}),
      ...(tcNum !== undefined ? { tipo_cambio: tcNum } : {}),
    };

    try {
      setEnviando(true);
      setError(null);
      await onGenerar(payload);
      onFacturaEmitida?.();
      onCerrar();
    } catch (err: unknown) {
      setError(
        err instanceof Error ? err.message : "No se pudo generar la factura."
      );
    } finally {
      setEnviando(false);
    }
  };

  return (
    <Modal
      abierto={abierto}
      onCerrar={onCerrar}
      titulo="Generar factura"
    >
      <form onSubmit={handleSubmit} className="space-y-4">
        {error && (
          <div className="rounded-lg border border-red-200 bg-red-50 px-3 py-2 text-xs text-red-700">
            {error}
          </div>
        )}

        <div>
          <label className="mb-1 block text-xs font-medium text-slate-700">
            Servicio
          </label>
          <select
            value={servicioId}
            onChange={(e) => setServicioId(Number(e.target.value))}
            className="w-full rounded-lg border border-slate-300 bg-white px-3 py-2 text-sm text-slate-900 focus:border-slate-500 focus:outline-none"
          >
            <option value={0} disabled>
              Selecciona un servicio
            </option>
            {servicios.map((s) => (
              <option key={s.id} value={s.id}>
                #{s.id} · {s.matricula} — {s.descripcion} ({s.estado})
              </option>
            ))}
          </select>
        </div>

        {servicioSeleccionado && (
          <div className="rounded-lg border border-slate-200 bg-slate-50 p-3 text-xs text-slate-600">
            <p className="font-semibold text-slate-800">
              Detalle del servicio #{servicioSeleccionado.id}
            </p>
            <p className="mt-1">
              Vehículo: <span className="font-medium">{servicioSeleccionado.matricula}</span> · Mano de obra:{" "}
              <span className="font-medium">${servicioSeleccionado.mano.toFixed(2)}</span>
            </p>
          </div>
        )}

        <div className="grid grid-cols-1 gap-4 sm:grid-cols-2">
          <div>
            <label className="mb-1 block text-xs font-medium text-slate-700">
              Cliente (DNI opcional)
            </label>
            <input
              list="lista-clientes-dni"
              type="number"
              placeholder="Ej. 12345678"
              value={dni}
              onChange={(e) => setDni(e.target.value)}
              className="w-full rounded-lg border border-slate-300 px-3 py-2 text-sm text-slate-900 focus:border-slate-500 focus:outline-none"
            />
            <datalist id="lista-clientes-dni">
              {clientes.map((c) => (
                <option key={c.dni} value={c.dni}>
                  {c.nombre} {c.ap}
                </option>
              ))}
            </datalist>
          </div>

          <div>
            <label className="mb-1 block text-xs font-medium text-slate-700">
              Tipo de cambio (opcional)
            </label>
            <input
              type="number"
              min={0.01}
              step="0.01"
              placeholder="Por defecto del backend"
              value={tipoCambio}
              onChange={(e) => setTipoCambio(e.target.value)}
              className="w-full rounded-lg border border-slate-300 px-3 py-2 text-sm text-slate-900 focus:border-slate-500 focus:outline-none"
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
            {enviando ? "Generando..." : "Emitir factura"}
          </button>
        </div>
      </form>
    </Modal>
  );
}