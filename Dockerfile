
FROM python:3.12-slim-bookworm

WORKDIR /app

ENV PYTHONDONTWRITEBYTECODE=1
ENV PYTHONUNBUFFERED=1
ENV PIP_NO_CACHE_DIR=1

# Install Python dependencies and force setuptools to a secure version
COPY requirements.txt .

RUN python -m pip install --upgrade pip \
    && python -m pip install -r requirements.txt \
    && python -m pip install --no-cache-dir --upgrade "setuptools>=83.0.0" \
    && python -c "import setuptools; print('setuptools version:', setuptools.__version__)" \
    && python -m pip show setuptools

# Copy application files
COPY . .

# Create and use a non-root user
RUN useradd --create-home appuser \
    && chown -R appuser:appuser /app

USER appuser

EXPOSE 8080

CMD ["gunicorn", "--bind", "0.0.0.0:8080", "app:app"]
