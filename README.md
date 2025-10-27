# Elasticsearch + Kibana Docker Compose Stack

Spin up a secured three-node Elasticsearch cluster and Kibana with one command. This project ships with automated certificate generation, persistent volumes, and ready-to-use environment variables so you can explore or demo Elastic Stack features in minutes.

## Table of Contents
- [Highlights](#highlights)
- [Service Topology](#service-topology)
- [Prerequisites](#prerequisites)
- [Quick Start](#quick-start)
- [Everyday Tasks](#everyday-tasks)
- [Troubleshooting](#troubleshooting)
- [Clean Up](#clean-up)

## Highlights
- Built-in `es-init` container creates the certificate authority and node certs required for encrypted transport.
- Three Elasticsearch nodes (`es01`, `es02`, `es03`) come with security enabled, ready for real-world testing.
- Kibana is preconfigured with encryption key placeholders for sessions, saved objects, and reporting.
- Persistent data and certs live under `volumes/`, so restarts do not wipe your cluster.

## Service Topology
- `es-init`: One-shot certificate generator that writes CA and node PKCS#12 bundles to `volumes/es-init/certs`.
- `es01`, `es02`, `es03`: Elasticsearch nodes with 1 GB JVM heaps, transport TLS, and account authentication.
- `kibana`: Connects to all three nodes and requires the `kibana_system` password plus three encryption keys.

## Prerequisites
- Docker Engine 24.0 or newer and Docker Compose v2.
- macOS or Linux shell that can execute Bash scripts.
- Ports `9200` (Elasticsearch) and `5601` (Kibana) available on localhost.

## Quick Start
1. **Create the directory structure**
   ```bash
   bash make_volumes.bash
   ```

2. **Configure environment variables**
   - Copy the `.env` template and adjust secrets as needed.
   - `ELASTIC_PASSWORD`: Password for the built-in `elastic` superuser.
   - `ELASTIC_CERTS_PASSWORD`: PKCS#12 password used by `es-init`.
   - `KIBANA_SYSTEM_PASSWORD`: Will be set via `elasticsearch-reset-password` in a later step.
   - `KIBANA_*_KEY`: Generate random 32-character strings, for example `openssl rand -base64 32`.

3. **Generate certificates first**
   ```bash
   docker compose up es-init
   ```
   Stop the container (`Ctrl+C`) once the certificates are written.

4. **Start Elasticsearch and Kibana**
   ```bash
   docker compose up -d
   ```

5. **Reset the `kibana_system` password and update `.env`**
   ```bash
   docker compose exec es01 bin/elasticsearch-reset-password -u kibana_system --batch
   ```
   Replace `KIBANA_SYSTEM_PASSWORD` in `.env` with the generated value.

6. **Force-recreate Kibana to load the new password**
   ```bash
   docker compose up -d --force-recreate kibana
   ```

## Everyday Tasks
- **Check cluster health**
  ```bash
  curl -u "elastic:${ELASTIC_PASSWORD}" http://localhost:9200/_cluster/health?pretty
  ```
- **Tail Kibana logs**
  ```bash
  docker compose logs -f kibana
  ```
- **Sign in to Kibana**
  - URL: <http://localhost:5601>
  - Username: `elastic`
  - Password: value of `ELASTIC_PASSWORD` from `.env`

## Troubleshooting
- **Kibana fails to start or authenticate**
  - Ensure `.env` contains the latest `KIBANA_SYSTEM_PASSWORD`.
  - Run `docker compose up -d --force-recreate kibana` after updating the password.
- **Elasticsearch nodes fail to join**
  - Verify certs exist in `volumes/es-init/certs` and ownership is `1000:0`.
  - On Linux, confirm memory lock limits allow `memlock` (e.g., `ulimit -l unlimited`).
- **Need fresh certificates**
  - Remove the contents of `volumes/es-init/certs` and rerun `docker compose up es-init`.

## Clean Up
```bash
docker compose down
rm -rf volumes
```

> Removing `volumes/` erases all indices and certificates. Only run this in disposable environments or after taking backups.
