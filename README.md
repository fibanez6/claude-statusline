# Claude Statusline Project

## Project Goals

- Serve as a personal storage and versioning repository for custom scripts, configuration, and related assets for my Claude setup.
- Safely save, organize, and track changes to all Claude-related utilities and environment configurations.

## Table of Contents

1. [claude/](claude/) — Custom Claude scripts and configurations
    - [status-line/](claude/status-line/) — Status line command scripts
    - [openTelemetry/](claude/openTelemetry/) — OpenTelemetry integration and observability setup
        - [claude-telemetry.sh](claude/openTelemetry/claude-telemetry.sh) — Telemetry CLI script
        - [docker/](claude/openTelemetry/docker/) — Docker-based observability stack
2. [docker/](docker/) — Infrastructure and container stacks
    - [monitor/](docker/monitor/) — Monitoring stack (Prometheus, Grafana, exporters)
    - [storage/](docker/storage/) — Storage services (PostgreSQL, Cassandra, Memcached, S3mock)
    - [kafka/](docker/kafka/) — Kafka messaging platform and UI
3. [aws/](aws/) — AWS configuration and helper utilities
    - [zsh/](aws/zsh/) — Custom ZSH functions for AWS CLI
        - [aws-functions.zsh](aws/zsh/aws-functions.zsh) — AWS CLI helper functions and SSO profile management


