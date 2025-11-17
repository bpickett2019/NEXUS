# Quick Reference: GPU Provisioning Story 2.1

## Current Status
- **Story 2.1:** DRAFTED (ready for implementation)
- **No code exists yet** - this is a specification document
- **Implementation Ready:** 8 major tasks with 72 detailed subtasks
- **Estimated Duration:** Day 1-2 of sprint

---

## Key Files to Reference During Implementation

### Primary Story Document
- **Path:** `docs/technical/EE/stories/2-1-provision-hetzner-gpu-server-and-install-vllm.md`
- **Length:** 280+ lines of detailed requirements
- **Contains:** All acceptance criteria, tasks, subtasks, and configuration details

### Supporting Documentation
1. **Tech Spec Epic 2:** `docs/technical/EE/epics/tech-spec-epic-002.md` - Infrastructure specs, API contracts, performance requirements
2. **Architecture:** `docs/technical/EE/architecture.md` - Design decisions, vision pipeline, deployment strategy
3. **Tech Stack:** `docs/technical/EE/TECH_STACK.md` - Overview of all components and alternatives

### Deployment Scripts (to leverage/extend)
- **Hetzner Deploy:** `ai-ceo-os/build/deploy-from-hetzner-snapshot.sh` - Existing VM deployment from snapshot
- **Hetzner Build:** `ai-ceo-os/build/build-hetzner-snapshot.sh` - Existing image build script
- **Cloud-Init Template:** `ai-ceo-os/cloud-init/user-data.template.yaml` - Tenant customization
- **AWS Alternative:** `ai-ceo-os/build/deploy-from-aws-ami.py` - AWS equivalent script

---

## The 8 Implementation Tasks

### Task 1: Provision Hetzner CCX43 GPU Server (10 subtasks)
**Acceptance Criteria:** Server Provisioned Successfully

**Key Subtasks:**
- Create Hetzner account / log in
- Select CCX43 instance (L40S GPU, 48GB VRAM, 8 vCPU, 64GB RAM)
- Choose Ubuntu 22.04 LTS image
- Configure SSH keys and firewall
- Set server name to `ai-ceo-gpu-01`
- Document server IP and credentials

**Environment Variable Needed:**
```bash
export HETZNER_API_TOKEN=your-token
```

---

### Task 2: Install CUDA Drivers (8 subtasks)
**Acceptance Criteria:** CUDA Drivers Installed

**Key Subtasks:**
- SSH into server
- Update packages: `sudo apt update && sudo apt upgrade -y`
- Add NVIDIA package repository
- Install CUDA 12.1+: `sudo apt install nvidia-driver-545 cuda-12-1 -y`
- Reboot server
- Verify with `nvidia-smi` (should show L40S GPU)
- Verify with `nvcc --version`
- Test GPU access with simple CUDA program

**Key Commands:**
```bash
nvidia-smi                          # Verify GPU visible
nvcc --version                      # Verify CUDA version
```

---

### Task 3: Install Docker and nvidia-docker (6 subtasks)
**Acceptance Criteria:** Docker Infrastructure Ready

**Key Subtasks:**
- Install Docker: `curl -fsSL https://get.docker.com | sh`
- Add user to docker group: `sudo usermod -aG docker $USER`
- Install Docker Compose: `sudo apt install docker-compose-plugin -y`
- Install nvidia-docker runtime
- Restart Docker: `sudo systemctl restart docker`
- Test GPU access in Docker:
  ```bash
  docker run --rm --gpus all nvidia/cuda:12.1.0-base-ubuntu22.04 nvidia-smi
  ```

---

### Task 4: Install vLLM and Download Model (7 subtasks)
**Acceptance Criteria:** vLLM Installed and Running

**Key Subtasks:**
- Install Python 3.10+: `sudo apt install python3.10 python3-pip -y`
- Create venv: `python3 -m venv /opt/vllm-env`
- Activate: `source /opt/vllm-env/bin/activate`
- Install vLLM 0.6.0: `pip install vllm==0.6.0`
- Install dependencies:
  ```bash
  pip install torch==2.5.0 transformers==4.46.0 pillow
  ```
- Download Qwen2.5-VL-7B model (~14GB):
  ```bash
  python -c "from transformers import AutoModel; AutoModel.from_pretrained('Qwen/Qwen2.5-VL-7B-Instruct')"
  ```
- Verify model cached

---

### Task 5: Configure vLLM Service (7 subtasks)
**Acceptance Criteria:** vLLM Service Running on Port 8001

**Key Subtasks:**
- Create systemd service: `/etc/systemd/system/vllm-qwen.service`
- Service startup command:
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
- Enable service: `sudo systemctl enable vllm-qwen`
- Start service: `sudo systemctl start vllm-qwen`
- Check status: `sudo systemctl status vllm-qwen`
- Monitor logs: `sudo journalctl -u vllm-qwen -f`
- Wait for model to load (2-3 minutes)

---

### Task 6: Test API Endpoint (7 subtasks)
**Acceptance Criteria:** API Endpoint Validated, <200ms Latency

**Key Subtasks:**
- Health check: `curl http://localhost:8001/health`
- Create test image (base64-encoded)
- Send test vision request:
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
- Verify response format (OpenAI-compatible)
- Measure response time (<200ms target)
- Run load test: 10 concurrent requests
- Verify GPU utilization: 80-95%

---

### Task 7: Document Deployment (7 subtasks)
**Acceptance Criteria:** Deployment Guide Complete

**Files to Create:**
1. **Deployment guide:** `docs/deployment/vllm-hetzner.md`
2. **Server specifications and credentials** (secure location)
3. **API endpoint URL documentation** - `http://<server-ip>:8001/v1/chat/completions`
4. **Monitoring instructions** - GPU usage, logs, etc.
5. **Cost breakdown:** $190/month for 50 agents = $3.80/agent
6. **Troubleshooting guide** - Common issues and solutions
7. **Update architecture.md** with deployed endpoint details

---

### Task 8: Verify Cost Model (5 subtasks)
**Acceptance Criteria:** Cost Optimization Verified

**Key Subtasks:**
1. Confirm Hetzner CCX43 pricing: $190/month
2. Calculate per-agent cost: $190 ÷ 50 = $3.80/agent/month
3. Verify capacity: 50 concurrent requests sustained
4. Document cost in PRD cost model section
5. Compare to Modal/serverless alternatives (should show 75% savings)

---

## Critical Configuration Details

### Server Specs
```
Instance: Hetzner CCX43
GPU: NVIDIA L40S (48GB VRAM)
CPU: 8 vCPU (AMD EPYC)
RAM: 64GB
Storage: 240GB NVMe SSD
Cost: €175/month (~$190/month)
```

### vLLM Configuration
```bash
--gpu-memory-utilization 0.90       # Use 90% of GPU VRAM
--max-model-len 8192                # Max sequence length
--tensor-parallel-size 1            # Single GPU (no sharding)
--dtype bfloat16                    # Data type for efficiency
--max-num-seqs 50                   # Max concurrent requests
```

### Performance Targets
- Latency: <200ms p95 for single image inference
- Throughput: 40-60 requests/second sustained
- GPU utilization: 80-95% under load
- Capacity: 50 concurrent agents per GPU

### Model Details
```
Model: Qwen/Qwen2.5-VL-7B-Instruct
Size: 7B parameters, 14GB weights
Supports: Vision + language multimodal tasks
API: OpenAI-compatible /v1/chat/completions
```

---

## Dependencies & Prerequisites

### Hetzner Cloud
- **API Token:** `HETZNER_API_TOKEN` environment variable
- **SSH Key:** Already configured in Hetzner console
- **Account:** Must have billing method on file

### Python & Tools
- Python 3.10+
- pip package manager
- Virtual environment support
- jq (for JSON parsing in deployment scripts)
- curl (for API testing)

### Network
- Port 8001 open on server (for vLLM API)
- Port 22 open for SSH access
- Outbound HTTPS for model downloads from HuggingFace

---

## Blockers & Dependencies

### What Story 2.1 Needs
- Epic 1 (AI CEO OS) - COMPLETE ✓ (not a blocker)
- Hetzner Cloud account with API token

### What Story 2.1 Blocks
- Story 2.2: OmniParser service (needs GPU server IP)
- Story 2.3: Claude integration (needs coordinator running)
- Story 2.5-2.6: Vision pipeline orchestration
- End-to-end agent automation

---

## Implementation Checklist

- [ ] **Task 1:** Server provisioned, SSH accessible, credentials documented
- [ ] **Task 2:** CUDA drivers installed, `nvidia-smi` shows L40S GPU
- [ ] **Task 3:** Docker + nvidia-docker running, GPU accessible in containers
- [ ] **Task 4:** vLLM installed, Qwen2.5-VL-7B model downloaded (~14GB)
- [ ] **Task 5:** vLLM service running on port 8001, starts on boot
- [ ] **Task 6:** API endpoint tested, <200ms latency verified, load test passed
- [ ] **Task 7:** Deployment documentation complete and updated
- [ ] **Task 8:** Cost model verified ($3.80/agent/month for vision)

---

## Next Stories (After 2.1)

**Story 2.2:** OmniParser Service (CPU-based UI parsing)
**Story 2.3:** Claude Integration (Strategic brain)
**Story 2.4:** Pinecone Setup (Collective intelligence)
**Story 2.5:** LangGraph Orchestration (Workflow coordination)
**Story 2.6:** Vision Pipeline Integration (Full vision system)

---

## Support & References

**Documentation:**
- [vLLM Docs](https://docs.vllm.ai)
- [Qwen2.5-VL Model Card](https://huggingface.co/Qwen/Qwen2.5-VL-7B-Instruct)
- [Hetzner Cloud API](https://docs.hetzner.cloud/)
- [NVIDIA CUDA Installation](https://docs.nvidia.com/cuda/cuda-installation-guide-linux/)

**Story Artifact Files:**
- Main story: `docs/technical/EE/stories/2-1-provision-hetzner-gpu-server-and-install-vllm.md`
- Story context: `docs/technical/EE/stories/2-1-provision-hetzner-gpu-server-and-install-vllm.context.xml`
- Tech spec: `docs/technical/EE/epics/tech-spec-epic-002.md`

