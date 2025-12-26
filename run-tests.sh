#!/bin/bash
# run-tests.sh - Easy test launcher for Sorry-Cypress POC
# Usage: ./run-tests.sh [workers] [build-name]

WORKERS=${1:-3}
BUILD_NAME=${2:-"local-run"}
BUILD_ID="${BUILD_NAME}-$(date +%s)"

echo "========================================"
echo "  Sorry-Cypress Parallel Test Runner"
echo "========================================"
echo "Workers:    $WORKERS"
echo "Build ID:   $BUILD_ID"
echo "Dashboard:  http://localhost:8080"
echo "========================================"
echo ""

# Check if Sorry-Cypress is running
if ! curl -s http://localhost:1234 > /dev/null 2>&1; then
    echo "Starting Sorry-Cypress..."
    docker compose up -d
    sleep 5
fi

echo "Starting $WORKERS parallel workers..."
echo ""

# Launch workers
for i in $(seq 1 $WORKERS); do
    echo "  → Worker $i starting..."
    npx cypress-cloud run \
        --parallel \
        --record \
        --key poc-key \
        --ci-build-id "$BUILD_ID" \
        --browser chrome \
        > "worker-$i.log" 2>&1 &
done

echo ""
echo "Workers running in background. Logs: worker-*.log"
echo ""
echo "View live results: http://localhost:8080"
echo ""

# Wait for all workers
wait

echo ""
echo "========================================"
echo "  All workers complete!"
echo "  View results: http://localhost:8080"
echo "========================================"
