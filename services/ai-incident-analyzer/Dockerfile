FROM python:3.12-slim

ENV PYTHONUNBUFFERED=1
ENV PIP_NO_CACHE_DIR=1

WORKDIR /srv

COPY requirements.txt .

RUN pip install -r requirements.txt

COPY app.py .
COPY log_analyzer.py .

RUN useradd --system --uid 1001 appuser

USER appuser

EXPOSE 8080

CMD ["gunicorn", "--workers", "2", "--bind", "0.0.0.0:8080", "app:app"]