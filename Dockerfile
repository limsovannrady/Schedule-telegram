# Use official Python runtime as base image
FROM python:3.11-slim

# Set working directory
WORKDIR /app

# Install system dependencies
RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates \
    && rm -rf /var/lib/apt/lists/*

# Copy project files
COPY pyproject.toml uv.lock ./
COPY main.py database.py ./

# Install uv package manager
RUN pip install --no-cache-dir uv

# Install dependencies using uv
RUN uv pip install --system --no-cache -r <(uv pip compile pyproject.toml)

# Create directory for attached assets
RUN mkdir -p /app/attached_assets

# Copy attached assets if they exist
COPY attached_assets/ ./attached_assets/ 2>/dev/null || true

# Ensure schedules.json exists
RUN touch schedules.json

# Set environment variables
ENV PYTHONUNBUFFERED=1
ENV PORT=8080

# Expose port
EXPOSE 8080

# Run the bot
CMD ["python", "main.py"]
