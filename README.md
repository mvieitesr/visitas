## Integración continua
  
  Cada `push` a `main` y cada PR hacia `main` lanzan el workflow
  `.github/workflows/ci.yml`, con dos jobs:

  - `comprobar`: revisa el `Dockerfile` con `hadolint` y valida la
    configuración de DEV, STAGING y PROD con `docker compose config -q`.
  - `probar-dev`: si `comprobar` pasa, construye la imagen, levanta DEV
    y comprueba `/salud` y `/version` con `curl`. Al terminar, borra
    siempre lo que ha creado.
  
  La rama `main` está protegida: los cambios llegan por PR y solo se
  fusionan con los dos jobs en verde.
  