#!/bin/bash

set -e

# Function to log messages
log() {
    echo "[$(date +'%Y-%m-%d %H:%M:%S')] $1"
}

log "Starting DBT Docker entrypoint..."

# Check required environment variables
required_vars=(
    "DBT_REDSHIFT_DBNAME"
    "DBT_REDSHIFT_HOST" 
    "DBT_REDSHIFT_PASSWORD"
    "DBT_REDSHIFT_PORT"
    "DBT_REDSHIFT_SCHEMA"
    "DBT_REDSHIFT_USER"
    "DBT_TARGET"
)

missing_vars=()
for var in "${required_vars[@]}"; do
    if [ -z "${!var}" ]; then
        missing_vars+=("$var")
    fi
done

if [ ${#missing_vars[@]} -ne 0 ]; then
    log "ERROR: Missing required environment variables:"
    printf ' - %s\n' "${missing_vars[@]}"
    exit 1
fi

# Optional environment variables with defaults
DBT_GIT_REPO=${DBT_GIT_REPO:-""}
DBT_GIT_BRANCH=${DBT_GIT_BRANCH:-"master"}
GITHUB_TOKEN=${GITHUB_TOKEN:-""}

# Function to setup Git authentication with token
setup_git_auth() {
    if [ -n "$GITHUB_TOKEN" ]; then
        log "Setting up GitHub authentication with token..."
        
        # Configure git to use the token for HTTPS authentication
        git config --global credential.helper store
        echo "https://$GITHUB_TOKEN@github.com" > ~/.git-credentials
        
        # Modify the repo URL to include the token if it's a GitHub HTTPS URL
        if [[ "$DBT_GIT_REPO" == https://github.com/* ]]; then
            DBT_GIT_REPO="${DBT_GIT_REPO/https:\/\/github.com/https://$GITHUB_TOKEN@github.com}"
        fi
        
        log "GitHub authentication configured successfully"
    else
        log "No GITHUB_TOKEN provided. Assuming public repository access."
    fi
}


# Clone DBT project from GitHub if repository is specified
if [ -n "$DBT_GIT_REPO" ]; then
    log "Cloning DBT project from: $DBT_GIT_REPO (branch: $DBT_GIT_BRANCH)"
    
    # Setup authentication if token is provided
    setup_git_auth
    
    # Extract repository name for directory
    REPO_NAME=$(basename "$DBT_GIT_REPO" .git)
    PROJECT_DIR="/app/$REPO_NAME"
    
    # Remove existing project directory if it exists
    if [ -d "$PROJECT_DIR" ]; then
        log "Removing existing project directory..."
        rm -rf "$PROJECT_DIR"
    fi
    
    # Clone the repository
    if git clone --depth 1 --branch "$DBT_GIT_BRANCH" "$DBT_GIT_REPO" "$PROJECT_DIR"; then
        log "Successfully cloned DBT project"
        cd "$PROJECT_DIR"
    else
        log "ERROR: Failed to clone repository. Check your GITHUB_TOKEN and repository access."
        exit 1
    fi
    
    # Clean up credentials file for security
    if [ -f ~/.git-credentials ]; then
        rm ~/.git-credentials
    fi
    
else
    log "No DBT_GIT_REPO specified, using existing project in $DBT_PROJECT_DIR"
    cd "$DBT_PROJECT_DIR"
fi

# Ensure we have a dbt_project.yml file
if [ ! -f "dbt_project.yml" ]; then
    log "ERROR: No dbt_project.yml found in $DBT_PROJECT_DIR"
    exit 1
fi

# # Install additional dependencies if requirements.txt exists
# if [ -f "requirements.txt" ]; then
#     log "Installing additional Python dependencies..."
#     pip install -r requirements.txt
# fi

# Install dbt dependencies if packages.yml exists
if [ -f "packages.yml" ]; then
    log "Installing DBT packages..."
    dbt deps
fi

log "DBT setup completed successfully"
log "Executing command: $@"

# Execute the command passed to the container
exec "$@"