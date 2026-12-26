# NVIDIA GPU setup

GPU acceleration is optional. Jellyfin and Tdarr run on the CPU unless the NVIDIA overlay is enabled, so the kit also works on hosts without an NVIDIA GPU.

## How the overlay is chosen

`compose/media/`, `compose/tdarr/`, `compose/seanime/` and `compose/silo/` each ship a `compose.nvidia.yaml` that `./homelab` layers on top of `compose.yaml`. The `HOMELAB_GPU` setting (in the project's `.env`, or in your shell) controls it:

- `auto` (default): use the overlay when `nvidia-smi` exists and Docker reports an `nvidia` runtime.
- `nvidia`: always use it (the container fails to start if the runtime is missing).
- `none`: never use it.

Deployments started from the Dockge UI read `compose.yaml` only. To use the GPU there, add `COMPOSE_FILE=compose.yaml:compose.nvidia.yaml` to that project's `.env`.

## Host setup

1. Install a supported proprietary NVIDIA driver on the Linux host.
2. Install NVIDIA Container Toolkit using its official instructions for your distribution.
3. Configure Docker and restart it:

   ```bash
   sudo nvidia-ctk runtime configure --runtime=docker
   sudo systemctl restart docker
   ```

4. Verify the GPU is visible inside a container using a CUDA image compatible with your driver:

   ```bash
   docker run --rm --gpus all nvidia/cuda:12.4.1-base-ubuntu22.04 nvidia-smi
   ```

5. Run `./homelab doctor`, then `./homelab up media` (it prints "NVIDIA GPU overlay enabled" when the overlay is used).
6. Enable Jellyfin NVENC/NVDEC in Dashboard → Playback → Transcoding and verify codec support for your exact GPU generation.
7. Tdarr gets GPU workers from the overlay (`TDARR_GPU_WORKERS`, default 1) and writes output to staging. Start with one GPU worker and test sample files.
8. Optional DCGM metrics are behind the Compose `gpu` profile. Start it with `docker compose --profile gpu ...` after checking the NVIDIA driver/DCGM compatibility.

GPU access depends on driver version, GPU generation, container runtime and codec support. Immich ML acceleration is configured separately in its official Compose bundle and should be enabled only after checking current Immich guidance. Multiple GPU-heavy workloads compete for VRAM.
