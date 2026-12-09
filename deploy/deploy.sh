#!/usr/bin/env bash
# Uso: deploy/deploy.sh dev|staging|prod
set -euo pipefail

ENTORNO="${1:-}"
case "$ENTORNO" in
  dev|staging|prod) ;;
  *) echo "Uso: $0 dev|staging|prod" >&2; exit 2 ;;
esac

# Trabajamos siempre desde la raíz del repositorio
cd "$(dirname "$0")/.."

VARIABLES="deploy/$ENTORNO.env"
SECRETOS="deploy/$ENTORNO.secret.env"
COMPOSE=(docker compose --env-file "$VARIABLES" --env-file "$SECRETOS" -f deploy/compose.yml)

# Los dos ficheros del entorno tienen que existir
for fichero in "$VARIABLES" "$SECRETOS"; do
  [ -f "$fichero" ] || { echo "Falta $fichero" >&2; exit 1; }
done

# El fichero de secretos solo debe poder leerlo su dueño
# Linux (stat -c) o macOS (stat -f)
permisos=$(stat -c %a "$SECRETOS" 2>/dev/null || stat -f %Lp "$SECRETOS")
[ "$permisos" = "600" ] || echo "Aviso: $SECRETOS tiene permisos $permisos y debería tener 600" >&2

# Lee una variable del fichero de variables del entorno
valor() { grep -E "^$1=" "$VARIABLES" | tail -n 1 | cut -d= -f2-; }

if [ "$ENTORNO" = "dev" ]; then
  # DEV: construimos la imagen y la etiquetamos con el SHA del commit
  GIT_SHA=$(git rev-parse --short HEAD)
  IMAGE_TAG=$GIT_SHA
  APP_VERSION=$GIT_SHA
  export GIT_SHA IMAGE_TAG APP_VERSION
  "${COMPOSE[@]}" up -d --build --wait
else
  # STAGING y PROD: usamos la imagen ya construida, sin construir nada
  "${COMPOSE[@]}" up -d --no-build --wait
fi

# Comprobamos que responde y que la versión es la esperada
esperada="${APP_VERSION:-$(valor APP_VERSION)}"
direccion=$("${COMPOSE[@]}" port app 8000)
respuesta=$(curl --fail --silent --show-error --retry 10 --retry-all-errors --retry-delay 2 \
  "http://localhost:${direccion##*:}/version")

if echo "$respuesta" | grep -qF "\"$esperada\""; then
  echo "OK: $ENTORNO ejecuta la versión $esperada"
else
  echo "ERROR: $ENTORNO responde $respuesta y esperábamos la versión $esperada" >&2
  exit 1
fi
