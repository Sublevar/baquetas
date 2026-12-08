# Devkit de optimizacion topologica (ver devkit/topologia/README.md)
#   devkit/optimizar.sh junta_T pico04
# Imagen aparte de la del build: Python + OpenSCAD (para exportar las zonas).
# g++: pyamg no publica binarios para arm64 (mac M) y se compila al instalar.
FROM python:3.12-slim
ENV DEBIAN_FRONTEND=noninteractive PYTHONUNBUFFERED=1
RUN apt-get update \
 && apt-get install -y --no-install-recommends openscad g++ \
 && rm -rf /var/lib/apt/lists/*
COPY requirements.txt /tmp/requirements.txt
RUN pip install --no-cache-dir -r /tmp/requirements.txt
# el repo se monta en /app (no se copia: el SCAD y las salidas son los del usuario)
WORKDIR /app/devkit/topologia
# sin xvfb-run: colgaba el contenedor; OpenSCAD exporta STL sin pantalla
ENTRYPOINT ["python", "optimizar.py"]
