# GPU/vLLM Codebase Search Results

## Search Date: 2025-11-15
## Scope: AI CEO project at /Users/bp/AI CEO

---

## EXECUTIVE SUMMARY

The codebase currently contains **NO existing GPU/vLLM implementation code**, but extensive **planning and specification documentation** that defines the complete implementation requirements. The infrastructure is in the planning phase with Story 2.1 marked as "drafted" (not yet implemented).

**Current State:** Documentation-driven planning phase
**Key File:** `/Users/bp/AI CEO/docs/technical/EE/stories/2-1-provision-hetzner-gpu-server-and-install-vllm.md`

---

## 1. GPU/VLLM-RELATED CODE

### Status: NOT YET IMPLEMENTED

**Files Found:** 0 active implementations
- No vLLM server code
- No GPU initialization scripts
- No model loading utilities
- No inference client implementations

**Planning Documentation Found:** ✓

---

## 2. GPU/VLLM PLANNING & SPECIFICATIONS

### Story 2.1: Provision Hetzner GPU Server and Install vLLM
**Path:** `/Users/bp/AI CEO/docs/technical/EE/stories/2-1-provision-hetzner-gpu-server-and-install-vllm.md`

**Status:** Drafted (Not yet in development)

**Key Content:**
- **Story Definition:** "As a developer, I want Hetzner CCX43 GPU server provisioned with vLLM installed, so that I can run Qwen2.5-VL-7B inference with 200ms latency and 50 agents/GPU capacity"

- **Acceptance Criteria (6 total):**
  1. Server Provisioned Successfully (Hetzner CCX43: L40S GPU, 48GB VRAM, 8 vCPU, 64GB RAM)
  2. CUDA Drivers Installed (12.1+, nvidia-smi verification)
  3. Docker Infrastructure Ready (Docker, Docker Compose, nvidia-docker)
  4. vLLM Installed and Running (v0.6.0, Qwen/Qwen2.5-VL-7B-Instruct on port 8001)
  5. API Endpoint Validated (OpenAI-compatible at http://gpu-server:8001/v1/chat/completions)
  6. Cost Optimization Verified ($190/month for 50 agents = $3.80/agent)

- **Implementation Tasks (8 major tasks with 72 subtasks):**
  1. Provision Hetzner CCX43 GPU Server (Task 1, 10 subtasks)
  2. Install CUDA Drivers (Task 2, 8 subtasks)
  3. Install Docker and nvidia-docker (Task 3, 6 subtasks)
  4. Install vLLM and Download Model (Task 4, 7 subtasks)
  5. Configure vLLM Service (Task 5, 7 subtasks)
  6. Test API Endpoint (Task 6, 7 subtasks)
  7. Document Deployment (Task 7, 7 subtasks)
  8. Verify Cost Model (Task 8, 5 subtasks)

- **vLLM Configuration Command:**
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

- **Performance Targets:**
  - Latency: <200ms p95 for single image inference
  - Throughput: 40-60 requests/second sustained
  - GPU utilization: 80-95% under load
  - Capacity: 50 concurrent agents per GPU

**Story Context File:** `/Users/bp/AI CEO/docs/technical/EE/stories/2-1-provision-hetzner-gpu-server-and-install-vllm.context.xml`

---

## 3. SERVER PROVISIONING & INFRASTRUCTURE

### 3.1 Hetzner Cloud Integration

**Files Found:**

1. **Deploy Script:** `/Users/bp/AI CEO/ai-ceo-os/build/deploy-from-hetzner-snapshot.sh`
   - Type: Bash script
   - Functions:
     - Verifies Hetzner snapshot exists
     - Creates server from snapshot via hcloud API
     - Waits for server ready and tests SSH
     - Returns server IP and connection details
   - Dependencies: `jq`, `curl`, `ssh`, Hetzner API token
   - Usage: `./deploy-from-hetzner-snapshot.sh <snapshot-id> <vm-name>`

2. **Build Script:** `/Users/bp/AI CEO/ai-ceo-os/build/build-hetzner-snapshot.sh`
   - Type: Bash script
   - Functions:
     - Creates CX22 build server
     - Copies ai-ceo-os directory to server
     - Runs installation scripts
     - Creates snapshot after validation
     - Tags with version and date
     - Deletes build server
   - Time: ~10-15 minutes
   - Cost: ~€0.01 (build server hourly billing)

**Environment Variables:**
```bash
HETZNER_API_TOKEN         # Hetzner Cloud API token
SSH_KEY_ID               # Hetzner SSH key ID (default: 103835940)
SSH_KEY_PATH             # SSH key path (default: ~/.ssh/id_ed25519_runpod)
SERVER_TYPE              # Instance type (default: cx21)
LOCATION                 # Data center (default: nbg1 - Nuremberg)
VERSION                  # Version tag (e.g., v1.0.0)
```

### 3.2 Cloud-Init / VM Customization

**Files Found:**

1. **Cloud-Init Template:** `/Users/bp/AI CEO/ai-ceo-os/cloud-init/user-data.template.yaml`
   - Type: YAML cloud-init configuration
   - Key Features:
     - Tenant-specific hostname configuration
     - VNC port customization per tenant
     - systemd service definitions (wayvnc, vm-agent)
     - VM agent installer script
     - Tenant configuration file generation
   - Variables to Replace:
     - `{{TENANT_ID}}` - Unique tenant identifier
     - `{{WAYVNC_PORT}}` - VNC port (e.g., 5900)
     - `{{VM_AGENT_URL}}` - Agent binary download URL
     - `{{COORDINATOR_ENDPOINT}}` - API endpoint for coordination

2. **User-Data Generator:** `/Users/bp/AI CEO/ai-ceo-os/cloud-init/generate-user-data.py`
   - Type: Python script
   - Purpose: Generate tenant-specific cloud-init configuration
   - Functions:
     - Reads template file
     - Replaces variables with provided values
     - Outputs to file or stdout
   - CLI Arguments:
     ```bash
     python generate-user-data.py <tenant-id> \
       --port 5900 \
       --agent-url https://... \
       --coordinator https://... \
       --output output.yaml
     ```

### 3.3 AWS Integration (Alternative to Hetzner)

**Files Found:**

1. **AWS Deployment Script:** `/Users/bp/AI CEO/ai-ceo-os/build/deploy-from-aws-ami.py`
   - Type: Python script using boto3
   - Similar to Hetzner deployment but for AWS EC2
   - HIPAA-compliant: EBS encryption, security groups, BAA tagging

2. **AWS Build Script:** `/Users/bp/AI CEO/ai-ceo-os/build/build-aws-ami.py`
   - Type: Python script using boto3
   - Creates AMI from EC2 instance
   - HIPAA compliance features: encryption, tagging, security configuration

---

## 4. API CLIENT INFRASTRUCTURE

### 4.1 Coordinator/Orchestration API

**Status:** Planning phase (no implementation yet)

**Expected Architecture** (from docs):
- **Endpoint:** `https://api.aiceo.example.com` (customizable per tenant)
- **Purpose:** Coordinate multi-agent workflows and task execution
- **Technology:** FastAPI (Python) + PostgreSQL + LangGraph

**Configuration References:**
- Cloud-init template: `{{COORDINATOR_ENDPOINT}}`
- User-data script sets `COORDINATOR_ENDPOINT` environment variable

### 4.2 Expected vLLM API Client

**Status:** To be implemented in Story 2.1

**API Contract** (from tech spec):
```bash
POST http://gpu-server:8001/v1/chat/completions
Content-Type: application/json

{
  "model": "Qwen/Qwen2.5-VL-7B-Instruct",
  "messages": [
    {
      "role": "user",
      "content": [
        {"type": "image_url", "image_url": {"url": "data:image/png;base64,..."}},
        {"type": "text", "text": "What button should I click to submit this form?"}
      ]
    }
  ],
  "temperature": 0.3,
  "max_tokens": 512
}
```

**Response Format:** OpenAI-compatible JSON

---

## 5. CONFIGURATION & ENVIRONMENT

### 5.1 Docker/Compose Files

**Status:** NOT FOUND

- No Dockerfile for vLLM service
- No docker-compose.yml for vLLM deployment
- No container orchestration configs

**Planning Reference:**
- Story 2.1 Task 3: "Install Docker and nvidia-docker"
- Task 3.5: "Test GPU access in Docker"

### 5.2 Environment Variables

**Documented in:**
- Cloud-init configuration: `/Users/bp/AI CEO/ai-ceo-os/cloud-init/user-data.template.yaml`
- Deploy scripts: `/Users/bp/AI CEO/ai-ceo-os/build/deploy-from-hetzner-snapshot.sh`

**Expected Variables (for GPU Server):**
```bash
CUDA_VISIBLE_DEVICES=0              # GPU device selection
VLLM_GPU_MEMORY_UTILIZATION=0.90   # GPU memory allocation
TRANSFORMERS_CACHE=/path/to/models # Model cache location
VLLM_PORT=8001                      # vLLM service port
VLLM_MODEL=Qwen/Qwen2.5-VL-7B-Instruct
```

---

## 6. TESTING & VALIDATION

### 6.1 Testing Strategy

**Status:** Planning phase (test procedures documented in Story 2.1)

**Story 2.1 Task 6: Test API Endpoint**
1. Health check: `curl http://localhost:8001/health`
2. Vision inference test:
   ```bash
   curl -X POST http://localhost:8001/v1/chat/completions \
     -H "Content-Type: application/json" \
     -d '{"model": "...", "messages": [...]}' 
   ```
3. Performance verification: <200ms response time
4. Load testing: 10 concurrent requests
5. GPU utilization check: 80-95% under load

### 6.2 Build Validation Script

**File:** `/Users/bp/AI CEO/ai-ceo-os/build/validate-build-scripts.sh`
- Validates all build components
- Runs tests across Stories 1.1-1.6
- Output example shows 18 passed tests

### 6.3 Integration Tests

**Status:** NOT YET IMPLEMENTED

- No test files for vLLM integration
- No performance benchmarks for vision inference
- No load testing scripts

---

## 7. DOCUMENTATION & ARCHITECTURE

### 7.1 Epic 2 Technical Specification

**File:** `/Users/bp/AI CEO/docs/technical/EE/epics/tech-spec-epic-002.md`

**Contains:**
- Complete 3-Layer AI Architecture:
  1. **Layer 1:** Claude Sonnet 4 (Strategic Brain)
  2. **Layer 2:** OmniParser + Qwen2.5-VL-7B (Vision & Execution)
  3. **Layer 3:** Pinecone (Collective Intelligence)

- **Infrastructure Requirements:**
  - Hetzner CCX43 GPU Server specifications
  - Hetzner CCX22 CPU Server (for OmniParser)
  - Software stack versions (CUDA 12.1+, vLLM 0.6.0+, Python 3.11+)

- **API Contracts:**
  - vLLM OpenAI-compatible endpoint
  - OmniParser API specification
  - Claude Sonnet 4 integration
  - Pinecone vector search

- **Performance Requirements:**
  - Vision Pipeline: 220ms p95 latency (OmniParser 10ms + Qwen 200ms)
  - Throughput: 5000 requests/minute per GPU server
  - Cost Model: $12.18/agent/month total (75% reduction vs. old architecture)

### 7.2 Architecture Decision Document

**File:** `/Users/bp/AI CEO/docs/technical/EE/architecture.md`

**Key Architecture Decisions:**
- Multi-cloud strategy (Hetzner + AWS)
- Two-stage vision pipeline (OmniParser → Qwen2.5-VL-7B)
- vLLM self-hosting on Hetzner for cost optimization
- Hybrid LangGraph (centralized coordinator + lightweight VM agents)

### 7.3 Technical Stack Documentation

**File:** `/Users/bp/AI CEO/docs/technical/EE/TECH_STACK.md`

**Contains:**
- Why OS-level automation (vs browser-only tools)
- Three automation paths (Web, Desktop, Legacy)
- Multi-model vision system with cost comparisons
- Technology stack with version numbers

### 7.4 Product Requirements Document

**File:** `/Users/bp/AI CEO/docs/technical/EE/PRD.md`

**Contains:**
- 3-Layer Intelligence Architecture detailed breakdown
- Cost model analysis: $3.80/agent/month for GPU inference
- Success metrics and market positioning
- Deployment strategy and roadmap

---

## 8. PROJECT INFRASTRUCTURE & DEPENDENCIES

### 8.1 AI CEO OS (Foundation)

**Path:** `/Users/bp/AI CEO/ai-ceo-os/`

**Key Components (Stories 1.1-1.6):**
1. Story 1.1: Minimal Ubuntu 22.04 base
2. Story 1.2: KWin + Wayland stack
3. Story 1.3: Automation toolchain (ydotool, grim, slurp)
4. Story 1.4: VNC streaming (wayvnc)
5. Story 1.5: Flatpak application platform
6. Story 1.6: VM image packaging (Hetzner snapshot + AWS AMI)

**README:** `/Users/bp/AI CEO/ai-ceo-os/README.md` (477 lines of comprehensive documentation)

### 8.2 Deployment Status Tracking

**File:** `/Users/bp/AI CEO/docs/sprint-status.yaml`

**Contains:** Sprint tracking for all stories, including Epic 2 implementation status

---

## 9. MODEL & FRAMEWORK SPECIFICATIONS

### 9.1 Vision Model: Qwen2.5-VL-7B

**Specifications (from docs):**
- **Size:** 7B parameters
- **Training Data:** 1.5M high-quality vision-language samples
- **Deployment:** vLLM on Hetzner CCX43 GPU
- **Latency:** 200ms per inference (p95) with vLLM batching
- **Model Card:** https://huggingface.co/Qwen/Qwen2.5-VL-7B-Instruct
- **Dependencies:**
  - torch==2.5.0
  - transformers==4.46.0
  - accelerate==1.2.0
  - pillow (for image processing)

### 9.2 Secondary Model: OmniParser

**Specifications (from docs):**
- **Type:** UI element detection (Microsoft Research)
- **Deployment:** CPU-based (Hetzner CCX22)
- **Speed:** ~10ms per parse
- **Output:** JSON with element bounding boxes, types, text
- **Purpose:** Fast, structured screen understanding before Qwen

### 9.3 Strategic Model: Claude Sonnet 4

**Specifications (from docs):**
- **Deployment:** Anthropic API (not self-hosted)
- **Cost:** ~$3.83/agent/month
- **Latency:** 500ms average
- **Purpose:** Strategic business reasoning and task planning
- **Integration:** Python SDK (from Anthropic)

---

## 10. DEVELOPMENT PHASE STATUS

### Current Workflow Status

From `/Users/bp/AI CEO/docs/sprint-status.yaml`:

**Epic 2 Status:** IN PLANNING

**Story 2.1 Status:** DRAFTED (not yet IN PROGRESS)

**Blocking Condition:** Story 2.1 must move from DRAFTED → IN PROGRESS → READY FOR REVIEW → DONE

---

## 11. KEY FILES & RELATIVE PATHS

| # | Path | Type | Status | Purpose |
|----|------|------|--------|---------|
| 1 | `docs/technical/EE/stories/2-1-provision-hetzner-gpu-server-and-install-vllm.md` | Story Document | Drafted | Complete vLLM deployment tasks & acceptance criteria |
| 2 | `docs/technical/EE/stories/2-1-provision-hetzner-gpu-server-and-install-vllm.context.xml` | Story Context | Generated | Story metadata and artifact references |
| 3 | `docs/technical/EE/epics/tech-spec-epic-002.md` | Tech Spec | Draft | Infrastructure & API specifications for entire epic |
| 4 | `docs/technical/EE/architecture.md` | Architecture | Draft | Strategic architectural decisions |
| 5 | `docs/technical/EE/TECH_STACK.md` | Tech Overview | Published | Technical stack and automation paths |
| 6 | `docs/technical/EE/PRD.md` | Requirements | Published | Product requirements and business model |
| 7 | `ai-ceo-os/build/deploy-from-hetzner-snapshot.sh` | Deployment Script | Implementation | Deploy VMs from Hetzner snapshots |
| 8 | `ai-ceo-os/build/build-hetzner-snapshot.sh` | Build Script | Implementation | Create Hetzner snapshot from ai-ceo-os |
| 9 | `ai-ceo-os/cloud-init/user-data.template.yaml` | Cloud-Init | Implementation | Tenant customization template |
| 10 | `ai-ceo-os/cloud-init/generate-user-data.py` | Python Script | Implementation | Generate tenant-specific cloud-init |
| 11 | `ai-ceo-os/README.md` | Project README | Published | Complete AI CEO OS documentation (477 lines) |
| 12 | `ai-ceo-os/build/deploy-from-aws-ami.py` | AWS Deployment | Implementation | Deploy VMs from AWS AMI |
| 13 | `ai-ceo-os/build/build-aws-ami.py` | AWS Build | Implementation | Create AWS AMI from EC2 instance |

---

## 12. DEPENDENCIES & EXTERNAL SERVICES

### 12.1 Hetzner Cloud Dependencies

**API Token:** Required environment variable `HETZNER_API_TOKEN`
**Python SDK:** `hcloud 2.11.0` (from architecture docs)
**HTTP Client:** `jq` (for API response parsing in bash scripts)

### 12.2 AWS Dependencies

**Credentials:** `AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`
**Python SDK:** `boto3 1.40.70` (from architecture docs)
**Key Pair:** AWS EC2 key pair in region

### 12.3 Model Dependencies

**vLLM Version:** 0.6.0+ (required for Qwen2.5-VL support)
**PyTorch:** 2.5.0
**Transformers:** 4.46.0
**Accelerate:** 1.2.0

### 12.4 API Dependencies

**Claude Sonnet 4:** Anthropic API key
**Pinecone:** Pinecone API key for vector database
**Coordinator API:** Custom FastAPI endpoint (not yet implemented)

---

## 13. MISSING IMPLEMENTATIONS

### Code Not Yet Written:

1. **vLLM Server Code**
   - No model loading scripts
   - No inference endpoints implementation
   - No health check endpoints
   - No configuration management

2. **API Client Libraries**
   - No vLLM HTTP client (Python)
   - No OmniParser client
   - No coordinator API client
   - No Pinecone integration (mentioned but not coded)

3. **Orchestration Layer**
   - No LangGraph workflow definitions
   - No task decomposition logic
   - No vision pipeline implementation

4. **Testing Infrastructure**
   - No integration tests for vLLM
   - No performance benchmarks
   - No load testing scripts
   - No CI/CD pipelines for inference validation

5. **Monitoring & Observability**
   - No logging configuration for vLLM
   - No metrics collection
   - No health check monitoring
   - No performance tracking

6. **Docker Infrastructure**
   - No Dockerfile for vLLM service
   - No docker-compose for multi-service orchestration
   - No registry/image management

---

## 14. CRITICAL DEPENDENCIES & BLOCKERS

From architecture.md (Critical Path Analysis):

### Blocking Order:
1. **Epic 1 (AI CEO OS)** - MUST complete before anything else
2. **VM Agent** - Depends on Epic 1 complete (VM images needed)
3. **Infrastructure** - Depends on Epic 1 (deployment scripts working)
4. **LangGraph** - Depends on VM Agent responding to RPC
5. **Backend** - Depends on LangGraph operational
6. **Frontend** - Depends on Backend API available

### Current Blocker:
**Story 2.1 (GPU Provisioning) blocks Epic 2 completion**, which blocks:
- Vision pipeline orchestration (Story 2.5-2.6)
- Claude integration (Story 2.3)
- Pinecone integration (Story 2.4)
- End-to-end agent automation

---

## 15. COST MODEL & PRICING

From specifications:
- **GPU Server:** $190/month (Hetzner CCX43 with L40S GPU)
- **Capacity:** 50 concurrent agents per GPU
- **Per-Agent Cost:** $3.80/month (vision inference only)
- **Total Cost per Agent:** $12.18/month (including Claude + orchestration)
  - Vision Inference (vLLM): $3.80
  - CPU Orchestration: $0.86
  - Claude API: $3.83
  - Other: $3.69

**Competitive Advantage:** 75% cost reduction vs. serverless multi-model ($23.92 vs. $12.18)

---

## 16. SUMMARY TABLE

| Category | Status | Count | Key Reference |
|----------|--------|-------|-----------------|
| GPU/vLLM Code | Not Implemented | 0 | Story 2.1 (Drafted) |
| Planning Documents | Complete | 6 major docs | docs/technical/EE/ |
| Deployment Scripts | Implemented | 4 scripts | ai-ceo-os/build/ |
| Cloud Integration | Implemented | 2 clouds (Hetzner + AWS) | Multiple scripts |
| API Specifications | Documented | 5 APIs | Tech spec epic-002 |
| Configuration Mgmt | Partial | Cloud-init only | cloud-init/ |
| Testing Framework | Planned | 0 implementations | Story 2.1 Task 6 |
| Docker Support | Not Implemented | 0 | To be done in Task 3 |
| API Clients | Not Implemented | 0 | To be done in Stories 2.3-2.6 |
| LangGraph Integration | Not Implemented | 0 | Story 2.5 |

---

## CONCLUSION

The AI CEO project has **excellent planning and specification** for GPU/vLLM infrastructure but is at the **pre-implementation stage** for the actual model serving code. All requirements are clearly documented in Story 2.1 and supporting technical specifications, ready for development.

The foundation is solid:
- ✅ Hetzner Cloud deployment scripts working
- ✅ Cloud-init customization implemented
- ✅ AI CEO OS packaging complete (Stories 1.1-1.6)
- ✅ API specifications defined
- ⏳ GPU provisioning and vLLM installation (Story 2.1) - Ready to implement
- ⏳ Vision pipeline clients and orchestration - Planned in subsequent stories

**Next Step:** Begin Story 2.1 implementation with the clearly defined 8 tasks and 72 subtasks.

