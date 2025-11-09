# DBT Core Docker Image with Redshift support
FROM python:3.11-slim

# Set environment variables
ENV PYTHONUNBUFFERED=1
ENV DBT_PROFILES_DIR=/root/.dbt

# Install system dependencies
RUN apt-get update && apt-get install -y \
    git \
    curl \
    unzip \
    && rm -rf /var/lib/apt/lists/*

# Create dbt directory structure
RUN mkdir -p /app/dbt_project && \
    mkdir -p $DBT_PROFILES_DIR

# Install dbt-core with redshift adapter
RUN pip install --no-cache-dir \
    dbt-core==1.7.* \
    dbt-redshift==1.7.*

# Copy entrypoint script and profiles template
COPY entrypoint.sh /app/entrypoint.sh
#COPY profiles.yml $DBT_PROFILES_DIR/profiles.yml

# Make entrypoint executable
RUN chmod +x /app/entrypoint.sh

# Set working directory
WORKDIR /app/dbt_project

# Set entrypoint
ENTRYPOINT ["/app/entrypoint.sh"]

# Default command
CMD ["dbt", "run"]