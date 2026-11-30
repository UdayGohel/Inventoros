#!/usr/bin/env bash
# ==============================================================================
# Inventoros Production Deployment Script for erp.roafshoes.com
# ==============================================================================
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
APP_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
cd "${APP_DIR}"

echo "=================================================================="
echo " Starting Production Setup for erp.roafshoes.com"
echo "=================================================================="

# 1. Update .env with the new production domain
if [ -f .env ]; then
    echo "[1/4] Updating .env for erp.roafshoes.com..."
    sed -i 's|APP_URL=.*|APP_URL=https://erp.roafshoes.com|g' .env
    sed -i 's|SERVER_NAME=.*|SERVER_NAME=erp.roafshoes.com|g' .env
    grep -q '^SERVER_NAME=' .env || echo "SERVER_NAME=erp.roafshoes.com" >> .env
else
    echo "[1/4] Creating .env from .env.production.example..."
    cp .env.production.example .env
    # Generate production APP_KEY if empty
    APP_KEY="base64:$(openssl rand -base64 32)"
    sed -i "s|^APP_KEY=.*|APP_KEY=${APP_KEY}|g" .env
fi

# 2. Restart Docker containers with updated Caddy and domain settings
echo "[2/4] Restarting production Docker containers..."
docker compose -f docker-compose.prod.yml down
docker compose -f docker-compose.prod.yml up -d

# 3. Clear and rebuild application caches
echo "[3/4] Clearing stale route and configuration caches..."
# Wait for app container to become healthy
docker compose -f docker-compose.prod.yml exec app php artisan optimize:clear

# 4. Display service status
echo "[4/4] Verifying services..."
docker compose -f docker-compose.prod.yml ps

echo ""
echo "=================================================================="
echo " Deployment Successful! "
echo " Domain: https://erp.roafshoes.com"
echo " Anti-indexing: Active (No search engines will index this ERP)"
echo " Auto-SSL: Managed automatically by Caddy via Let's Encrypt"
echo "=================================================================="
