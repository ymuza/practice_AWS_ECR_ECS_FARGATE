# ============================
#       BASE IMAGE
# ============================
FROM python:3.11-slim AS base

ENV PYTHONUNBUFFERED=1 \
    PYTHONDONTWRITEBYTECODE=1 \
    PIP_DISABLE_PIP_VERSION_CHECK=1 \
    POETRY_NO_INTERACTION=1 \
    POETRY_VIRTUALENVS_CREATE=false

WORKDIR /app

# ============================
#     SYSTEM DEPENDENCIES
# ============================
RUN apt-get update && apt-get install -y --no-install-recommends \
    curl build-essential \
    && rm -rf /var/lib/apt/lists/*

# ============================
#     INSTALL POETRY
# ============================
RUN curl -sSL https://install.python-poetry.org | python3 - \
    && ln -s /root/.local/bin/poetry /usr/local/bin/poetry

# ============================
#  COPY ONLY POETRY FILES FIRST
#  (Better Docker cache performance)
# ============================
COPY pyproject.toml poetry.lock* ./

# Install ONLY production dependencies
RUN poetry install --no-dev --no-root

# ============================
#     COPY APPLICATION CODE
# ============================
COPY app ./app

# ============================
#     SECURITY: NON-ROOT USER
# ============================
RUN useradd -m appuser
USER appuser

EXPOSE 8000

# ============================
#      START FASTAPI SERVER
# ============================
CMD ["uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "8000"]
