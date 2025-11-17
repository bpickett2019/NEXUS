# Story 2.1: Provision Hetzner GPU Server and Install vLLM

Status: ready-for-dev

## Story

As a **developer**,
I want **Hetzner CCX43 GPU server provisioned with vLLM installed**,
so that **I can run Qwen2.5-VL-7B inference with 200ms latency and 50 agents/GPU capacity**.

## Acceptance Criteria

1. **Server Provisioned Successfully**
   - Hetzner CCX43 server provisioned: L40S GPU, 48GB VRAM, 8 vCPU, 64GB RAM
   - Ubuntu 22.04 LTS installed
   - Server accessible via SSH
   - Firewall configured with appropriate ports open
   - Server hostname and IP documented

2. **CUDA Drivers Installed**
   - CUDA 12.1+ drivers installed and verified
   - nvidia-smi command works and shows L40S GPU
   - GPU visible to system and accessible
   - CUDA toolkit installed for development

3. **Docker Infrastructure Ready**
   - Docker installed and configured
   - Docker Compose installed
   - nvidia-docker runtime configured
   - Test container can access GPU

4. **vLLM Installed and Running**
   - vLLM installed via pip or Docker
   - vLLM service configured to start on boot
   - Model: `Qwen/Qwen2.5-VL-7B-Instruct` downloaded and loaded
   - Service running on port 8001
   - GPU memory utilization configured to 90%
   - Max concurrent requests set to 50
   - Tensor parallelism set to 1 (single GPU)

5. **API Endpoint Validated**
   - HTTP endpoint accessible at `http://gpu-server:8001/v1/chat/completions`
   - Health check endpoint responds correctly
   - Can send test vision request and receive response
   - Response time <200ms for single image inference
   - API follows OpenAI-compatible format

6. **Cost Optimization Verified**
   - Server costs $190/month (verified from Hetzner pricing)
   - Capacity: 50 concurrent agents
   - Cost per agent: $3.80/month ($190 ÷ 50)
   - Auto-shutdown not configured (24/7 availability for production)

## Tasks / Subtasks

- [ ] **Task 1: Provision Hetzner CCX43 GPU Server** (AC: #1)
  - [ ] Subtask 1.1: Create Hetzner Cloud account or log in to existing
  - [ ] Subtask 1.2: Navigate to Cloud Console → Create Server
  - [ ] Subtask 1.3: Select CCX43 instance type (L40S GPU)
  - [ ] Subtask 1.4: Choose Ubuntu 22.04 LTS image
  - [ ] Subtask 1.5: Configure SSH keys for access
  - [ ] Subtask 1.6: Set server name: `ai-ceo-gpu-01`
  - [ ] Subtask 1.7: Select data center location (closest to user base)
  - [ ] Subtask 1.8: Configure firewall rules:
    - Allow SSH (22) from trusted IPs
    - Allow vLLM API (8001) from backend servers only
    - Block all other inbound traffic
  - [ ] Subtask 1.9: Launch server and verify SSH access
  - [ ] Subtask 1.10: Document server IP, hostname, and credentials in secure location

- [ ] **Task 2: Install CUDA Drivers** (AC: #2)
  - [ ] Subtask 2.1: SSH into server
  - [ ] Subtask 2.2: Update system packages: `sudo apt update && sudo apt upgrade -y`
  - [ ] Subtask 2.3: Add NVIDIA package repository
  - [ ] Subtask 2.4: Install CUDA 12.1+ drivers: `sudo apt install nvidia-driver-545 cuda-12-1 -y`
  - [ ] Subtask 2.5: Reboot server: `sudo reboot`
  - [ ] Subtask 2.6: Verify installation: `nvidia-smi` should show L40S GPU
  - [ ] Subtask 2.7: Verify CUDA version: `nvcc --version`
  - [ ] Subtask 2.8: Test GPU access with simple CUDA program

- [ ] **Task 3: Install Docker and nvidia-docker** (AC: #3)
  - [ ] Subtask 3.1: Install Docker: `curl -fsSL https://get.docker.com | sh`
  - [ ] Subtask 3.2: Add user to docker group: `sudo usermod -aG docker $USER`
  - [ ] Subtask 3.3: Install Docker Compose: `sudo apt install docker-compose-plugin -y`
  - [ ] Subtask 3.4: Install nvidia-docker runtime:
    ```bash
    distribution=$(. /etc/os-release;echo $ID$VERSION_ID)
    curl -s -L https://nvidia.github.io/nvidia-docker/gpgkey | sudo apt-key add -
    curl -s -L https://nvidia.github.io/nvidia-docker/$distribution/nvidia-docker.list | sudo tee /etc/apt/sources.list.d/nvidia-docker.list
    sudo apt update && sudo apt install -y nvidia-docker2
    ```
  - [ ] Subtask 3.5: Restart Docker: `sudo systemctl restart docker`
  - [ ] Subtask 3.6: Test GPU access in Docker:
    ```bash
    docker run --rm --gpus all nvidia/cuda:12.1.0-base-ubuntu22.04 nvidia-smi
    ```

- [ ] **Task 4: Install vLLM and Download Model** (AC: #4)
  - [ ] Subtask 4.1: Install Python 3.10+: `sudo apt install python3.10 python3-pip -y`
  - [ ] Subtask 4.2: Create virtual environment: `python3 -m venv /opt/vllm-env`
  - [ ] Subtask 4.3: Activate environment: `source /opt/vllm-env/bin/activate`
  - [ ] Subtask 4.4: Install vLLM: `pip install vllm==0.6.0`
  - [ ] Subtask 4.5: Install additional dependencies:
    ```bash
    pip install torch==2.5.0 transformers==4.46.0 pillow
    ```
  - [ ] Subtask 4.6: Download Qwen2.5-VL-7B model:
    ```bash
    python -c "from transformers import AutoModel; AutoModel.from_pretrained('Qwen/Qwen2.5-VL-7B-Instruct')"
    ```
  - [ ] Subtask 4.7: Verify model files downloaded to cache (~14GB)

- [ ] **Task 5: Configure vLLM Service** (AC: #4)
  - [ ] Subtask 5.1: Create systemd service file: `/etc/systemd/system/vllm-qwen.service`
  - [ ] Subtask 5.2: Configure service with startup command:
    ```bash
    vllm serve Qwen/Qwen2.5-VL-7B-Instruct \
      --host 0.0.0.0 \
      --port 8001 \
      --gpu-memory-utilization 0.90 \
      --max-model-len 8192 \
      --tensor-parallel-size 1 \
      --dtype bfloat16 \
      --max-num-seqs 50
    ```
  - [ ] Subtask 5.3: Enable service: `sudo systemctl enable vllm-qwen`
  - [ ] Subtask 5.4: Start service: `sudo systemctl start vllm-qwen`
  - [ ] Subtask 5.5: Check status: `sudo systemctl status vllm-qwen`
  - [ ] Subtask 5.6: Monitor logs: `sudo journalctl -u vllm-qwen -f`
  - [ ] Subtask 5.7: Wait for model to load (may take 2-3 minutes)

- [ ] **Task 6: Test API Endpoint** (AC: #5)
  - [ ] Subtask 6.1: Test health check: `curl http://localhost:8001/health`
  - [ ] Subtask 6.2: Create test image (base64-encoded screenshot)
  - [ ] Subtask 6.3: Send test vision request:
    ```bash
    curl -X POST http://localhost:8001/v1/chat/completions \
      -H "Content-Type: application/json" \
      -d '{
        "model": "Qwen/Qwen2.5-VL-7B-Instruct",
        "messages": [{
          "role": "user",
          "content": [
            {"type": "image_url", "image_url": {"url": "data:image/png;base64,..."}},
            {"type": "text", "text": "Describe this image"}
          ]
        }],
        "temperature": 0.1,
        "max_tokens": 1024
      }'
    ```
  - [ ] Subtask 6.4: Verify response format matches OpenAI API spec
  - [ ] Subtask 6.5: Measure response time (should be <200ms)
  - [ ] Subtask 6.6: Run load test with 10 concurrent requests
  - [ ] Subtask 6.7: Verify GPU utilization stays at 80-95%

- [ ] **Task 7: Document Deployment** (AC: #6)
  - [ ] Subtask 7.1: Create deployment guide: `docs/deployment/vllm-hetzner.md`
  - [ ] Subtask 7.2: Document server specifications and credentials
  - [ ] Subtask 7.3: Document API endpoint URL and authentication (if any)
  - [ ] Subtask 7.4: Add monitoring instructions (GPU usage, logs, etc.)
  - [ ] Subtask 7.5: Document cost breakdown: $190/month for 50 agents = $3.80/agent
  - [ ] Subtask 7.6: Create troubleshooting guide for common issues
  - [ ] Subtask 7.7: Update architecture.md with deployed endpoint details

- [ ] **Task 8: Verify Cost Model** (AC: #6)
  - [ ] Subtask 8.1: Confirm Hetzner CCX43 pricing: $190/month
  - [ ] Subtask 8.2: Calculate per-agent cost: $190 ÷ 50 = $3.80/agent/month
  - [ ] Subtask 8.3: Verify capacity: 50 concurrent requests without degradation
  - [ ] Subtask 8.4: Document cost in PRD cost model section
  - [ ] Subtask 8.5: Compare to Modal/serverless alternatives (should show 75% savings)

## Dev Notes

### Architecture Context

This story implements the **vLLM Infrastructure for Qwen2.5-VL-7B** component defined in:
- **[epics.md](../epics.md)**: Lines 336-387 (Epic 2: Self-Hosted AI Inference Layer)
- **[MVP-TECH-STACK-FINAL.md](../MVP-TECH-STACK-FINAL.md)**: vLLM installation and configuration guide
- **[architecture.md](../architecture.md)**: Lines 347-377 (Agent Orchestration Stack - vLLM + OmniParser)
- **[PRD.md](../PRD.md)**: 3-Layer Architecture (Vision Layer using Qwen for UI analysis)

**Key Design Decisions:**
- **Hetzner CCX43 chosen over Modal** for 75% cost reduction ($3.80/agent vs $15/agent)
- **L40S GPU** provides optimal price/performance for Qwen2.5-VL-7B
- **90% GPU memory utilization** maximizes throughput while preventing OOM errors
- **50 concurrent requests** matches expected agent load (room for growth to 100 agents)
- **Port 8001** dedicated to vision inference (separates from other services)

### Technology Stack

**Server Specifications:**
- **Instance**: Hetzner CCX43
- **GPU**: NVIDIA L40S, 48GB VRAM
- **CPU**: 8 vCPU
- **RAM**: 64GB
- **Storage**: NVMe SSD (sufficient for model cache)
- **Cost**: €175/month (~$190/month)

**Software Stack:**
- **OS**: Ubuntu 22.04 LTS
- **CUDA**: 12.1+ (required for vLLM 0.6.0+)
- **Docker**: Latest stable + nvidia-docker runtime
- **Python**: 3.10+
- **vLLM**: 0.6.0 (PagedAttention, continuous batching)
- **Model**: Qwen/Qwen2.5-VL-7B-Instruct (14GB model weights)

**vLLM Configuration:**
```bash
vllm serve Qwen/Qwen2.5-VL-7B-Instruct \
  --host 0.0.0.0 \
  --port 8001 \
  --gpu-memory-utilization 0.90 \
  --max-model-len 8192 \
  --tensor-parallel-size 1 \
  --dtype bfloat16 \
  --max-num-seqs 50
```

### Performance Targets

**Latency (from epic acceptance criteria):**
- Target: <200ms p95 for single image inference
- Breakdown:
  - Model inference: ~150-180ms
  - Network overhead: ~10-20ms
  - vLLM scheduling: ~10ms

**Throughput:**
- 50 concurrent requests (matches `--max-num-seqs`)
- Target: 40-60 requests/second sustained
- GPU utilization: 80-95% under load

**Cost Efficiency:**
- Server: $190/month (24/7 availability)
- Capacity: 50 agents minimum (can scale to 100 with optimization)
- Per agent: $3.80/month (75% cheaper than Modal at $15/agent)

### Security Considerations

**Firewall Configuration:**
- SSH (22): Restricted to trusted IPs only
- vLLM API (8001): Accessible only from backend servers (private network)
- Block all other inbound traffic

**SSH Hardening:**
- Disable password authentication (key-only)
- Change default SSH port (optional)
- Use fail2ban for brute-force protection

### References

**Source Documents:**
- [epics.md](../epics.md) Lines 336-387: Epic 2 overview and Story 2.1
- [MVP-TECH-STACK-FINAL.md](../MVP-TECH-STACK-FINAL.md): Complete deployment guide
- [architecture.md](../architecture.md) Lines 347-377: vLLM deployment pattern
- [PRD.md](../PRD.md): 3-Layer Architecture and cost model

**External Documentation:**
- [Hetzner Cloud Docs](https://docs.hetzner.com/cloud/)
- [vLLM Documentation](https://docs.vllm.ai)
- [Qwen2.5-VL Model Card](https://huggingface.co/Qwen/Qwen2.5-VL-7B-Instruct)
- [NVIDIA CUDA Installation Guide](https://docs.nvidia.com/cuda/cuda-installation-guide-linux/)

## Dev Agent Record

### Context Reference

- [2-1-provision-hetzner-gpu-server-and-install-vllm.context.xml](2-1-provision-hetzner-gpu-server-and-install-vllm.context.xml)

### Agent Model Used

claude-sonnet-4-5-20250929

### Debug Log References

<!-- Will be populated during development -->

### Completion Notes List

<!-- Will be populated by dev agent upon completion -->

### File List

<!-- Will be populated by dev agent showing all files created/modified -->
