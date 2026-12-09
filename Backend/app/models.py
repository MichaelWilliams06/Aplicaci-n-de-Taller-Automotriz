from datetime import datetime
from decimal import Decimal
from sqlalchemy import Boolean, DateTime, ForeignKey, Integer, Numeric, String
from sqlalchemy.orm import Mapped, mapped_column, relationship
from app.database import Base


class Cliente(Base):
    __tablename__ = "clientes"

    dni: Mapped[int] = mapped_column(Integer, primary_key=True)
    nombre: Mapped[str | None] = mapped_column("cli_nombre_completo", String(50), nullable=True)
    ap: Mapped[str | None] = mapped_column("apellido_paterno", String(50), nullable=True)
    am: Mapped[str | None] = mapped_column("apellido_materno", String(50), nullable=True)
    calle: Mapped[str | None] = mapped_column("calle", String(30), nullable=True)
    numero: Mapped[str | None] = mapped_column("numero", String(5), nullable=True)
    cp: Mapped[str | None] = mapped_column("codigo_postal", String(5), nullable=True)

    vehiculos: Mapped[list["Vehiculo"]] = relationship(back_populates="propietario")
    facturas: Mapped[list["Factura"]] = relationship(back_populates="cliente")


class Vehiculo(Base):
    __tablename__ = "vehiculos"

    matricula: Mapped[int] = mapped_column(Integer, primary_key=True)
    dni: Mapped[int] = mapped_column(ForeignKey("clientes.dni"), nullable=False)
    modelo: Mapped[str | None] = mapped_column(String(20), nullable=True)
    anio: Mapped[str | None] = mapped_column(String(4), nullable=True)
    color: Mapped[str | None] = mapped_column(String(10), nullable=True)

    propietario: Mapped["Cliente"] = relationship(back_populates="vehiculos")


class Mecanico(Base):
    __tablename__ = "mecanico"

    id: Mapped[int] = mapped_column("id_mecanico", Integer, primary_key=True, autoincrement=True)
    nombre: Mapped[str] = mapped_column("mec_nombre", String(50), nullable=False)
    ap: Mapped[str] = mapped_column("apellido_pat", String(50), nullable=False)
    am: Mapped[str] = mapped_column("apellido_mat", String(50), nullable=False)
    celular: Mapped[str | None] = mapped_column("mec_telefono", String(10), nullable=True)
    disponible: Mapped[bool] = mapped_column("disponible", Boolean, default=True, nullable=False)


class Repuesto(Base):
    __tablename__ = "repuesto"

    id: Mapped[int] = mapped_column("id_repuesto", Integer, primary_key=True)
    nombre: Mapped[str] = mapped_column("nomb_rep", String(30), nullable=False)
    existencia: Mapped[int] = mapped_column("existencia", Integer, default=0, nullable=False)


class Servicio(Base):
    __tablename__ = "servicios"

    id_servicio: Mapped[int] = mapped_column(Integer, primary_key=True, autoincrement=True)
    tiempo_servicio: Mapped[datetime | None] = mapped_column(DateTime, nullable=True)
    mano_de_obra: Mapped[Decimal | None] = mapped_column(Numeric(10, 2), nullable=True)
    rol: Mapped[str | None] = mapped_column(String(25), nullable=True)
    descripcion: Mapped[str | None] = mapped_column(String, nullable=True)
    id_mecanico: Mapped[int | None] = mapped_column(ForeignKey("mecanico.id_mecanico"), nullable=True)
    matricula: Mapped[int | None] = mapped_column(ForeignKey("vehiculos.matricula"), nullable=True)
    id_repuesto: Mapped[int | None] = mapped_column(ForeignKey("repuesto.id_repuesto"), nullable=True)
    cant: Mapped[int | None] = mapped_column(Integer, default=0, nullable=True)


class Factura(Base):
    __tablename__ = "facturas"

    id: Mapped[int] = mapped_column(Integer, primary_key=True, autoincrement=True)
    servicio: Mapped[int] = mapped_column(ForeignKey("servicios.id_servicio"), unique=True, nullable=False)
    dni: Mapped[int] = mapped_column(ForeignKey("clientes.dni"), nullable=False)
    iva: Mapped[Decimal] = mapped_column(Numeric(10, 2), nullable=False)
    total: Mapped[Decimal] = mapped_column(Numeric(10, 2), nullable=False)
    dolar: Mapped[Decimal] = mapped_column(Numeric(10, 2), nullable=False)

    cliente: Mapped["Cliente"] = relationship(back_populates="facturas")