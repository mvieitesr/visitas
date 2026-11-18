FROM python:3.14-slim
WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY . .
RUN useradd --create-home --uid 10001 appuser
USER 10001
EXPOSE 8000
CMD ["gunicorn", "--bind", "0.0.0.0:8000", "app:app"]
# Commit del que sale la imagen (se le pasa al construir)
ARG GIT_SHA=desconocido
LABEL org.opencontainers.image.revision=$GIT_SHA
