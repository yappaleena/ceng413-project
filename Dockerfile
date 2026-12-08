FROM python:3.12-slim-trixie

RUN apt-get update \
    && apt-get upgrade -y --no-install-recommends \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

ENV PYTHONDONTWRITEBYTECODE=1
ENV PYTHONUNBUFFERED=1
ENV PIP_NO_CACHE_DIR=1

COPY requirements.txt .

RUN python -m pip install --upgrade pip \
    && python -m pip install -r requirements.txt

# Remove every copy of setuptools/pkg_resources (not needed at runtime) and print what is removed
RUN python -m pip uninstall -y setuptools wheel || true; \
    find / -xdev \( -name "setuptools*" -o -name "pkg_resources" -o -name "_distutils_hack" \) \
        -not -path "/proc/*" -print -exec rm -rf {} + 2>/dev/null || true

COPY . .

RUN useradd --create-home appuser \
    && chown -R appuser:appuser /app

USER appuser

EXPOSE 8080

CMD ["gunicorn", "--bind", "0.0.0.0:8080", "app:app"]
