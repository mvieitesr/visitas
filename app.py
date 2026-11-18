import os
import socket

from flask import Flask

app = Flask(__name__)
version = os.environ.get("APP_VERSION", "1.0.0")
visitas = 0

@app.route("/")
def inicio():
    global visitas
    visitas += 1
    return f"Hola, te atiende {socket.gethostname()}. Visitas: {visitas}. Versión: {version}\n"

@app.route("/salud")
def salud():
    return "ok\n"
