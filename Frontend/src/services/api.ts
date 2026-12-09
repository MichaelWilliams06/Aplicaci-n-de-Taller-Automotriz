import type {
  Mecanico,
  Repuesto,
  Servicio,
  ServicioPayload,
} from '../types';

const API_URL = import.meta.env.VITE_API_URL || 'http://127.0.0.1:8000';

async function request<T>(path: string, options?: RequestInit): Promise<T> {
  const headers = new Headers(options?.headers);

  if (!headers.has('Content-Type') && options?.body) {
    headers.set('Content-Type', 'application/json');
  }

  const res = await fetch(`${API_URL}${path}`, {
    ...options,
    headers,
  });

  if (!res.ok) {
    const err = await res.json().catch(() => ({ detail: 'Error en el servidor' }));
    const detail = err?.detail;
    const mensaje =
      typeof detail === 'string'
        ? detail
        : Array.isArray(detail)
          ? detail.map((d) => d.msg || JSON.stringify(d)).join(' | ')
          : err?.message || `Error ${res.status}`;
    throw new Error(mensaje);
  }

  if (res.status === 204) {
    return undefined as T;
  }

  return res.json();
}

export const api = {
  // Servicios
  getServicios: () => request<Servicio[]>('/servicios'),
  crearServicio: (payload: ServicioPayload) =>
    request<Servicio>('/servicios', {
      method: 'POST',
      body: JSON.stringify(payload),
    }),
  actualizarServicio: (id: number, payload: Partial<ServicioPayload>) =>
    request<Servicio>(`/servicios/${id}`, {
      method: 'PUT', // o 'PATCH' según tu router en FastAPI
      body: JSON.stringify(payload),
    }),
  eliminarServicio: (id: number) =>
    request<void>(`/servicios/${id}`, {
      method: 'DELETE',
    }),

  // Catálogos de apoyo
  getMecanicos: () => request<Mecanico[]>('/mecanicos'),
  getRepuestos: () => request<Repuesto[]>('/repuestos'),
};