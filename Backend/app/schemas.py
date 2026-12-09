"""Modelos Pydantic para validación en el Taller Automotriz."""
from decimal import Decimal
from datetime import datetime, date
from pydantic import BaseModel, ConfigDict, Field

class ClienteCrear(BaseModel):
    model_config = ConfigDict(extra="forbid")
    dni: int = Field(..., gt=0)
    nombre_completo: str = Field(..., max_length=50)
    apellido_paterno: str = Field(..., max_length=50)
    apellido_materno: str = Field(..., max_length=50)
    calle: str = Field(..., max_length=30)
    numero: str = Field(..., max_length=5)
    codigo_postal: str = Field(..., max_length=5)

class ClienteRespuesta(BaseModel):
    dni: int
    nombre_completo: str
    apellido_paterno: str
    apellido_materno: str
    calle: str
    numero: str
    codigo_postal: str
    
    model_config = ConfigDict(from_attributes=True)

class VehiculoCrear(BaseModel):
    model_config = ConfigDict(extra="forbid")
    matricula: int = Field(..., gt=0)
    dni: int = Field(..., gt=0)
    modelo: str | None = Field(default=None, max_length=20)
    anio: str | None = Field(default=None, max_length=4)
    color: str | None = Field(default=None, max_length=10)

class VehiculoRespuesta(BaseModel):
    matricula: int
    dni: int
    modelo: str | None
    anio: str | None
    color: str | None
    
    model_config = ConfigDict(from_attributes=True)