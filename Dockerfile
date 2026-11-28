FROM python:3.14-slim

# Copy the uv binary from the official image
COPY --from=ghcr.io/astral-sh/uv:latest /uv /uvx /bin/

WORKDIR /app

# Install locked dependencies first so Docker caches this layer
COPY pyproject.toml uv.lock ./
RUN uv sync --frozen --no-dev --no-install-project

# Copy runtime application files
COPY app.py extract.py quote.py explain.py ./
COPY data/glossary.md data/price_list.csv ./data/
COPY static ./static

# Render injects $PORT at runtime (defaults to 8000 locally)
EXPOSE 8000
CMD ["sh", "-c", "uv run --no-project uvicorn app:app --host 0.0.0.0 --port ${PORT:-8000}"]