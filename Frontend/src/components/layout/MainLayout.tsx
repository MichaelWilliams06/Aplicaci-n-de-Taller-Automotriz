import type { ReactNode } from "react";
import { Sidebar, type SeccionTaller } from "./Sidebar";

interface MainLayoutProps {
  titulo: string;
  subtitulo?: string;
  seccionActiva: SeccionTaller;
  onSeleccionarSeccion: (seccion: SeccionTaller) => void;
  serviciosAbiertos?: number;
  accionDerecha?: ReactNode;
  children: ReactNode;
}

export function MainLayout({
  titulo,
  subtitulo,
  seccionActiva,
  onSeleccionarSeccion,
  serviciosAbiertos = 0,
  accionDerecha,
  children,
}: MainLayoutProps) {
  return (
    <div className="min-h-screen bg-slate-50 text-slate-900 md:flex">
      <Sidebar
        seccionActiva={seccionActiva}
        onSeleccionar={onSeleccionarSeccion}
        serviciosAbiertos={serviciosAbiertos}
      />

      <div className="flex min-w-0 flex-1 flex-col">
        <header className="flex flex-wrap items-center justify-between gap-3 border-b border-slate-200 bg-white px-6 py-4">
          <div>
            <h2 className="text-lg font-bold text-slate-900">{titulo}</h2>
            {subtitulo && (
              <p className="text-xs text-slate-500">{subtitulo}</p>
            )}
          </div>

          {accionDerecha && <div className="flex items-center gap-2">{accionDerecha}</div>}
        </header>

        <main className="flex-1 p-6">{children}</main>
      </div>
    </div>
  );
}