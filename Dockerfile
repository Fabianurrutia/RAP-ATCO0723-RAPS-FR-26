# syntax=docker/dockerfile:1
# Imagen del servicio de redimensión de imágenes (Flask + Pillow)

# 1) Imagen base liviana y con versión fija: reproducible y pequeña
FROM python:3.12-slim

# 2) Variables que no cambian: van arriba para que su capa quede siempre en caché
ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=1 \
    PIP_DISABLE_PIP_VERSION_CHECK=1

WORKDIR /app

# 3) Usuario sin privilegios (se crea una sola vez, antes del código)
RUN useradd --create-home --uid 10001 appuser \
    && chown appuser:appuser /app

# 4) Primero SOLO requirements.txt: si el código cambia pero las dependencias no,
#    Docker reutiliza la capa de pip install y el build tarda segundos
COPY requirements.txt .
RUN pip install -r requirements.txt gunicorn==23.0.0

# 5) Al final el código, que es lo que cambia en cada mejora
COPY --chown=appuser:appuser app.py .

USER appuser
EXPOSE 5000

# Servidor WSGI de producción en vez del servidor de desarrollo de Flask
CMD ["gunicorn", "--bind", "0.0.0.0:5000", "--workers", "2", "app:app"]
