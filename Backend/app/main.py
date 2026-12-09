from datetime import datetime
from decimal import Decimal, ROUND_HALF_UP
from fastapi import Depends, FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import Response
from pydantic import BaseModel, ConfigDict
from sqlalchemy import func, select
from sqlalchemy.orm import Session

from app.database import get_db
from app.models import Cliente, Factura, Mecanico, Repuesto, Servicio, Vehiculo

# Si las tablas ya existen en bd_taller_automotriz, evita crear tablas paralelas:
# from app.database import Base, engine
# Base.metadata.create_all(bind=engine)

app = FastAPI(title="Pitt's Refaccionaria y Taller API")

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=False,
    allow_methods=["*"],
    allow_headers=["*"],
)

IVA_RATE = Decimal("0.16")
TIPO_CAMBIO = Decimal("17.5")


def _normalizar_disponible(valor: object) -> bool:
    if isinstance(valor, bool):
        return valor
    if isinstance(valor, str):
        return valor.strip().lower() in {"si", "sí", "true", "1", "disponible"}
    return bool(valor)


def _serializar_mecanico(m: Mecanico) -> dict:
    return {
        "id": getattr(m, "id", None) or getattr(m, "id_mecanico", 0),
        "nombre": getattr(m, "nombre", None) or getattr(m, "mec_nombre", "") or "",
        "ap": getattr(m, "ap", None) or getattr(m, "apellido_pat", "") or "",
        "am": getattr(m, "am", None) or getattr(m, "apellido_mat", "") or "",
        "celular": getattr(m, "celular", None) or getattr(m, "mec_telefono", None),
        "disponible": _normalizar_disponible(getattr(m, "disponible", True)),
    }


def _serializar_repuesto(r: Repuesto) -> dict:
    precio_raw = getattr(r, "precio", None)
    return {
        "id": getattr(r, "id", None) or getattr(r, "id_repuesto", 0),
        "nombre": getattr(r, "nombre", None) or getattr(r, "nomb_rep", "") or "",
        "existencia": int(getattr(r, "existencia", 0) or 0),
        "precio": float(precio_raw) if precio_raw is not None else None,
    }


class ClienteIn(BaseModel):
    dni: int
    nombre: str = ""
    ap: str = ""
    am: str = ""
    calle: str = ""
    numero: str = ""
    cp: str = ""


class ClienteOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)
    dni: int
    nombre: str | None = ""
    ap: str | None = ""
    am: str | None = ""
    calle: str | None = ""
    numero: str | None = ""
    cp: str | None = ""


class VehiculoIn(BaseModel):
    matricula: int
    dni: int
    modelo: str | None = None
    anio: str | None = None
    color: str | None = None


class VehiculoOut(VehiculoIn):
    model_config = ConfigDict(from_attributes=True)


class MecanicoIn(BaseModel):
    id: int | None = None
    nombre: str
    ap: str
    am: str = ""
    celular: str | None = None
    disponible: bool | str = True


class MecanicoOut(BaseModel):
    id: int
    nombre: str
    ap: str
    am: str = ""
    celular: str | None = None
    disponible: bool = True


class RepuestoIn(BaseModel):
    id: int | None = None
    nombre: str
    existencia: int
    precio: float | None = None


class RepuestoOut(BaseModel):
    id: int
    nombre: str
    existencia: int
    precio: float | None = None


class ServicioIn(BaseModel):
    matricula: int | None = None
    mecanico: int | None = None
    descripcion: str
    mano: Decimal
    repuesto: int | None = None
    cant: int | None = 0


class ServicioUpdateIn(BaseModel):
    fecha: str | None = None
    matricula: int | None = None
    mecanico: int | None = None
    descripcion: str | None = None
    mano: Decimal | None = None
    repuesto: int | None = None
    cant: int | None = None
    estado: str | None = None


class FacturaCreateIn(BaseModel):
    servicio: int | None = None
    servicio_id: int | None = None
    dni: int | None = None
    tipo_cambio: Decimal | None = None


def _leer_campo_servicio(srv: Servicio, candidatos: list[str], defecto=None):
    for col in candidatos:
        if hasattr(srv, col):
            val = getattr(srv, col)
            if val is not None:
                return val
    return defecto


def _asignar_campos_servicio(srv: Servicio, datos: dict) -> None:
    mapeo = {
        "matricula": ["matricula", "id_vehiculo", "vehiculo_id"],
        "mecanico": ["mecanico", "id_mecanico", "mecanico_id"],
        "repuesto": ["repuesto", "id_repuesto", "repuesto_id"],
        "cant": ["cant", "cantidad", "cant_repuesto"],
    }
    for clave, candidatos in mapeo.items():
        if clave not in datos or datos[clave] is None:
            continue
        for col in candidatos:
            if hasattr(srv, col):
                setattr(srv, col, datos[clave])
                break


def _serializar_servicio(s: Servicio) -> dict:
    return {
        "id": s.id_servicio,
        "fecha": s.tiempo_servicio.isoformat() if s.tiempo_servicio else "",
        "matricula": _leer_campo_servicio(s, ["matricula", "id_vehiculo", "vehiculo_id"], 0),
        "mecanico": _leer_campo_servicio(s, ["mecanico", "id_mecanico", "mecanico_id"], 0),
        "descripcion": s.descripcion or "",
        "mano": float(s.mano_de_obra) if s.mano_de_obra is not None else 0.0,
        "repuesto": _leer_campo_servicio(s, ["repuesto", "id_repuesto", "repuesto_id"], None),
        "cant": _leer_campo_servicio(s, ["cant", "cantidad", "cant_repuesto"], 0),
        "estado": s.rol or "Pendiente",
    }


def _serializar_factura(f: Factura) -> dict:
    return {
        "id": f.id,
        "servicio": f.servicio,
        "dni": f.dni,
        "iva": float(f.iva),
        "total": float(f.total),
        "dolar": float(f.dolar),
    }


def _crear_factura_para_servicio(
    srv_id: int,
    dni_solicitado: int | None,
    db: Session,
    tipo_cambio_solicitado: Decimal | None = None,
) -> dict:
    srv = db.get(Servicio, srv_id)
    if not srv:
        raise HTTPException(status_code=404, detail="Servicio no encontrado.")
    if db.scalar(select(Factura).where(Factura.servicio == srv_id)):
        raise HTTPException(status_code=400, detail="Este servicio ya fue facturado.")

    cliente_obj = (
        db.get(Cliente, dni_solicitado)
        if dni_solicitado is not None
        else db.scalars(select(Cliente)).first()
    )
    if not cliente_obj:
        raise HTTPException(
            status_code=400,
            detail="No existe un cliente válido para asociar la factura.",
        )

    tc = (
        tipo_cambio_solicitado
        if tipo_cambio_solicitado is not None and tipo_cambio_solicitado > 0
        else TIPO_CAMBIO
    )
    sub = Decimal(str(srv.mano_de_obra or 0))
    iva = (sub * IVA_RATE).quantize(Decimal("0.01"), rounding=ROUND_HALF_UP)
    tot = (sub + iva).quantize(Decimal("0.01"), rounding=ROUND_HALF_UP)
    usd = (tot / tc).quantize(Decimal("0.01"), rounding=ROUND_HALF_UP)

    fac = Factura(
        servicio=srv.id_servicio,
        dni=cliente_obj.dni,
        iva=iva,
        total=tot,
        dolar=usd,
    )
    db.add(fac)
    db.commit()
    db.refresh(fac)
    return _serializar_factura(fac)


@app.get("/resumen")
def obtener_resumen(db: Session = Depends(get_db)):
    clientes = db.scalars(select(Cliente)).all()
    vehiculos = db.scalars(select(Vehiculo)).all()
    mecanicos = db.scalars(select(Mecanico)).all()
    repuestos = db.scalars(select(Repuesto)).all()
    servicios = db.scalars(select(Servicio)).all()
    facturas = db.scalars(select(Factura)).all()
    return {
        "clientes": [ClienteOut.model_validate(x) for x in clientes],
        "vehiculos": [VehiculoOut.model_validate(x) for x in vehiculos],
        "mecanicos": [_serializar_mecanico(m) for m in mecanicos],
        "repuestos": [_serializar_repuesto(r) for r in repuestos],
        "servicios": [_serializar_servicio(s) for s in servicios],
        "facturas": [_serializar_factura(f) for f in facturas],
    }


# --- Clientes ---
@app.get("/clientes", response_model=list[ClienteOut])
def listar_clientes(db: Session = Depends(get_db)):
    return db.scalars(select(Cliente)).all()


@app.post("/clientes", response_model=ClienteOut)
def crear_cliente(payload: ClienteIn, db: Session = Depends(get_db)):
    if db.get(Cliente, payload.dni):
        raise HTTPException(status_code=400, detail="Ya existe un cliente con ese DNI.")
    obj = Cliente(**payload.model_dump())
    db.add(obj)
    db.commit()
    db.refresh(obj)
    return obj


@app.put("/clientes/{dni}", response_model=ClienteOut)
def actualizar_cliente(dni: int, payload: ClienteIn, db: Session = Depends(get_db)):
    obj = db.get(Cliente, dni)
    if not obj:
        raise HTTPException(status_code=404, detail="Cliente no encontrado.")
    for k, v in payload.model_dump(exclude={"dni"}).items():
        setattr(obj, k, v)
    db.commit()
    db.refresh(obj)
    return obj


@app.delete("/clientes/{dni}")
def eliminar_cliente(dni: int, db: Session = Depends(get_db)):
    obj = db.get(Cliente, dni)
    if not obj:
        raise HTTPException(status_code=404, detail="Cliente no encontrado.")
    if db.scalar(select(Vehiculo).where(Vehiculo.dni == dni)):
        raise HTTPException(status_code=400, detail="El cliente tiene vehículos registrados.")
    db.delete(obj)
    db.commit()
    return {"ok": True}


# --- Vehículos ---
@app.get("/vehiculos", response_model=list[VehiculoOut])
def listar_vehiculos(db: Session = Depends(get_db)):
    return db.scalars(select(Vehiculo)).all()


@app.post("/vehiculos", response_model=VehiculoOut)
def crear_vehiculo(payload: VehiculoIn, db: Session = Depends(get_db)):
    if not db.get(Cliente, payload.dni):
        raise HTTPException(status_code=400, detail="El cliente propietario no existe.")
    if db.get(Vehiculo, payload.matricula):
        raise HTTPException(status_code=400, detail="Ya existe un vehículo con esa matrícula.")
    obj = Vehiculo(**payload.model_dump())
    db.add(obj)
    db.commit()
    db.refresh(obj)
    return obj


@app.put("/vehiculos/{matricula}", response_model=VehiculoOut)
def actualizar_vehiculo(matricula: int, payload: VehiculoIn, db: Session = Depends(get_db)):
    obj = db.get(Vehiculo, matricula)
    if not obj:
        raise HTTPException(status_code=404, detail="Vehículo no encontrado.")
    for k, v in payload.model_dump(exclude={"matricula"}).items():
        setattr(obj, k, v)
    db.commit()
    db.refresh(obj)
    return obj


@app.delete("/vehiculos/{matricula}")
def eliminar_vehiculo(matricula: int, db: Session = Depends(get_db)):
    obj = db.get(Vehiculo, matricula)
    if not obj:
        raise HTTPException(status_code=404, detail="Vehículo no encontrado.")
    if db.scalar(select(Servicio.id_servicio).where(Servicio.id_servicio == matricula)):
        raise HTTPException(status_code=400, detail="No se puede eliminar el vehículo.")
    db.delete(obj)
    db.commit()
    return {"ok": True}


# --- Repuestos ---
@app.get("/repuestos", response_model=list[RepuestoOut])
def listar_repuestos(db: Session = Depends(get_db)):
    return [_serializar_repuesto(r) for r in db.scalars(select(Repuesto)).all()]


@app.post("/repuestos", response_model=RepuestoOut)
def crear_repuesto(payload: RepuestoIn, db: Session = Depends(get_db)):
    data = payload.model_dump()
    if data.get("id") is not None and db.get(Repuesto, data["id"]):
        raise HTTPException(status_code=400, detail="Ya existe una refacción con esa clave.")
    campos_limpios = {k: v for k, v in data.items() if v is not None and hasattr(Repuesto, k)}
    obj = Repuesto(**campos_limpios)
    db.add(obj)
    db.commit()
    db.refresh(obj)
    return _serializar_repuesto(obj)


@app.put("/repuestos/{rep_id}", response_model=RepuestoOut)
def actualizar_repuesto(rep_id: int, payload: RepuestoIn, db: Session = Depends(get_db)):
    obj = db.get(Repuesto, rep_id)
    if not obj:
        raise HTTPException(status_code=404, detail="Refacción no encontrada.")
    if hasattr(obj, "nombre"):
        obj.nombre = payload.nombre
    if hasattr(obj, "existencia"):
        obj.existencia = payload.existencia
    if payload.precio is not None and hasattr(obj, "precio"):
        obj.precio = payload.precio
    db.commit()
    db.refresh(obj)
    return _serializar_repuesto(obj)


@app.delete("/repuestos/{rep_id}")
def eliminar_repuesto(rep_id: int, db: Session = Depends(get_db)):
    obj = db.get(Repuesto, rep_id)
    if not obj:
        raise HTTPException(status_code=404, detail="Refacción no encontrada.")
    db.delete(obj)
    db.commit()
    return {"ok": True}


# --- Mecánicos ---
@app.get("/mecanicos", response_model=list[MecanicoOut])
def listar_mecanicos(db: Session = Depends(get_db)):
    return [_serializar_mecanico(m) for m in db.scalars(select(Mecanico)).all()]


@app.post("/mecanicos", response_model=MecanicoOut)
def crear_mecanico(payload: MecanicoIn, db: Session = Depends(get_db)):
    data = payload.model_dump()
    if data.get("id") is not None and db.get(Mecanico, data["id"]):
        raise HTTPException(status_code=400, detail="Ya existe un mecánico con ese ID.")
    if "disponible" in data and hasattr(Mecanico, "disponible"):
        col_type = getattr(getattr(Mecanico.__table__.c, "disponible", None), "type", None)
        if getattr(col_type, "python_type", None) is str:
            data["disponible"] = "Sí" if _normalizar_disponible(data["disponible"]) else "No"
        else:
            data["disponible"] = _normalizar_disponible(data["disponible"])
    campos_limpios = {k: v for k, v in data.items() if v is not None and hasattr(Mecanico, k)}
    obj = Mecanico(**campos_limpios)
    db.add(obj)
    db.commit()
    db.refresh(obj)
    return _serializar_mecanico(obj)


@app.put("/mecanicos/{mec_id}", response_model=MecanicoOut)
def actualizar_mecanico(mec_id: int, payload: MecanicoIn, db: Session = Depends(get_db)):
    obj = db.get(Mecanico, mec_id)
    if not obj:
        raise HTTPException(status_code=404, detail="Mecánico no encontrado.")
    for k, v in payload.model_dump(exclude={"id"}).items():
        if v is not None and hasattr(obj, k):
            if k == "disponible":
                col_type = getattr(getattr(Mecanico.__table__.c, "disponible", None), "type", None)
                v = ("Sí" if _normalizar_disponible(v) else "No") if getattr(col_type, "python_type", None) is str else _normalizar_disponible(v)
            setattr(obj, k, v)
    db.commit()
    db.refresh(obj)
    return _serializar_mecanico(obj)


@app.delete("/mecanicos/{mec_id}")
def eliminar_mecanico(mec_id: int, db: Session = Depends(get_db)):
    obj = db.get(Mecanico, mec_id)
    if not obj:
        raise HTTPException(status_code=404, detail="Mecánico no encontrado.")
    db.delete(obj)
    db.commit()
    return {"ok": True}


# --- Servicios y Facturas ---
@app.get("/servicios")
def listar_servicios(db: Session = Depends(get_db)):
    return [_serializar_servicio(s) for s in db.scalars(select(Servicio)).all()]


@app.post("/servicios")
def crear_servicio(payload: ServicioIn, db: Session = Depends(get_db)):
    siguiente_id = (db.scalar(select(func.max(Servicio.id_servicio))) or 0) + 1
    srv = Servicio(
        id_servicio=siguiente_id,
        tiempo_servicio=datetime.now(),
        descripcion=payload.descripcion,
        mano_de_obra=payload.mano,
        rol="Pendiente",
    )
    _asignar_campos_servicio(srv, payload.model_dump())
    db.add(srv)
    db.commit()
    db.refresh(srv)
    return _serializar_servicio(srv)


@app.put("/servicios/{srv_id}")
def actualizar_servicio(
    srv_id: int,
    payload: ServicioUpdateIn,
    db: Session = Depends(get_db),
):
    srv = db.get(Servicio, srv_id)
    if not srv:
        raise HTTPException(status_code=404, detail="Servicio no encontrado.")

    datos = payload.model_dump(exclude_unset=True)
    if "descripcion" in datos and datos["descripcion"] is not None:
        srv.descripcion = datos["descripcion"]
    if "mano" in datos and datos["mano"] is not None:
        srv.mano_de_obra = datos["mano"]
    if "estado" in datos and datos["estado"] and datos["estado"].strip():
        srv.rol = datos["estado"].strip()
    if "fecha" in datos and datos["fecha"]:
        try:
            srv.tiempo_servicio = datetime.fromisoformat(datos["fecha"])
        except ValueError:
            pass

    _asignar_campos_servicio(srv, datos)
    db.commit()
    db.refresh(srv)
    return _serializar_servicio(srv)


@app.patch("/servicios/{srv_id}/estado")
def cambiar_estado_servicio(srv_id: int, payload: dict | None = None, db: Session = Depends(get_db)):
    srv = db.query(Servicio).filter(Servicio.id_servicio == srv_id).first()
    if not srv:
        raise HTTPException(status_code=404, detail="Servicio no encontrado")

    estado_solicitado = (payload or {}).get("estado") if isinstance(payload, dict) else None
    if isinstance(estado_solicitado, str) and estado_solicitado.strip():
        srv.rol = estado_solicitado.strip()
    else:
        orden = ["Pendiente", "En proceso", "Terminado"]
        actual = (srv.rol or "Pendiente").strip()
        idx = orden.index(actual) if actual in orden else -1
        srv.rol = orden[(idx + 1) % len(orden)]

    db.commit()
    db.refresh(srv)
    return {"id": srv.id_servicio, "estado": srv.rol}


@app.delete("/servicios/{srv_id}")
def eliminar_servicio(srv_id: int, db: Session = Depends(get_db)):
    srv = db.get(Servicio, srv_id)
    if not srv:
        raise HTTPException(status_code=404, detail="Servicio no encontrado.")
    db.delete(srv)
    db.commit()
    return {"ok": True}


@app.post("/servicios/{srv_id}/facturar")
def facturar_servicio(srv_id: int, db: Session = Depends(get_db)):
    return _crear_factura_para_servicio(srv_id, None, db)


@app.post("/facturas")
def crear_factura(payload: FacturaCreateIn, db: Session = Depends(get_db)):
    srv_id = payload.servicio if payload.servicio is not None else payload.servicio_id
    if srv_id is None:
        raise HTTPException(status_code=422, detail="Debes indicar el ID del servicio.")
    return _crear_factura_para_servicio(srv_id, payload.dni, db, payload.tipo_cambio)


@app.get("/facturas")
def listar_facturas(db: Session = Depends(get_db)):
    return [_serializar_factura(f) for f in db.scalars(select(Factura)).all()]


@app.get("/facturas/{fac_id}/recibo")
def descargar_recibo_factura(fac_id: int, db: Session = Depends(get_db)):
    fac = db.get(Factura, fac_id)
    if not fac:
        raise HTTPException(status_code=404, detail="Factura no encontrada.")

    srv = db.get(Servicio, fac.servicio)
    cli = db.get(Cliente, fac.dni)

    nombre_cliente = (
        f"{cli.nombre or ''} {cli.ap or ''} {cli.am or ''}".strip()
        if cli
        else f"DNI {fac.dni}"
    )
    descripcion_srv = (
        srv.descripcion if srv and srv.descripcion else f"Servicio #{fac.servicio}"
    )
    subtotal = (
        Decimal(str(srv.mano_de_obra or 0))
        if srv
        else (Decimal(str(fac.total)) - Decimal(str(fac.iva)))
    )

    contenido = (
        "========================================\n"
        "     PITT'S REFACCIONARIA Y TALLER\n"
        "           RECIBO DE SERVICIO\n"
        "========================================\n"
        f"Folio factura : #{fac.id}\n"
        f"Servicio      : #{fac.servicio}\n"
        f"Cliente       : {nombre_cliente}\n"
        f"DNI Cliente  : {fac.dni}\n"
        "----------------------------------------\n"
        f"Concepto      : {descripcion_srv}\n"
        f"Subtotal      : ${subtotal:.2f}\n"
        f"IVA (16%)     : ${Decimal(str(fac.iva)):.2f}\n"
        f"TOTAL MXN     : ${Decimal(str(fac.total)):.2f}\n"
        f"TOTAL USD     : ${Decimal(str(fac.dolar)):.2f}\n"
        "========================================\n"
        "      ¡Gracias por su preferencia!\n"
    )

    return Response(
        content=contenido.encode("utf-8"),
        media_type="text/plain; charset=utf-8",
        headers={
            "Content-Disposition": f'attachment; filename="recibo_factura_{fac.id}.txt"'
        },
    )