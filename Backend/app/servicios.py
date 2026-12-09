"""Lógica de negocio en clases de Python puras. Ejercicio E5."""
from decimal import Decimal, ROUND_HALF_UP  # noqa: F401

class CalculadoraPrecio:

    # E5: class CalculadoraPrecio
    #     __init__(self, iva: Decimal = Decimal("0.16"))
    #     precio_con_iva(self, precio: Decimal) -> Decimal
    #     aplicar_descuento(self, precio: Decimal, porcentaje: int) -> Decimal  (ValueError fuera de 0 a 50)
    #     __repr__(self) -> str

    def __init__(self, iva: Decimal = Decimal("0.16")) -> None:
        self.iva = iva

    def precio_con_iva(self, precio: Decimal) -> Decimal:
        calculo = precio * (Decimal("1.0") + self.iva)
        return calculo.quantize(Decimal("0.01"), rounding=ROUND_HALF_UP)

    def aplicar_descuento(self, precio: Decimal, porcentaje: int) -> Decimal:
        if not (0 <= porcentaje <= 50):
            raise ValueError("El porcentaje de descuento debe estar entre 0 y 50.")
        
        factor_descuento = Decimal(porcentaje) / Decimal("100")
        descuento = precio * factor_descuento
        precio_final = precio - descuento
        
        return precio_final.quantize(Decimal("0.01"), rounding=ROUND_HALF_UP)

    def __repr__(self) -> str:
        return f"<CalculadoraPrecio(iva={self.iva})>"