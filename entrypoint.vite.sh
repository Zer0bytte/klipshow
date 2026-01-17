#!/usr/bin/env bash

# Development environment script for Vite
# Usage: bin/entrypoint.vite.sh
# Starts Vite dev server, installs dependencies if missing

set -e

# Remove potential old lockfiles or temp files if needed
rm -f /app/tmp/.vite.lock

# Install dependencies if node_modules does not exist
if [ ! -d /app/node_modules ]; then
    echo "Installing npm packages..."
    npm install
fi

# Optional: Wait for backend API to be ready
if [ -n "$BACKEND_HOST" ] && [ -n "$BACKEND_PORT" ]; then
    echo "Waiting for backend API at $BACKEND_HOST:$BACKEND_PORT..."
    until nc -z "$BACKEND_HOST" "$BACKEND_PORT"; do
        echo "Backend unavailable - sleeping"
        sleep 2
    done
    echo "Backend is ready!"
fi

# Start Vite dev server
echo "Starting Vite dev server..."
npm run dev
