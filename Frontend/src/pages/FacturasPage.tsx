 import { EmptyState } from "../components/ui/EmptyState";
import type { Factura } from "../types";

const API_BASE_URL =
  (import.meta.env.VITE_API_URL as string | undefined)?.trim() ||
  "http://127.0.0.1:8000";

interface FacturasPageProps {
  facturas: Factura[];
  loading: boolean;
  error: string | null;
  onAbrirNuevaFactura: () => void;
}

export function FacturasPage({
  facturas,
  loading,
  error,
  onAbrirNuevaFactura,
}: FacturasPageProps) {
  if (loading) {
    return (
      <div className="h-48 animate-pulse rounded-xl border border-slate-200 bg-white" />
    );
  }

  if (error) {
    return <EmptyState titulo="Error al cargar facturas" descripcion={error} />;
  }

  if (facturas.length === 0) {
    return (
      <EmptyState
        titulo="No hay facturas emitidas"
        descripcion="Genera una factura desde un servicio o desde el botón superior."
        accionLabel="Generar factura"
        onAccion={onAbrirNuevaFactura}
      />
    );
  }

  const handleDescargarRecibo = (facturaId: number | string) => {
    const base = API_BASE_URL.replace(/\/+$/, "");
    const enlace = document.createElement("a");
    enlace.href = `${base}/facturas/${facturaId}/recibo`;
    enlace.download = `recibo_factura_${facturaId}.txt`;
    document.body.appendChild(enlace);
    enlace.click();
    enlace.remove();
  };

  const handleImprimirRecibo = (f: Factura) => {
    const ventana = window.open("", "_blank", "width=420,height=600");
    if (!ventana) return;

    ventana.document.write(`
      <html>
        <head>
          <title>Recibo #${f.id}</title>
          <style>
            body { font-family: monospace; padding: 24px; color: #0f172a; }
            h2 { margin: 0 0 8px; font-size: 16px; text-align: center; }
            hr { border: none; border-top: 1px dashed #64748b; margin: 12px 0; }
            .fila { display: flex; justify-content: space-between; margin: 6px 0; font-size: 13px; }
            .total { font-weight: bold; font-size: 15px; }
          </style>
        </head>
        <body>
          <h2>PITT'S REFACCIONARIA Y TALLER</h2>
          <div style="text-align:center;font-size:12px;">Comprobante / Recibo</div>
          <hr />
          <div class="fila"><span>Folio:</span><span>#${f.id}</span></div>
          <div class="fila"><span>Servicio:</span><span>#${f.servicio}</span></div>
          <div class="fila"><span>DNI Cliente:</span><span>${f.dni}</span></div>
          <hr />
          <div class="fila"><span>IVA:</span><span>$${Number(f.iva).toFixed(2)}</span></div>
          <div class="fila total"><span>Total MXN:</span><span>$${Number(f.total).toFixed(2)}</span></div>
          <div class="fila"><span>Equivalente USD:</span><span>$${Number(f.dolar).toFixed(2)}</span></div>
          <hr />
          <div style="text-align:center;font-size:12px;">Gracias por su visita</div>
        </body>
      </html>
    `);
    ventana.document.close();
    ventana.focus();
    ventana.print();
  };

  return (
    <div className="overflow-x-auto rounded-xl border border-slate-200 bg-white">
      <table className="min-w-full divide-y divide-slate-200 text-left text-sm">
        <thead className="bg-slate-50 text-xs font-semibold text-slate-500 uppercase">
          <tr>
            <th className="px-4 py-3">Folio</th>
            <th className="px-4 py-3">Servicio</th>
            <th className="px-4 py-3">DNI Cliente</th>
            <th className="px-4 py-3">IVA</th>
            <th className="px-4 py-3">Total</th>
            <th className="px-4 py-3">Dólar</th>
            <th className="px-4 py-3 text-right">Recibo</th>
          </tr>
        </thead>
        <tbody className="divide-y divide-slate-100">
          {facturas.map((f) => (
            <tr key={f.id}>
              <td className="px-4 py-3 font-medium">#{f.id}</td>
              <td className="px-4 py-3">Servicio #{f.servicio}</td>
              <td className="px-4 py-3 font-mono text-xs">{f.dni}</td>
              <td className="px-4 py-3">${Number(f.iva).toFixed(2)}</td>
              <td className="px-4 py-3 font-semibold text-slate-900">
                ${Number(f.total).toFixed(2)}
              </td>
              <td className="px-4 py-3 text-slate-600">
                ${Number(f.dolar).toFixed(2)}
              </td>
              <td className="space-x-2 px-4 py-3 text-right">
                <button
                  type="button"
                  onClick={() => handleImprimirRecibo(f)}
                  className="rounded border border-slate-300 bg-white px-2.5 py-1 text-xs font-medium text-slate-700 hover:bg-slate-50"
                >
                  Imprimir
                </button>
                <button
                  type="button"
                  onClick={() => handleDescargarRecibo(f.id)}
                  className="rounded bg-slate-900 px-2.5 py-1 text-xs font-medium text-white hover:bg-slate-800"
                >
                  Guardar recibo
                </button>
              </td>
            </tr>
          ))}
        </tbody>
      </table>
    </div>
  );
}