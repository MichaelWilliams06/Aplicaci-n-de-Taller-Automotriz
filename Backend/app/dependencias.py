"""Dependencias reutilizables con Depends(). Ejercicio E4."""
from fastapi import Header, HTTPException, Query  # noqa: F401


def verificar_api_key(x_api_key: str | None = Header(default=None)) -> None:
    """E4: Lanza 401 si falta o si no es igual a tu NC."""
    NC_VALIDO = "22111724"

    if not x_api_key:
        raise HTTPException(
            status_code=401,
            detail="Falta el encabezado x-api-key."
        )
    if x_api_key != NC_VALIDO:
        raise HTTPException(
            status_code=401,
            detail="Clave de API incorrecta."
        )


def paginacion(
    skip: int = Query(0, ge=0), 
    limit: int = Query(10, ge=1, le=50)
) -> dict[str, int]:
    """E4: Parámetros reutilizables de paginación."""
    return {"skip": skip, "limit": limit}