# DevOps test

Small automation demo: a **local Node controller**, **Terraform** provisioning a **Docker** Ubuntu “web” container, and **Ansible** deploying a **Node/Express** app into that container **without nginx** (the app listens directly on the configured port).

## Project architecture diagram

![Project architecture perspective](./project_devops.jpg)

## What’s in the repo

| Path | Role |
|------|------|
| `setup.sh` | One-time (or occasional) host prep: Node 22, Ansible, Terraform, Docker helpers via `util.sh`. |
| `deploy.sh` | Starts the controller in the background, runs `terraform init` / `apply`, then runs the Ansible playbook. |
| `cleanup.sh` | `terraform destroy`, removes generated artifacts, stops the controller process. |
| `util.sh` | Shared install helpers used by `setup.sh`. |
| `controller/` | Standalone Express app on your machine (orchestration entrypoint / health API). |
| `server/` | Express app deployed **into** the container by Ansible. |
| `terraform/` | Docker network + Ubuntu container + generated Ansible inventory. |
| `ansible/playbook.yml` | Bundles `server/` (excluding `node_modules`), installs Node 22 in the target, writes `.env`, runs `npm ci` and `npm run start`. |
| `logs/` | e.g. `controller.log` when started by `deploy.sh`. |

## Prerequisites

- **Docker** running (Terraform drives the Docker provider).
- After **`./setup.sh`**: **Node.js 22.x**, **Terraform**, **Ansible**, and tooling those scripts install or expect (see `setup.sh` / `util.sh`).
- From the project root, run scripts as **`./setup.sh`** and **`./deploy.sh`** so paths resolve correctly.

## Quick start

```bash
./setup.sh    # install/check toolchain (Node 22, Ansible, Terraform, Docker helpers)
./deploy.sh   # controller (background) + infrastructure + app deploy
```

Tear down:

```bash
./cleanup.sh
```

## How deployment works

1. **Controller (`deploy.sh`)**  
   - Run the controller server on the host machine.
   - Run the terraform and ansible steps to deploy the container and app (server).
   - Logs: `logs/controller.log`.

2. **Terraform (`terraform/`)**  
   - Creates a Docker network, pulls `ubuntu:22.04`, starts a long-lived container (`devops_challenge_web`) with Python for Ansible’s `docker` connection.  
   - Publishes the app port: container **internal** port is defined in `terraform/main.tf` (`ports.internal`); the **host** port comes from variable **`web_port`** in `terraform/variables.tf` (default **8080**).  
   - Writes `ansible/inventory.ini` from `terraform/inventory.tpl` (Docker inventory targeting the container).

3. **Ansible (`ansible/playbook.yml`)**  
   - Builds a tarball of **`server/`** excluding **`node_modules`**, copies it into the container, unpacks under **`/opt/server`**.  
   - Installs **Node.js 22** in the container if needed (NodeSource), creates **`/opt/server/.env`** with **`PORT`** / **`HOST`** (so the process binds where Docker can reach it).  
   - Runs **`npm ci`** then starts the app with **`npm run start`** in the background on the target.

Keep **`app_port`** in `ansible/playbook.yml` aligned with **`ports.internal`** in `terraform/main.tf`. If you change **`web_port`**, update Terraform and redeploy so host port mapping matches what you expect.

## Applications

### Controller (`controller/`)

- Local Express server; port from **`PORT`** in `controller/.env` (set by `deploy.sh`).  
- **`GET /`** — simple status text.  
- **`GET /health`** — JSON health payload of the target server(s).

### Server (`server/`)

- Deployed by Ansible to **`/opt/server`** in the container.  
- Uses **`dotenv`**: **`PORT`** and optional **`HOST`** (playbook sets these for container networking).  
- **`GET /`** — status text.  
- **`GET /healthz`** — JSON health payload.

## Configuration notes

- **Terraform host port**: `terraform apply -var="web_port=9090"` (example) maps host `9090` to the container internal port defined in `main.tf`.  
- **Ansible app port**: override with `-e app_port=...` only if it still matches the container’s internal publish port in Terraform.

## Cleanup

`cleanup.sh` destroys Terraform-managed resources, removes `ansible/inventory.ini`, deployment tarball / `.env` artifacts it knows about, and stops the controller (`pkill` on `controller.js`). If the controller was started manually, stop it the same way or by killing the matching `node` process.

## TODO checklist

These TODO items are currently present in the codebase and are expected to be completed:

- `setup.sh`: implement `check_node_version` to verify Node.js is `>= 22` and fail with a clear message when it is not.
- `deploy.sh`: ensure the controller process is started in a non-blocking/background-safe way and verify it is healthy before running Terraform/Ansible.
- `cleanup.sh`: stop/kill the controller process as part of cleanup.
- `terraform/main.tf`: fix Docker container port mapping so it matches the Node app internal port expected by Ansible/app config.
- `terraform/main.tf`: generate Ansible inventory (`inventory.ini`) with the Terraform-provisioned Docker container name.
- `ansible/playbook.yml`: add a reliable wait/bootstrap step so Ansible proceeds only after Python3 is available in the target container.
- `ansible/playbook.yml`: add task to extract the app bundle to `/opt` (expected deploy path).
- `ansible/playbook.yml`: add task to write application `.env` (`PORT` and `HOST`) for Docker port mapping/runtime binding.
