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

# Upgrade setuptools to a fixed version and print every copy left in the image
RUN python -m pip install --upgrade "setuptools>=83.0.0" \
    && python -m pip list | grep -i setuptools \
    && find / -xdev -name "setuptools*" -not -path "/proc/*" 2>/dev/null

RUN useradd --create-home appuser \
    && chown -R appuser:appuser /app

USER appuser

EXPOSE 8080

CMD ["gunicorn", "--bind", "0.0.0.0:8080", "app:app"]
