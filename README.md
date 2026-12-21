# EX188 Practice Lab v2 (DO188 Workstation Style)

Practice suite modeled directly after **Red Hat DO188** workstation labs, engineered for **RHEL 10 / AlmaLinux 10 / Rocky Linux 10 + Podman v5/v6** on a single VM.

## Labs Included
1. `basics-podman` — Podman basics, `podman cp`, custom DNS network, port forwarding
2. `images-lab` — `Containerfile` build, registry login (`developer:developer`), tagging (`:grue`), push & run
3. `custom-lab` — Multi-stage Node.js app with TLS cert generation, `ENV`, `WORKDIR`, `USER`, `ENTRYPOINT`
4. `persisting-lab` — Named volume import (`postgres-vol.tar.gz`) + 3-tier URL shortener stack
5. `troubleshooting-lab` — Multi-container `quotes` stack debugging (auth, network DNS, `nginx.conf` bind mount)
6. `compose-lab` — 3-tier `compose.yaml` with `backend-net` / `frontend-net` isolation and mock stubs
7. `kube-lab` — Troubleshooting & deploying multi-container Kubernetes Pod YAML via `podman kube play`
8. `comprehensive-review` — End-to-end 3-tier **Beeper** app (PostgreSQL + multi-stage API + multi-stage NGINX UI)

## Quick Start
```bash
git clone https://github.com/RezzaFairusNugraha/ex188-lab-v2.git
cd ex188-lab-v2
sudo ./bootstrap.sh

sudo -iu student
do188 list
do188 start basics-podman
```

### Live Evaluation (DO188 Style)
In terminal 1, watch objectives live:
```bash
do188 watch basics-podman
```
In terminal 2, complete the lab under `~/DO188/labs/basics-podman`, then finish & clean up:
```bash
cd ~ && do188 finish basics-podman
```
