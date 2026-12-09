import { useMemo, useState } from "react";
import { MainLayout } from "./components/layout/MainLayout";
import type { SeccionTaller } from "./components/layout/Sidebar";
import { FacturaModal } from "./components/taller/FacturaModal";
import {
  useCatalogos,
  useClientes,
  useFacturas,
  useResumenTaller,
  useServicios,
  useVehiculos,
} from "./hooks";
import {
  CatalogosPage,
  ClientesPage,
  FacturasPage,
  ResumenPage,
  ServiciosPage,
  VehiculosPage,
} from "./pages";
import type { FacturaCreatePayload, Servicio, ServicioPayload } from "./types";

const CONFIG_SECCION: Record<
  SeccionTaller,
  { titulo: string; subtitulo: string }
> = {
  resumen: {
    titulo: "Resumen del taller",
    subtitulo: "Indicadores generales, órdenes abiertas y control de inventario",
  },
  servicios: {
    titulo: "Órdenes de servicio",
    subtitulo: "Seguimiento de reparaciones, asignación de mecánicos y estados",
  },
  vehiculos: {
    titulo: "Vehículos",
    subtitulo: "Padrón de unidades registradas y asignación por propietario",
  },
  clientes: {
    titulo: "Clientes",
    subtitulo: "Registro y consulta de clientes por DNI y domicilio",
  },
  catalogos: {
    titulo: "Repuestos y mecánicos",
    subtitulo: "Existencias de refacciones y disponibilidad del personal",
  },
  facturas: {
    titulo: "Facturación",
    subtitulo: "Comprobantes generados, IVA, totales y tipo de cambio",
  },
};

export function App() {
  const [seccionActiva, setSeccionActiva] = useState<SeccionTaller>("resumen");
  const [modalServicioAbierto, setModalServicioAbierto] = useState(false);
  const [modalFacturaAbierto, setModalFacturaAbierto] = useState(false);

  const resumenHook = useResumenTaller();
  const serviciosHook = useServicios();
  const vehiculosHook = useVehiculos();
  const catalogosHook = useCatalogos();
  const clientesHook = useClientes();
  const facturasHook = useFacturas();

  const serviciosAbiertos = useMemo(() => {
    if (resumenHook.resumen?.servicios_abiertos !== undefined) {
      return resumenHook.resumen.servicios_abiertos;
    }
    return serviciosHook.servicios.filter((s) => s.estado !== "Terminado").length;
  }, [resumenHook.resumen, serviciosHook.servicios]);

  const sincronizarTodo = async (refrescarCatalogos = false) => {
    const tareas: Promise<unknown>[] = [resumenHook.recargar()];
    if (refrescarCatalogos) {
      tareas.push(catalogosHook.recargar());
    }
    await Promise.all(tareas);
  };

  const handleGuardarServicio = async (
    payload: ServicioPayload,
    servicioId?: number
  ) => {
    if (servicioId !== undefined) {
      await serviciosHook.actualizarServicio(servicioId, payload);
    } else {
      await serviciosHook.crearServicio(payload);
    }
    await sincronizarTodo(Boolean(payload.repuesto));
  };

  const handleCambiarEstado = async (
    id: number,
    estado: Servicio["estado"]
  ) => {
    await serviciosHook.cambiarEstadoServicio(id, estado);
    await Promise.all([
      serviciosHook.recargar(),
      resumenHook.recargar(),
    ]);
  };

  const handleEliminarServicio = async (id: number) => {
    await serviciosHook.eliminarServicio(id);
    await sincronizarTodo(true);
  };

  const handleGenerarFactura = async (payload: FacturaCreatePayload) => {
    await facturasHook.generarFactura(payload);
    await sincronizarTodo(true);
  };

  const accionDerecha = (() => {
    if (seccionActiva === "servicios" || seccionActiva === "resumen") {
      return (
        <button
          type="button"
          onClick={() => {
            setSeccionActiva("servicios");
            setModalServicioAbierto(true);
          }}
          className="rounded-lg bg-slate-900 px-3.5 py-2 text-xs font-medium text-white transition hover:bg-slate-800"
        >
          + Nuevo servicio
        </button>
      );
    }

    if (seccionActiva === "facturas") {
      return (
        <button
          type="button"
          onClick={() => setModalFacturaAbierto(true)}
          className="rounded-lg bg-slate-900 px-3.5 py-2 text-xs font-medium text-white transition hover:bg-slate-800"
        >
          + Generar factura
        </button>
      );
    }

    return null;
  })();

  const meta = CONFIG_SECCION[seccionActiva];

  return (
    <>
      <MainLayout
        titulo={meta.titulo}
        subtitulo={meta.subtitulo}
        seccionActiva={seccionActiva}
        onSeleccionarSeccion={setSeccionActiva}
        serviciosAbiertos={serviciosAbiertos}
        accionDerecha={accionDerecha}
      >
        {seccionActiva === "resumen" && (
          <ResumenPage
            resumen={resumenHook.resumen}
            loading={resumenHook.loading}
            error={resumenHook.error}
            onRecargar={resumenHook.recargar}
            onNuevoServicio={() => {
              setSeccionActiva("servicios");
              setModalServicioAbierto(true);
            }}
          />
        )}

        {seccionActiva === "servicios" && (
          <ServiciosPage
            servicios={serviciosHook.servicios}
            mecanicos={catalogosHook.mecanicos}
            repuestos={catalogosHook.repuestos}
            clientes={clientesHook.clientes}
            loading={serviciosHook.loading}
            error={serviciosHook.error}
            modalAbierto={modalServicioAbierto}
            onAbrirNuevo={() => setModalServicioAbierto(true)}
            onCerrarModal={() => setModalServicioAbierto(false)}
            onGuardarServicio={handleGuardarServicio}
            onCambiarEstado={handleCambiarEstado}
            onEliminarServicio={handleEliminarServicio}
            onGenerarFactura={handleGenerarFactura}
          />
        )}

        {seccionActiva === "vehiculos" && (
          <VehiculosPage
            vehiculos={vehiculosHook.vehiculos}
            clientes={clientesHook.clientes}
            loading={vehiculosHook.loading}
            error={vehiculosHook.error}
            onCrearVehiculo={async (payload) => {
              await vehiculosHook.crearVehiculo(payload);
              await resumenHook.recargar();
            }}
            onEliminarVehiculo={async (id) => {
              const matriculaNum = Number(id);
              if (!Number.isNaN(matriculaNum)) {
                await vehiculosHook.eliminarVehiculo(matriculaNum);
                await resumenHook.recargar();
              }
            }}
          />
        )}

        {seccionActiva === "clientes" && (
          <ClientesPage
            clientes={clientesHook.clientes}
            loading={clientesHook.loading}
            error={clientesHook.error}
            onCrearCliente={async (payload) => {
              await clientesHook.crearCliente(payload);
              await resumenHook.recargar();
            }}
            onEliminarCliente={async (dni) => {
              await clientesHook.eliminarCliente(dni);
              await resumenHook.recargar();
            }}
          />
        )}

        {seccionActiva === "catalogos" && (
          <CatalogosPage
            repuestos={catalogosHook.repuestos}
            mecanicos={catalogosHook.mecanicos}
            loading={catalogosHook.loading}
            error={catalogosHook.error}
            onCrearRepuesto={async (payload) => {
              await catalogosHook.crearRepuesto(payload);
              await resumenHook.recargar();
            }}
            onCrearMecanico={async (payload) => {
              await catalogosHook.crearMecanico(payload);
              await resumenHook.recargar();
            }}
          />
        )}

        {seccionActiva === "facturas" && (
          <FacturasPage
            facturas={facturasHook.facturas}
            loading={facturasHook.loading}
            error={facturasHook.error}
            onAbrirNuevaFactura={() => setModalFacturaAbierto(true)}
          />
        )}
      </MainLayout>

      <FacturaModal
        abierto={modalFacturaAbierto}
        onCerrar={() => setModalFacturaAbierto(false)}
        onGenerar={handleGenerarFactura}
        servicios={serviciosHook.servicios}
        clientes={clientesHook.clientes}
      />
    </>
  );
}

export default App;