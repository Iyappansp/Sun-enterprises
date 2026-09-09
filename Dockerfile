# syntax=docker/dockerfile:1

# ── Frontend build ──────────────────────────────────────────────
FROM node:20-alpine AS frontend-builder

WORKDIR /app/frontend

# Install dependencies
COPY frontend/package*.json ./
RUN npm ci

# Copy source and build
COPY frontend/ ./
RUN CI=false npm run build

# ── Backend (production image) ──────────────────────────────────
FROM python:3.11-slim AS runner

WORKDIR /app

# Install Python dependencies
COPY backend/requirements.txt ./
RUN pip install --no-cache-dir -r requirements.txt

# Copy backend source
COPY backend/ ./backend/

# Copy frontend build output to be served as static files
COPY --from=frontend-builder /app/frontend/build ./frontend/build

EXPOSE 8001

CMD ["uvicorn", "backend.server:app", "--host", "0.0.0.0", "--port", "8001"]
