FROM python:3.12-slim-trixie

RUN apt-get update \
    && apt-get upgrade -y --no-install-recommends \
    && apt-get install -y --no-install-recommends --only-upgrade libc6 libc-bin \
    && dpkg-query -W libc6 libc-bin \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app
ENV PYTHONDONTWRITEBYTECODE=1 PYTHONUNBUFFERED=1 PIP_NO_CACHE_DIR=1

COPY requirements.txt .
RUN python -m pip install --upgrade pip \
    && python -m pip install -r requirements.txt

COPY . .

# Run after COPY so copies that arrive with the app are removed too
RUN python -m pip uninstall -y setuptools wheel || true; \
    find / -xdev \( -name "setuptools*" -o -name "pkg_resources" -o -name "_distutils_hack" \) \
        -not -path "/proc/*" -print -exec rm -rf {} + 2>/dev/null || true

RUN useradd --create-home appuser && chown -R appuser:appuser /app
USER appuser
EXPOSE 8080
CMD ["gunicorn", "--bind", "0.0.0.0:8080", "app:app"]
