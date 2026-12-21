## Level 1 — Nudge
Quadlet files go in `~/.config/containers/systemd/`, NOT `~/.config/systemd/user/`. Check `man podman-systemd.unit`!

## Level 2 — Approach
Create `quadweb-data.volume` (`[Volume]`) and `quadweb.container` (`[Unit]`, `[Container]`, `[Service]`, `[Install]`), run `/usr/libexec/podman/quadlet -user -dryrun`, then `systemctl --user daemon-reload && systemctl --user start quadweb.service`.

## Level 3 — Key Commands
```bash
sudo loginctl enable-linger student
mkdir -p ~/.config/containers/systemd
printf '[Volume]\n' > ~/.config/containers/systemd/quadweb-data.volume
cat > ~/.config/containers/systemd/quadweb.container <<'EOF'
[Unit]
Description=DO188 Quadlet Web
[Container]
Image=registry.access.redhat.com/ubi10/httpd-24:latest
ContainerName=quadweb
PublishPort=8091:8080
Volume=quadweb-data.volume:/var/www/html:Z
[Service]
Restart=always
[Install]
WantedBy=default.target
EOF
systemctl --user daemon-reload
systemctl --user start quadweb.service
podman cp ~/DO188/labs/systemd-quadlet-lab/index.html quadweb:/var/www/html/index.html
```
