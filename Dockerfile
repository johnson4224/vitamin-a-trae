FROM python:3.12-slim AS release
WORKDIR /release
COPY SHA256SUMS Vitamin-A-Render.zip ./
RUN sha256sum -c SHA256SUMS && python -m zipfile -e Vitamin-A-Render.zip /app

FROM python:3.12-slim
WORKDIR /app
ENV PYTHONUNBUFFERED=1 PYTHONDONTWRITEBYTECODE=1 LLM_MODEL=deepseek-flash
COPY --from=release /app/backend/requirements.txt /app/backend/requirements.txt
RUN python -m pip install --no-cache-dir -r backend/requirements.txt
COPY --from=release /app/ /app/
USER 65534:65534
EXPOSE 8000
CMD ["sh", "-c", "exec python -m uvicorn app.main:app --app-dir backend --host 0.0.0.0 --port ${PORT:-8000}"]
