# Lab: Container Images

## Outcomes
- Create a container image from a `Containerfile`.
- Authenticate and push an image to a private TLS container registry (`registry.ocp4.example.com:8443`).
- Tag an existing image (`:grue`) and push the new tag.
- Run a container from the tagged image.

## Instructions
1. Build a container image using `/home/student/DO188/labs/images-lab/Containerfile`.
2. Name/tag the resulting image for `registry.ocp4.example.com:8443/developer/images-lab` and authenticate using user `developer` with password `developer`.
3. Push `registry.ocp4.example.com:8443/developer/images-lab:latest` to the registry.
4. Add the `grue` tag (`registry.ocp4.example.com:8443/developer/images-lab:grue`) and push it to `registry.ocp4.example.com:8443`.
5. Run a detached container named `images-lab` using `registry.ocp4.example.com:8443/developer/images-lab:grue`, publishing host port `8080` to container port `8080`.
6. Verify `http://localhost:8080` responds `200 OK`.

## Finish
```bash
cd ~ && do188 finish images-lab
```
