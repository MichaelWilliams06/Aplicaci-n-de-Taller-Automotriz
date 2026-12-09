# Aplicación de Taller Automotriz (`bd_taller_v1`)

Sistema web de gestión para taller automotriz y refaccionaria (**Pitt's Refaccionaria y Taller**) construido con **React + TypeScript + Vite**, **FastAPI + SQLAlchemy** y **PostgreSQL**.

## Estructura del proyecto

- `Frontend/`: interfaz web en React, TypeScript y Vite (`http://localhost:5173`) con vistas de Resumen, Servicios, Vehículos, Clientes, Repuestos y Mecánicos, y Facturas.
- `Backend/`: API REST con FastAPI y Uvicorn (`http://127.0.0.1:8000`), modelos ORM en SQLAlchemy y generación/descarga de recibos (`GET /facturas/{fac_id}/recibo`).
- `database/schema.sql`: script SQL de referencia con tablas y alteraciones de esquema para `bd_taller_automotriz`.

## 1. Levantar PostgreSQL (`bd_taller_automotriz`)

1. Asegúrate de tener el servicio de PostgreSQL en ejecución y crea la base de datos `bd_taller_automotriz` (desde `psql` o pgAdmin):
   ```sql
   CREATE DATABASE bd_taller_automotriz;
