# cursimob development tasks

set shell := ["powershell", "-NoProfile", "-Command"]

default:
    @just --list

# Start postgres + redis, api, worker (Flutter run separately for hot reload)
dev:
    docker compose -f tooling/docker/compose.yml up -d
    Start-Process powershell -ArgumentList '-NoExit','-Command','cd apps/api; pnpm dev'
    Start-Process powershell -ArgumentList '-NoExit','-Command','cd apps/worker; pnpm dev'
    @echo "API http://localhost:3000  Worker running. Run 'just mobile' for Flutter."

mobile:
    cd apps/mobile && flutter run

# Generate OpenAPI TypeScript types from packages/contracts/openapi.yaml
gen:
    pnpm gen

migrate:
    cd apps/api && pnpm db:migrate

test:
    pnpm test

lint:
    pnpm lint

typecheck:
    pnpm typecheck

# Stop docker services
down:
    docker compose -f tooling/docker/compose.yml down
