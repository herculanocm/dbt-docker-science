# DBT Core Docker Image with Redshift Support

This Docker image contains DBT Core configured to work with Amazon Redshift. The image automatically downloads a DBT project from GitHub and executes it.

The ideia is to launch the container using Apache Airflow.

## Required Environment Variables

The following environment variables are required for Redshift connection:

- `DBT_REDSHIFT_DBNAME` - Redshift database name
- `DBT_REDSHIFT_HOST` - Redshift cluster host
- `DBT_REDSHIFT_PASSWORD` - User password
- `DBT_REDSHIFT_PORT` - Redshift port (usually 5439)
- `DBT_REDSHIFT_SCHEMA` - Default schema
- `DBT_REDSHIFT_USER` - Database user
- `DBT_TARGET` - DBT target (dev or prod)

## Optional Environment Variables

- `DBT_GIT_REPO` - Git repository URL with the DBT project
- `DBT_GIT_BRANCH` - Repository branch (default: main)
- `DBT_PROJECT_DIR` - Project directory (default: /app/dbt_project)

## How to Use

### Building the Image

```bash
docker build -t dbt-redshift .
```

### Running with Docker Run

```bash
docker run --rm \
  -e DBT_REDSHIFT_DBNAME=datalake_dw \
  -e DBT_REDSHIFT_HOST=hostname \
  -e DBT_REDSHIFT_PASSWORD=pass \
  -e DBT_REDSHIFT_PORT=5439 \
  -e DBT_REDSHIFT_SCHEMA=public \
  -e DBT_REDSHIFT_USER=herculano_cunha \
  -e DBT_TARGET=dev \
  -e DBT_GIT_REPO=https://github.com/Organization/dbt_science_root.git \
  -e DBT_GIT_BRANCH=master \
  -e GITHUB_TOKEN=ghp_token \
  dbt-redshift dbt run --profiles-dir ./
```