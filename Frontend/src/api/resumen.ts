import { apiRequest } from "./client";
import type { ResumenTaller } from "../types/resumen";

export type { ResumenTaller };

export const resumenApi = {
  obtener: () => apiRequest<ResumenTaller>("/resumen"),
};