# ---- base: what production needs ----
FROM python:3.13-slim AS base
WORKDIR /srv
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY app ./app

# ---- test: base + test tools (never deployed) ----
FROM base AS test
COPY requirements-dev.txt .
RUN pip install --no-cache-dir -r requirements-dev.txt
COPY tests ./tests

# ---- release: the image we ship ----
FROM base AS release
USER nobody
CMD ["gunicorn", "--bind", "0.0.0.0:5000", "app.main:app"]
