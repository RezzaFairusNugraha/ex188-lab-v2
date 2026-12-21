## Solution
```bash
sudo loginctl enable-linger student
mkdir -p ~/.config/containers/systemd

cat > ~/.config/containers/systemd/quadweb-data.volume <<'EOF'
[Volume]
EOF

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

/usr/libexec/podman/quadlet -user -dryrun
systemctl --user daemon-reload
systemctl --user start quadweb.service
podman cp /home/student/DO188/labs/systemd-quadlet-lab/index.html quadweb:/var/www/html/index.html
curl -fsS http://127.0.0.1:8091/
```
