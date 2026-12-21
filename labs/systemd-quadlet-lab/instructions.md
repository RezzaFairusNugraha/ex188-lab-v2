# Lab: Systemd & Quadlet Rootless Services

## Outcomes
- Deploy persistent rootless containers as `systemd --user` services using **Quadlet** (`.container` and `.volume` units).
- Enable user lingering (`loginctl enable-linger`) so services survive logout/reboot.
- Verify Quadlet syntax with `/usr/libexec/podman/quadlet -user -dryrun`.

## Instructions
1. Ensure lingering is enabled for `student` (`loginctl enable-linger student`).
2. Under `/home/student/.config/containers/systemd/`, create:
   - **`quadweb-data.volume`** defining a named volume `quadweb-data`.
   - **`quadweb.container`** running:
     - `Image=registry.access.redhat.com/ubi10/httpd-24:latest`
     - `ContainerName=quadweb`
     - `PublishPort=8091:8080`
     - `Volume=quadweb-data.volume:/var/www/html:Z`
     - `[Service]` with `Restart=always`
     - `[Install]` with `WantedBy=default.target`
3. Validate with `/usr/libexec/podman/quadlet -user -dryrun`, reload `systemd --user`, and start `quadweb.service`.
4. Copy `/home/student/DO188/labs/systemd-quadlet-lab/index.html` into `/var/www/html/index.html` inside `quadweb` and verify `http://127.0.0.1:8091/` returns `DO188_QUADLET_OK`.

## Finish
```bash
cd ~ && do188 finish systemd-quadlet-lab
```
