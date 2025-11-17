# AI CEO - GPU/vLLM Codebase Inventory

**Generated:** 2025-11-15  
**Search Scope:** Full `/Users/bp/AI CEO` project  
**Status:** Pre-implementation (specifications complete, code not yet written)

---

## INVENTORY BY CATEGORY

### 1. GPU/vLLM Implementation Code
| File | Type | Status | Function |
|------|------|--------|----------|
| *(none)* | *.py* | NOT FOUND | vLLM server implementation |
| *(none)* | *.py* | NOT FOUND | GPU initialization |
| *(none)* | *.py* | NOT FOUND | Model loading utilities |
| *(none)* | *.py* | NOT FOUND | Inference client |

**Total:** 0 files | Status: **PRE-IMPLEMENTATION**

---

### 2. Specifications & Planning Documents
| File | Type | Status | Lines | Purpose |
|------|------|--------|-------|---------|
| `docs/technical/EE/stories/2-1-provision-hetzner-gpu-server-and-install-vllm.md` | Markdown | Drafted | 280+ | Complete story with 8 tasks, 72 subtasks |
| `docs/technical/EE/stories/2-1-provision-hetzner-gpu-server-and-install-vllm.context.xml` | XML | Generated | 150+ | Story context and artifact references |
| `docs/technical/EE/epics/tech-spec-epic-002.md` | Markdown | Draft | 900+ | Infrastructure specs, API contracts, cost model |
| `docs/technical/EE/architecture.md` | Markdown | Draft | 1000+ | Architecture decisions, vision pipeline design |
| `docs/technical/EE/TECH_STACK.md` | Markdown | Published | 800+ | Tech stack overview, automation paths |
| `docs/technical/EE/PRD.md` | Markdown | Published | 1000+ | Product requirements, business model |
| `docs/technical/EE/MVP-TECH-STACK-FINAL.md` | Markdown | Published | 600+ | Final tech stack decisions |
| `docs/technical/EE/epics.md` | Markdown | Published | 500+ | Epic overview and dependencies |

**Total:** 8 files | Status: **COMPREHENSIVE SPECIFICATIONS**

---

### 3. Server Provisioning & Deployment Scripts
| File | Type | Status | Purpose |
|------|------|--------|---------|
| `ai-ceo-os/build/deploy-from-hetzner-snapshot.sh` | Bash | Working | Deploy VMs from Hetzner snapshots |
| `ai-ceo-os/build/build-hetzner-snapshot.sh` | Bash | Working | Build Hetzner snapshots from ai-ceo-os |
| `ai-ceo-os/build/deploy-from-aws-ami.py` | Python | Working | Deploy VMs from AWS AMI |
| `ai-ceo-os/build/build-aws-ami.py` | Python | Working | Build AWS AMI from EC2 instance |

**Total:** 4 files | Status: **IMPLEMENTED FOR VM DEPLOYMENT**

---

### 4. Cloud-Init & VM Customization
| File | Type | Status | Purpose |
|------|------|--------|---------|
| `ai-ceo-os/cloud-init/user-data.template.yaml` | YAML | Working | Tenant-specific cloud-init template |
| `ai-ceo-os/cloud-init/generate-user-data.py` | Python | Working | Generate tenant user-data from template |
| `ai-ceo-os/cloud-init/README.md` | Markdown | Published | Cloud-init documentation |

**Total:** 3 files | Status: **IMPLEMENTED FOR MULTI-CLOUD**

---

### 5. Infrastructure & AI CEO OS Foundation
| Directory | Type | Status | Stories | Purpose |
|-----------|------|--------|---------|---------|
| `ai-ceo-os/base/` | Scripts | Complete | 1.1 | Minimal Ubuntu 22.04 base |
| `ai-ceo-os/wayland/` | Scripts | Complete | 1.2 | KWin + Wayland stack |
| `ai-ceo-os/automation/` | Scripts | Complete | 1.3 | ydotool, grim, slurp, wl-clipboard |
| `ai-ceo-os/vnc/` | Scripts | Complete | 1.4 | wayvnc VNC server |
| `ai-ceo-os/flatpak/` | Scripts | Complete | 1.5 | Flatpak + Flathub apps |
| `ai-ceo-os/build/` | Scripts | Complete | 1.6 | Image packaging (snapshots + AMI) |

**Total:** 6 Stories implemented | Status: **COMPLETE FOUNDATION**

---

### 6. API Clients & Integration Code
| Component | Type | Status | Purpose |
|-----------|------|--------|---------|
| vLLM HTTP Client | *.py* | NOT FOUND | Call vLLM inference API |
| OmniParser Client | *.py* | NOT FOUND | Call OmniParser UI parsing |
| Claude Integration | *.py* | NOT FOUND | Call Claude Sonnet 4 API |
| Pinecone Integration | *.py* | NOT FOUND | Vector database integration |
| LangGraph Orchestration | *.py* | NOT FOUND | Workflow coordination |

**Total:** 0 files | Status: **PLANNED (NOT YET IMPLEMENTED)**

---

### 7. Configuration & Environment
| File | Type | Status | Purpose |
|------|------|--------|---------|
| *(none)* | .env* | NOT FOUND | Environment configuration |
| *(none)* | .yaml* | NOT FOUND | Service configuration (besides cloud-init) |
| *(none)* | docker-compose* | NOT FOUND | Docker orchestration |
| *(none)* | Dockerfile* | NOT FOUND | vLLM container definition |

**Total:** 0 files | Status: **TO BE IMPLEMENTED IN STORY 2.1**

---

### 8. Testing & Validation
| File | Type | Status | Purpose |
|------|------|--------|---------|
| `ai-ceo-os/build/validate-build-scripts.sh` | Bash | Working | Validates ai-ceo-os build scripts |
| *(none)* | test*.py | NOT FOUND | vLLM integration tests |
| *(none)* | test*.sh | NOT FOUND | Performance/load tests |

**Total:** 1 working file | Status: **PARTIAL - NEED VLLM TESTS**

---

## CRITICAL PATHS

### Dependency Graph
```
Epic 1 (AI CEO OS)               [COMPLETE ✓]
        └── Stories 1.1-1.6
            └── VM provisioning scripts
                └── cloud-init customization
                
Epic 2 (Self-Hosted Inference)   [IN PLANNING]
        └── Story 2.1: GPU Provisioning [DRAFTED - READY TO IMPLEMENT]
            └── Task 1-8 (72 subtasks)
                └── Story 2.2: OmniParser
                └── Story 2.3: Claude Integration
                └── Story 2.4: Pinecone
                └── Story 2.5-2.6: Vision Pipeline Orchestration

Backend/Frontend                 [DEPENDS ON EPIC 2]
```

### What's Blocking What
- **Story 2.1 blocks:** Stories 2.2-2.6, all agent orchestration, end-to-end automation
- **No blockers for 2.1:** Epic 1 complete, Hetzner API available

---

## FILE SUMMARY TABLE

| Category | Implemented | Planned | Total | % Complete |
|----------|-------------|---------|-------|------------|
| GPU/vLLM Code | 0 | 1 | 1 | 0% |
| Specifications | 8 | 0 | 8 | 100% |
| Deployment Scripts | 4 | 0 | 4 | 100% |
| Cloud-Init | 3 | 0 | 3 | 100% |
| AI CEO OS (Epics 1) | 6 | 0 | 6 | 100% |
| API Clients | 0 | 5 | 5 | 0% |
| Configuration | 0 | 3 | 3 | 0% |
| Testing | 1 | 3 | 4 | 25% |
| **TOTAL** | **22** | **12** | **34** | **65%** |

---

## KEY SPECIFICATIONS TO IMPLEMENT

### 1. vLLM Server Code (Priority 1)
**Files to create:**
- `/services/vllm_server.py` - Main vLLM FastAPI wrapper
- `/services/model_loader.py` - Qwen2.5-VL-7B loading
- `/config/vllm_config.yaml` - Configuration management
- `/tests/test_vllm_inference.py` - Integration tests

**Referenced in:** Story 2.1 Tasks 4-6

### 2. API Clients (Priority 2)
**Files to create:**
- `/clients/vllm_client.py` - HTTP client for vLLM
- `/clients/omniparser_client.py` - OmniParser integration
- `/clients/claude_client.py` - Claude Sonnet 4 wrapper
- `/clients/pinecone_client.py` - Vector database client

**Referenced in:** Story 2.5-2.6, PRD

### 3. Docker Infrastructure (Priority 2)
**Files to create:**
- `/docker/Dockerfile.vllm` - vLLM container
- `/docker/docker-compose.yml` - Multi-service orchestration
- `/scripts/start_vllm_docker.sh` - Container startup helper

**Referenced in:** Story 2.1 Task 3

### 4. Testing Suite (Priority 3)
**Files to create:**
- `/tests/test_vllm_performance.py` - Latency/throughput benchmarks
- `/tests/test_vision_pipeline.py` - End-to-end vision tests
- `/scripts/load_test_vllm.py` - Concurrent load testing

**Referenced in:** Story 2.1 Task 6

---

## REQUIRED CREDENTIALS & SECRETS

| Service | Variable | Status | Used In |
|---------|----------|--------|---------|
| Hetzner Cloud | `HETZNER_API_TOKEN` | Required | Deploy scripts |
| AWS | `AWS_ACCESS_KEY_ID` | Optional | AWS deployment |
| AWS | `AWS_SECRET_ACCESS_KEY` | Optional | AWS deployment |
| SSH Key | `SSH_KEY_PATH` | Required | VM access |
| Claude | `ANTHROPIC_API_KEY` | Required | Story 2.3 |
| Pinecone | `PINECONE_API_KEY` | Required | Story 2.4 |

---

## NEXT IMPLEMENTATION STEPS

### Phase 1: GPU Server Provisioning (Story 2.1)
1. Create Hetzner CCX43 instance
2. Install CUDA 12.1+ drivers
3. Install Docker + nvidia-docker
4. Install vLLM 0.6.0
5. Deploy Qwen2.5-VL-7B model
6. Configure vLLM systemd service
7. Test API endpoint (<200ms latency)
8. Document deployment

**Duration:** 1-2 days
**Blockers:** None
**Unblocks:** Stories 2.2-2.6

### Phase 2: Vision Pipeline Integration (Story 2.5-2.6)
1. Create vLLM client library
2. Create OmniParser client library
3. Implement vision pipeline orchestration
4. Add LangGraph workflow definitions
5. Integrate with Claude brain

**Duration:** 3-5 days
**Blockers:** Story 2.1 complete
**Unblocks:** End-to-end agent automation

### Phase 3: Backend Integration
1. Connect FastAPI backend to vLLM
2. Add vision inference endpoints
3. Implement request queueing/batching
4. Add performance monitoring

**Duration:** 2-3 days
**Blockers:** Phase 2 complete

---

## REFERENCES & LINKS

### Key Documentation
- **Main Story:** `/docs/technical/EE/stories/2-1-provision-hetzner-gpu-server-and-install-vllm.md`
- **Tech Spec:** `/docs/technical/EE/epics/tech-spec-epic-002.md`
- **Architecture:** `/docs/technical/EE/architecture.md`

### External Documentation
- vLLM: https://docs.vllm.ai
- Qwen2.5-VL: https://huggingface.co/Qwen/Qwen2.5-VL-7B-Instruct
- Hetzner Cloud: https://docs.hetzner.cloud/
- NVIDIA CUDA: https://docs.nvidia.com/cuda/

### Model Details
- **Model:** Qwen/Qwen2.5-VL-7B-Instruct
- **Size:** 7B parameters (14GB weights)
- **Type:** Vision-language model
- **API:** OpenAI-compatible `/v1/chat/completions`

---

## SUMMARY

**The AI CEO codebase is in a PRE-IMPLEMENTATION phase with excellent planning and 0% code for GPU/vLLM services.**

What's complete:
- ✓ AI CEO OS foundation (Stories 1.1-1.6)
- ✓ VM deployment scripts (Hetzner + AWS)
- ✓ Cloud-init customization
- ✓ Comprehensive technical specifications
- ✓ API contracts defined
- ✓ Cost modeling documented

What needs implementation:
- ⏳ vLLM server deployment (Story 2.1)
- ⏳ API client libraries (Stories 2.3-2.6)
- ⏳ Vision pipeline orchestration (Stories 2.5-2.6)
- ⏳ Docker infrastructure
- ⏳ Integration tests and performance benchmarks
- ⏳ Production monitoring and observability

**Next Step:** Begin Story 2.1 implementation with the detailed 8 tasks and 72 subtasks documented.

