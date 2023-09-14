#!/bin/bash

set -e

rm -f ./tmp/pids/server.pid

bundle exec rails db:migrate 2>/dev/null || bundle exec rails db:create

exec "$@"
