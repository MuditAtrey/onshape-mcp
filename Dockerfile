# Runs the server on stdio. Used by directories that build and inspect
# MCP servers in a container (for example Glama), and usable on its own:
#   docker build -t onshape-mcp .
#   docker run -i --rm -e ONSHAPE_ACCESS_KEY=... -e ONSHAPE_SECRET_KEY=... onshape-mcp
FROM python:3.12-slim

LABEL io.modelcontextprotocol.server.name="io.github.MuditAtrey/onshape-mcp"

# Tesseract is only needed by the extract_drawing_dimensions tool.
RUN apt-get update \
    && apt-get install -y --no-install-recommends tesseract-ocr \
    && rm -rf /var/lib/apt/lists/*

RUN pip install --no-cache-dir "uv>=0.9,<1"

WORKDIR /app
ENV UV_COMPILE_BYTECODE=1 UV_LINK_MODE=copy

COPY pyproject.toml uv.lock README.md LICENSE NOTICE ./
COPY onshape_mcp ./onshape_mcp
RUN uv sync --frozen --no-dev --no-editable

ENV PATH="/app/.venv/bin:$PATH"

CMD ["onshape-mcp"]
