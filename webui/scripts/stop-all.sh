#!/usr/bin/env bash

echo "Stopping backend server (port 33057)..."
lsof -ti :33057 2>/dev/null | xargs kill -9 2>/dev/null && echo "  Backend stopped" || echo "  No backend running"

echo "Stopping frontend dev server (port 33056)..."
lsof -ti :33056 2>/dev/null | xargs kill -9 2>/dev/null && echo "  Frontend stopped" || echo "  No frontend running"

echo "Done."
