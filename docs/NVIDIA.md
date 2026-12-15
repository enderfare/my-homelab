# NVIDIA GPU setup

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

5. Enable Jellyfin NVENC/NVDEC in Dashboard → Playback → Transcoding and verify codec support for your exact GPU generation.
6. Tdarr has a GPU reservation and staging output. Start with one GPU worker and test sample files.
7. Optional DCGM metrics are behind the Compose `gpu` profile. Start it with `docker compose --profile gpu ...` after checking the NVIDIA driver/DCGM compatibility.

GPU access depends on driver version, GPU generation, container runtime and codec support. Immich ML acceleration is configured separately in its official Compose bundle and should be enabled only after checking current Immich guidance. Multiple GPU-heavy workloads compete for VRAM.
