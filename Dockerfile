FROM python:3.12-slim-trixie

# Patch OS packages (cache-bust marker: 2026-12-09-b)
RUN echo "apt refresh 2026-12-09-b" \
    && apt-get update \
    && apt-get dist-upgrade -y --no-install-recommends \
    && apt-get install -y --no-install-recommends libpq5 \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

ENV PYTHONDONTWRITEBYTECODE=1
ENV PYTHONUNBUFFERED=1
ENV PIP_NO_CACHE_DIR=1

COPY requirements.txt .

RUN echo "pip install 2026-12-09-b" \
    && python -m pip install --upgrade pip \
    && python -m pip install -r requirements.txt

# Find and remove every setuptools/wheel copy by metadata content, and print what is found
RUN echo "cleanup 2026-12-09-c"; \
    python -m pip list; \
    grep -rl --include=METADATA --include=PKG-INFO -E "^Name: (setuptools|wheel)$" /usr /opt /root /home 2>/dev/null | tee /tmp/found.txt || true; \
    xargs -r -n1 dirname < /tmp/found.txt | xargs -r rm -rf; \
    rm -f /tmp/found.txt; \
    find / -xdev \( -name "setuptools*" -o -name "pkg_resources" -o -name "_distutils_hack" -o -name "wheel-*" \) \
        -not -path "/proc/*" -print -exec rm -rf {} + 2>/dev/null || true

# pip is not needed at runtime; its vendored SBOM (bom.cdx.json) lists setuptools 70.3.0
# and fails the image scan. Remove pip and the bundled ensurepip wheels.
RUN python -m pip uninstall -y pip \
    && rm -rf /usr/local/lib/python3.12/ensurepip /usr/local/bin/pip*

COPY . .

RUN useradd --create-home appuser \
    && chown -R appuser:appuser /app

USER appuser

EXPOSE 8080

CMD ["gunicorn", "--bind", "0.0.0.0:8080", "app:app"]
