# Aplicación web mínima: saluda y cuenta las visitas en PostgreSQL
import os
import socket

import psycopg
from flask import Flask

app = Flask(__name__)
version = os.environ.get("APP_VERSION", "1.2.0")
database_url = os.environ["DATABASE_URL"]
# Interruptor de funcionalidad: si vale "true", se muestra la fecha de la última visita
ultima_visita = os.environ.get("FEATURE_ULTIMA_VISITA", "false") == "true"


def contar_visita():
    with psycopg.connect(database_url) as conexion:
        conexion.execute("CREATE TABLE IF NOT EXISTS visitas (id serial PRIMARY KEY, fecha timestamptz DEFAULT now())")
        anterior = conexion.execute("SELECT max(fecha) FROM visitas").fetchone()[0]
        conexion.execute("INSERT INTO visitas DEFAULT VALUES")
        total = conexion.execute("SELECT count(*) FROM visitas").fetchone()[0]
        return total, anterior

@app.route("/")
def inicio():
    total, anterior = contar_visita()
    texto = f"Hola, te atiende {socket.gethostname()}. Visitas: {total}. Versión: {version}"
    if ultima_visita and anterior:
        texto += f". Última visita: {anterior:%Y-%m-%d %H:%M:%S}"
    return texto + "\n"

@app.route("/salud")
def salud():
    return "ok\n"

@app.route("/version")
def ver_version():
    return {"version": version}
