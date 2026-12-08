FROM python:3.12-slim-trixie

# Patch OS packages (openssl, libssl3t64, libzstd1) while still root
RUN apt-get update \
    && apt-get upgrade -y --no-install-recommends \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

ENV PYTHONDONTWRITEBYTECODE=1
ENV PYTHONUNBUFFERED=1
ENV PIP_NO_CACHE_DIR=1

COPY requirements.txt .

# Install dependencies, then remove setuptools/wheel (not needed at runtime)
RUN python -m pip install --upgrade pip \
    && python -m pip install -r requirements.txt \
    && python -m pip uninstall -y setuptools wheel

# Delete any leftover copy of the old vulnerable setuptools
RUN find /usr/local/lib -name "setuptools-70.3.0*" -exec rm -rf {} + 2>/dev/null || true

COPY . .

RUN useradd --create-home appuser \
    && chown -R appuser:appuser /app

USER appuser

EXPOSE 8080

CMD ["gunicorn", "--bind", "0.0.0.0:8080", "app:app"]
