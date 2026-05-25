#!/bin/sh
set -e
if [ -n "$DATABASE_URL" ]; then
  for migration in /app/apps/api/drizzle/*.sql; do
    echo "Applying $migration"
    psql "$DATABASE_URL" -f "$migration"
  done
fi
exec node apps/worker/dist/index.js
