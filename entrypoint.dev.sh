#!/usr/bin/env bash

set -e

rm -f /rails/tmp/pids/server.pid

if [ ! -f /usr/local.bundle/config ]; then
    echo "Installing gems..."
    bundle install
fi

echo "Waiting for database..."
until pg_isready -h db -p 5432 -U postgres; do
    echo "Database is unavailable - sleeping"
    sleep 2
done

echo "Database is ready!"

echo "Setting up Database"

bundle exec rails db:prepare
exec bundle exec rails server -b 0.0.0.0 -p 3000
