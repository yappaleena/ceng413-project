FROM python:3.12.11-alpine3.22

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1

RUN addgroup -S appgroup && adduser -S appuser -G appgroup

WORKDIR /app

COPY requirements.txt .
RUN python -m pip install --no-cache-dir --upgrade "setuptools>=83.0.0"
RUN apk add --no-cache --upgrade apk-tools \
    && apk upgrade --no-cache \
    && apk add --no-cache --virtual .build-deps gcc musl-dev libffi-dev postgresql-dev \
    && apk add --no-cache libpq \
    && pip install --no-cache-dir --upgrade "pip>=26.2" "setuptools>=78.1.1" \
    && pip install --no-cache-dir -r requirements.txt \
    && pip install --no-cache-dir --upgrade "certifi>=2026.10.18" "urllib3>=2.8.0" "msgpack>=1.2.3" \
    && apk del .build-deps

COPY --chown=appuser:appgroup . .

USER appuser

EXPOSE 8080

CMD ["gunicorn", "--bind", "0.0.0.0:8080", "app:app"]
