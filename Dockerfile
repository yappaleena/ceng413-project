FROM python:3.12-slim-trixie

RUN apt-get update \
    && apt-get upgrade -y --no-install-recommends \
    && apt-get install -y --no-install-recommends --only-upgrade libc6 libc-bin \
    && dpkg-query -W libc6 libc-bin \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

ENV PYTHONDONTWRITEBYTECODE=1
ENV PYTHONUNBUFFERED=1
ENV PIP_NO_CACHE_DIR=1

COPY requirements.txt .

RUN python -m pip install --upgrade pip \
    && python -m pip install -r requirements.txt

COPY . .

RUN python -m pip install --upgrade "setuptools>=83.0.0" \
    && python -m pip list | grep -i setuptools

# Diagnostic: find anything that reports version 70.3.0, whatever its name
RUN echo "DIAG dist-info names:"; find / -xdev -name "*70.3.0*" -not -path "/proc/*" 2>/dev/null; \
    echo "DIAG metadata files:"; grep -rIl --include=METADATA --include=PKG-INFO -E "^Version: 70\.3\.0" /usr /opt /app /home /root 2>/dev/null | head -20; \
    echo "DIAG end"; true

RUN useradd --create-home appuser \
    && chown -R appuser:appuser /app

USER appuser

EXPOSE 8080

CMD ["gunicorn", "--bind", "0.0.0.0:8080", "app:app"]
