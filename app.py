# Aplicación web mínima: saluda y cuenta las visitas en PostgreSQL
import os
import socket

import psycopg
from flask import Flask

app = Flask(__name__)
version = os.environ.get("APP_VERSION", "1.1.0")
database_url = os.environ["DATABASE_URL"]

def contar_visita():
    with psycopg.connect(database_url) as conexion:
        conexion.execute("CREATE TABLE IF NOT EXISTS visitas (id serial PRIMARY KEY, fecha timestamptz DEFAULT now())")
        conexion.execute("INSERT INTO visitas DEFAULT VALUES")
        return conexion.execute("SELECT count(*) FROM visitas").fetchone()[0]

@app.route("/")
def inicio():
    return f"Hola, te atiende {socket.gethostname()}. Visitas: {contar_visita()}. Versión: {version}\n"

@app.route("/salud")
def salud():
    return "ok\n"
