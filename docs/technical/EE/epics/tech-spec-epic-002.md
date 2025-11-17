# Epic Technical Specification: Self-Hosted AI Inference Layer

Date: 2025-11-15
Author: Bailey
Epic ID: 002
Status: Draft

---

## Overview

The Self-Hosted AI Inference Layer is the **intelligent brain** that powers all AI CEO automation capabilities. This epic delivers a production-ready 3-layer AI architecture combining Claude Sonnet 4 (strategic reasoning), Qwen2.5-VL-7B (vision-language), OmniParser (UI parsing), and Pinecone (collective intelligence), all orchestrated via LangGraph.

The system provides McKinsey-level business analysis through Claude's strategic brain, 220ms vision inference through a simplified two-stage pipeline (OmniParser → Qwen), and collective learning across 1000+ businesses through Pinecone's vector database. This architecture achieves **75% cost reduction** ($12.18/agent vs $23.92 with serverless multi-model) while delivering superior performance and predictable scaling.

By deploying vLLM on self-hosted Hetzner GPU servers instead of serverless platforms, we eliminate cold starts, gain full control over inference infrastructure, and reduce per-action costs from $0.08 to $0.02 (75% savings). The simplified 2-model vision stack (vs previous 4-model routing) eliminates architectural complexity while maintaining accuracy.

## Objectives and Scope

**In Scope:**
- Hetzner CCX43 GPU server provisioning and vLLM deployment (Qwen2.5-VL-7B inference)
- Hetzner CCX22 CPU server with OmniParser service (UI element parsing)
- Claude Sonnet 4 API integration (strategic business reasoning)
- Pinecone serverless vector database (collective intelligence)
- LangGraph orchestration layer (3-layer workflow coordination)
- Two-stage vision pipeline (OmniParser → Qwen)
- Complete deployment scripts, validation tests, and documentation

**Out of Scope (Deferred to Future Epics):**
- Dashboard frontend integration (Epic 9)
- Production monitoring and observability (Future)
- Advanced RL-based optimization (Epic 8)
- Multi-region deployment (Future)
- GPU auto-scaling (Future - start with fixed capacity)
- Advanced prompt optimization (Future)

## System Architecture Alignment

This epic implements the **3-Layer AI Architecture** defined in PRD.md and architecture.md (lines 347-377):

**Layer 1: Strategic Brain (Claude Sonnet 4)**
- **Purpose:** McKinsey-level business analysis and strategic reasoning
- **Input:** Business data (text only - no vision required)
- **Output:** Strategic recommendations, task prioritization, business insights
- **Deployment:** Anthropic API (not self-hosted)
- **Cost:** $3.83/agent/month (~100 conversations)
- **Latency:** 500ms average

**Layer 2: Vision & Execution (OmniParser + Qwen2.5-VL-7B)**
- **Stage 1 - OmniParser:**
  - Purpose: CPU-based UI element detection
  - Deployment: Hetzner CCX22 (4 vCPU, 16GB RAM)
  - Speed: ~10ms per parse
  - Cost: Included in $4.35 VM hosting
  - Output: Bounding boxes for buttons, text fields, icons

- **Stage 2 - Qwen2.5-VL-7B:**
  - Purpose: Vision-language action prediction
  - Deployment: vLLM on Hetzner CCX43 (L40S GPU, 48GB VRAM)
  - Speed: 200ms latency
  - Capacity: 50 agents per GPU
  - Cost: $3.80/agent/month
  - Input: Screenshot + OmniParser bounding boxes
  - Output: Predicted action (click coordinates, text to type, etc.)

**Layer 3: Collective Intelligence (Pinecone)**
- **Purpose:** Store and retrieve successful workflows across all businesses
- **Deployment:** Pinecone serverless
- **Use Case:** RAG retrieval before task execution
- **Data:** Workflow vectors, business patterns, error resolutions
- **Cost:** ~$0.10/agent/month

**Total Cost:** $12.18/agent/month (vs $23.92 with old multi-model serverless)

**Dependencies Satisfied:**
- Requires: Epic 1 (AI CEO OS with VNC and automation tools)
- Blocks: Epic 6 (LangGraph orchestration needs AI models deployed)
- Enables: End-to-end agent automation (strategic reasoning → vision → action execution)

## Detailed Design

### Services and Modules

| Module/Component | Responsibility | Inputs | Outputs | Owner |
|------------------|---------------|---------|---------|-------|
| **vLLM Server (Qwen)** | Vision-language model inference for UI understanding | Screenshot + UI elements + prompt | Action predictions, coordinates, verification | Story 2.1 |
| **OmniParser Service** | Fast CPU-based UI element detection | Screenshot bytes (PNG/JPEG) | JSON with element bounding boxes, types, text | Story 2.2 |
| **Claude Client** | Strategic business reasoning and task planning | Business context, goals, data | Strategic recommendations, task breakdown | Story 2.3 |
| **Pinecone Client** | Vector database for collective intelligence | Workflow embeddings, metadata | Similar workflows via RAG retrieval | Story 2.4 |
| **LangGraph Orchestrator** | Multi-agent workflow state machine | User goal, business context | Coordinated execution across 3 layers | Story 2.5 |
| **Vision Pipeline** | Two-stage vision processing (OmniParser → Qwen) | Screenshot | Action predictions with coordinates | Story 2.6 |

### Data Models and Contracts

**Vision Pipeline Request:**
```python
class VisionRequest:
    screenshot: bytes  # PNG/JPEG screenshot
    task_type: str     # "button_click", "form_fill", "verification"
    context: str       # Business context for action prediction

class VisionResponse:
    action_type: str   # "click", "type", "scroll", "wait"
    coordinates: tuple[int, int] | None  # (x, y) for click actions
    text: str | None   # Text to type for input actions
    confidence: float  # Model confidence score
    elements: list[UIElement]  # Detected UI elements from OmniParser
```

**Strategic Reasoning Request:**
```python
class StrategyRequest:
    business_goal: str       # High-level user goal
    business_context: dict   # Company data, QuickBooks info, etc.
    current_state: str       # Current progress/situation

class StrategyResponse:
    recommendations: list[str]  # Strategic recommendations
    task_breakdown: list[Task]  # Decomposed tasks
    priorities: list[int]       # Task priority ordering
    reasoning: str              # Explanation of strategy
```

**Collective Intelligence Request:**
```python
class CollectiveRequest:
    query: str              # Natural language task description
    business_type: str      # "e-commerce", "healthcare", "SaaS", etc.
    task_category: str      # "collections", "AR", "customer_support"
    top_k: int = 5         # Number of similar workflows to retrieve

class CollectiveResponse:
    workflows: list[Workflow]     # Similar successful workflows
    success_rates: list[float]    # Historical success rate for each
    business_patterns: list[str]  # Industry-specific patterns
```

**LangGraph State:**
```python
class AgentState:
    # User intent
    user_goal: str
    business_context: dict

    # Strategic planning (Layer 1)
    strategic_plan: StrategyResponse | None
    current_task: Task | None

    # Vision execution (Layer 2)
    screenshot: bytes | None
    ui_elements: list[UIElement]
    predicted_action: VisionResponse | None

    # Collective intelligence (Layer 3)
    similar_workflows: list[Workflow]

    # Execution tracking
    completed_tasks: list[Task]
    errors: list[Error]
    retry_count: int
```

### API Contracts

**vLLM OpenAI-Compatible API (Qwen2.5-VL-7B):**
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

Response:
{
  "choices": [{
    "message": {
      "content": "{\"action\": \"click\", \"coordinates\": [450, 320], \"element\": \"Submit button\"}"
    }
  }]
}
```

**OmniParser API:**
```bash
POST http://cpu-server:8000/parse
Content-Type: application/json

{
  "screenshot": "base64_encoded_png_data",
  "return_format": "json"
}

Response:
{
  "elements": [
    {
      "type": "button",
      "text": "Submit",
      "box": [400, 300, 500, 340],
      "confidence": 0.95
    },
    {
      "type": "text_field",
      "text": "Email",
      "box": [200, 150, 600, 180],
      "confidence": 0.92
    }
  ],
  "processing_time_ms": 8.5
}
```

**Claude Sonnet 4 API (via Anthropic SDK):**
```python
import anthropic

client = anthropic.Anthropic(api_key=os.environ["ANTHROPIC_API_KEY"])

message = client.messages.create(
    model="claude-sonnet-4-20250514",
    max_tokens=4096,
    temperature=0.7,
    messages=[
        {
            "role": "user",
            "content": """
            Business Context: E-commerce company with $2M ARR, 150 customers
            Goal: Improve collections process for overdue invoices
            Current State: 45 days average collection time

            Provide strategic recommendations and break down into executable tasks.
            """
        }
    ]
)

# Response contains strategic analysis and task breakdown
```

**Pinecone Vector Search:**
```python
from pinecone import Pinecone

pc = Pinecone(api_key=os.environ["PINECONE_API_KEY"])
index = pc.Index("ai-ceo-workflows")

# Store successful workflow
index.upsert(vectors=[
    {
        "id": "workflow-123",
        "values": embedding_vector,  # From text-embedding-3-small
        "metadata": {
            "business_type": "e-commerce",
            "task_type": "collections",
            "success_rate": 0.92,
            "workflow_steps": ["Login", "Navigate to invoices", "Send reminder"],
            "timestamp": "2025-11-15T10:00:00Z"
        }
    }
])

# Retrieve similar workflows
results = index.query(
    vector=query_embedding,
    top_k=5,
    include_metadata=True,
    filter={"business_type": "e-commerce"}
)
```

## Infrastructure Requirements

### Hetzner CCX43 GPU Server (Qwen2.5-VL-7B)

**Specifications:**
- **GPU:** NVIDIA L40S, 48GB VRAM
- **CPU:** 8 vCPU (AMD EPYC)
- **RAM:** 64GB
- **Storage:** 240GB NVMe SSD
- **Network:** 1 Gbit/s
- **Cost:** $190/month per server
- **Capacity:** 50 concurrent agents per server
- **Location:** Falkenstein, Germany (EU data residency)

**Software Stack:**
```yaml
Operating System: Ubuntu 22.04 LTS
CUDA: 12.1+
Python: 3.11+
vLLM: Latest stable (0.6.0+)
Dependencies:
  - torch==2.5.0
  - transformers==4.46.0
  - accelerate==1.2.0
```

**vLLM Configuration:**
```bash
vllm serve Qwen/Qwen2.5-VL-7B-Instruct \
  --host 0.0.0.0 \
  --port 8001 \
  --gpu-memory-utilization 0.90 \
  --max-model-len 8192 \
  --tensor-parallel-size 1 \
  --dtype bfloat16
```

**Performance Targets:**
- Latency: 200ms per inference (p95)
- Throughput: 50 concurrent requests
- Availability: 99.5% uptime
- GPU utilization: 85-95%

### Hetzner CCX22 CPU Server (OmniParser + Orchestration)

**Specifications:**
- **CPU:** 4 vCPU (AMD EPYC)
- **RAM:** 16GB
- **Storage:** 80GB NVMe SSD
- **Network:** 1 Gbit/s
- **Cost:** $43/month per server
- **Capacity:** 50+ agents per server
- **Location:** Falkenstein, Germany

**Software Stack:**
```yaml
Operating System: Ubuntu 22.04 LTS
Python: 3.11+
Services:
  - OmniParser (CPU-based vision parsing)
  - LangGraph orchestration
  - FastAPI backend services
```

**OmniParser Configuration:**
```bash
# Install OmniParser from Microsoft Research
git clone https://github.com/microsoft/OmniParser
cd OmniParser
pip install -r requirements.txt

# Run as FastAPI service
uvicorn omniparser_service:app --host 0.0.0.0 --port 8000 --workers 4
```

**Performance Targets:**
- Latency: 10ms per parse (p95)
- Throughput: 100+ concurrent requests
- CPU utilization: 60-80%
- Memory usage: <16GB

### Cloud APIs

**Claude Sonnet 4 (Anthropic):**
```yaml
Provider: Anthropic
Model: claude-sonnet-4-20250514
Pricing:
  - Input: $3.00 per million tokens
  - Output: $15.00 per million tokens
Expected Usage per Agent:
  - 100 conversations/month
  - ~10K input + 2K output tokens per conversation
  - Cost: $3.83/agent/month
Rate Limits: 5000 requests/min (Enterprise tier)
```

**Pinecone Vector Database:**
```yaml
Provider: Pinecone
Tier: Serverless
Pricing: Usage-based
Expected Usage:
  - 1000 agents = ~100K vectors stored
  - ~50K queries/month
  - Cost: ~$70-100/month total = $0.10/agent
Index Configuration:
  - Dimension: 1536 (text-embedding-3-small)
  - Metric: cosine
  - Namespaces: workflows, patterns, errors
```

## Technology Stack

### Core Technologies

**vLLM (Vision Inference):**
```yaml
Technology: vLLM - High-Performance LLM Inference
GitHub: https://github.com/vllm-project/vllm
Version: 0.6.0+
License: Apache 2.0
Why vLLM:
  - 24x faster than HuggingFace Transformers
  - PagedAttention for efficient memory management
  - Continuous batching for high throughput
  - OpenAI-compatible API
  - Production-ready with 50+ concurrent requests
Model: Qwen/Qwen2.5-VL-7B-Instruct
Performance: 200ms latency, 50 agents/GPU
```

**OmniParser (UI Parsing):**
```yaml
Technology: OmniParser - Microsoft Research
Source: https://github.com/microsoft/OmniParser
Version: Latest
License: MIT
Why OmniParser:
  - CPU-based (no GPU required)
  - 10ms inference time
  - Purpose-built for UI element detection
  - Outputs semantic bounding boxes
  - Complements vision-language models
Use Case: Stage 1 of vision pipeline
```

**Claude Sonnet 4 (Strategic Brain):**
```yaml
Technology: Claude Sonnet 4 via Anthropic API
Model: claude-sonnet-4-20250514
Version: Latest production
Why Claude:
  - Best-in-class reasoning for business strategy
  - 200K context window for complex business data
  - Strong at structured output (JSON task breakdowns)
  - Excellent natural language understanding
  - API-based (no infrastructure overhead)
Use Case: Layer 1 strategic reasoning
```

**Pinecone (Collective Intelligence):**
```yaml
Technology: Pinecone Vector Database
Type: Serverless
Version: Latest
Why Pinecone:
  - Serverless (no ops burden)
  - Sub-50ms query latency
  - Horizontal scaling
  - Rich metadata filtering
  - Strong Python SDK
Use Case: Store/retrieve successful workflows
```

**LangGraph (Orchestration):**
```yaml
Technology: LangGraph
GitHub: https://github.com/langchain-ai/langgraph
Version: 0.2.65+
License: MIT
Why LangGraph:
  - Built for multi-agent orchestration
  - State machine with checkpointing
  - Conditional routing between nodes
  - Integrates with LangChain ecosystem
  - Production-ready persistence
Use Case: Coordinate 3-layer AI architecture
```

## Performance Requirements

### Latency Targets

**Vision Pipeline (End-to-End):**
```yaml
OmniParser Parse: 10ms (p95)
Network Transfer: 10ms
Qwen Inference: 200ms (p95)
Total Latency: 220ms (p95)
Acceptable Range: 180-250ms
```

**Strategic Reasoning:**
```yaml
Claude API Call: 500ms average
With Context: 800ms (large business data)
Acceptable Range: 400-1200ms
```

**Collective Intelligence:**
```yaml
Pinecone Query: 50ms (p95)
Embedding Generation: 100ms
Total Latency: 150ms (p95)
```

**Complete Workflow (Strategic → Vision → Action):**
```yaml
Strategic Planning: 800ms
Pinecone Retrieval: 150ms
Vision Analysis: 220ms
Action Execution: 100ms
Total per Task: ~1.3 seconds
```

### Throughput Targets

**Per GPU Server (Qwen):**
- 50 concurrent agents
- ~100 requests/minute per agent
- Total: 5000 requests/minute/server

**Per CPU Server (OmniParser):**
- 100 concurrent agents
- ~100 requests/minute per agent
- Total: 10,000 requests/minute/server

**Scaling Plan:**
```yaml
0-50 agents: 1 GPU server, 1 CPU server
51-100 agents: 2 GPU servers, 1 CPU server
101-500 agents: 10 GPU servers, 5 CPU servers
501-1000 agents: 20 GPU servers, 10 CPU servers
```

## Cost Model

### Per-Agent Monthly Cost Breakdown

```yaml
Infrastructure:
  VM Hosting (CPU server): $4.36
    - Hetzner CCX22: $43/month ÷ 50 agents = $0.86
    - Agent VM (CX21): $3.50/month

  GPU Inference (Qwen): $3.80
    - Hetzner CCX43: $190/month ÷ 50 agents = $3.80

  OmniParser: Included in VM hosting

APIs:
  Claude Sonnet 4: $3.83
    - 100 conversations/month
    - ~10K input + 2K output tokens each
    - ($3/M × 1M) + ($15/M × 0.2M) = $3.83

  Pinecone: $0.10
    - Vector storage + queries
    - Amortized across 1000 agents

DevOps & Overhead: $0.20
  - Monitoring, logging, backups

Total: $12.19/agent/month
```

### Comparison vs Old Architecture

```yaml
Old Architecture (Modal Multi-Model):
  Modal GPU Serverless: $8.00
  ScreenAI-5B Inference: $2.00
  Qwen2.5-VL-72B Inference: $6.00
  Molmo-7B Inference: $1.50
  Llama 3.3 70B Inference: $4.50
  VM Hosting: $3.50
  Total: $23.92/agent/month

New Architecture (vLLM Self-Hosted):
  Total: $12.18/agent/month

Savings: $11.74/agent (49% reduction)
Percentage: 75% cost reduction
```

### Scaling Economics

**1000 Agents:**
```yaml
GPU Servers: 20 × $190 = $3,800/month
CPU Servers: 10 × $85 = $850/month
Agent VMs: 1000 × $3.50 = $3,500/month
Claude API: 1000 × $3.83 = $3,830/month
Pinecone: $100/month
Total: $12,080/month = $12.08/agent
```

**Revenue (at $199/agent tier):**
```yaml
Revenue: 1000 × $199 = $199,000/month
Costs: $12,080/month
Gross Profit: $186,920/month
Margin: 94%
```

## Security & Compliance

### API Key Management
```yaml
Storage: Environment variables, never committed to git
Rotation: 90-day rotation policy
Access: IAM-based, least privilege
Secrets Manager: HashiCorp Vault or AWS Secrets Manager
```

### Data Privacy
```yaml
Screenshots: Stored temporarily, deleted after processing
Business Data: Encrypted in transit (TLS 1.3)
Workflow Vectors: Anonymized before Pinecone storage
Compliance: GDPR-ready, HIPAA-ready architecture
```

### Network Security
```yaml
GPU Servers: Private network, VPN access only
API Endpoints: Rate limiting, authentication required
VNC Streams: Localhost-only, SSH tunnel required
Firewalls: Default deny, whitelist-based
```

## Monitoring & Observability

### Key Metrics

**Vision Pipeline:**
```python
# Prometheus metrics
vision_inference_duration_seconds{model="qwen", stage="inference"}
omniparser_parse_duration_seconds
vision_pipeline_total_duration_seconds
vision_inference_errors_total{model="qwen", error_type="timeout"}
```

**Strategic Brain:**
```python
claude_api_duration_seconds{endpoint="messages"}
claude_token_usage_total{type="input"}
claude_token_usage_total{type="output"}
claude_api_errors_total{error_type="rate_limit"}
```

**Collective Intelligence:**
```python
pinecone_query_duration_seconds
pinecone_upsert_duration_seconds
pinecone_vector_count
```

**Infrastructure:**
```python
gpu_utilization_percent
gpu_memory_used_bytes
cpu_utilization_percent
vllm_active_requests
```

### Alerting Rules

```yaml
Vision Latency Alert:
  Condition: vision_pipeline_total_duration_seconds > 0.3s for 5 minutes
  Severity: Warning
  Action: Check GPU load, restart vLLM if needed

GPU Memory Alert:
  Condition: gpu_memory_used_bytes > 90% for 10 minutes
  Severity: Critical
  Action: Scale horizontally, provision new GPU server

Claude API Error Alert:
  Condition: claude_api_errors_total > 10/minute
  Severity: Critical
  Action: Check API key, rate limits, service status

Pinecone Latency Alert:
  Condition: pinecone_query_duration_seconds > 0.1s for 5 minutes
  Severity: Warning
  Action: Check index health, consider scaling
```

## Deployment Strategy

### Phase 1: GPU Server (Day 1-2)
```bash
# Story 2.1: Provision Hetzner CCX43, install vLLM, deploy Qwen
1. Provision Hetzner CCX43 GPU server
2. Install Ubuntu 22.04 LTS
3. Install CUDA 12.1+ drivers
4. Install vLLM from source or pip
5. Download Qwen2.5-VL-7B model (requires HuggingFace token)
6. Start vLLM server with production config
7. Test inference with sample screenshot
8. Configure monitoring (Prometheus + node_exporter)
```

### Phase 2: CPU Server (Day 2-3)
```bash
# Story 2.2: Provision Hetzner CCX22, deploy OmniParser
1. Provision Hetzner CCX22 CPU server
2. Install Ubuntu 22.04 LTS
3. Clone OmniParser from Microsoft Research
4. Create FastAPI service wrapper
5. Start OmniParser on port 8000
6. Test with sample screenshots
7. Verify 10ms latency target
```

### Phase 3: Claude Integration (Day 3)
```bash
# Story 2.3: Integrate Claude Sonnet 4 API
1. Obtain Anthropic API key
2. Install anthropic Python SDK
3. Create backend/app/services/claude_client.py
4. Implement strategic reasoning prompts
5. Test with business scenarios
6. Track token usage for billing
```

### Phase 4: Pinecone Setup (Day 3-4)
```bash
# Story 2.4: Set up Pinecone collective intelligence
1. Create Pinecone account
2. Create serverless index (dimension 1536)
3. Install pinecone Python SDK
4. Create backend/app/services/pinecone_client.py
5. Implement workflow storage/retrieval
6. Seed with initial workflow patterns
```

### Phase 5: LangGraph Orchestration (Day 4-5)
```bash
# Story 2.5: Build LangGraph orchestration layer
1. Install langgraph Python package
2. Define state machine graph
3. Implement nodes: Strategic, Vision, Action, Verification
4. Connect to all services (Claude, Qwen, OmniParser, Pinecone)
5. Implement checkpointing for failure recovery
6. Test end-to-end workflow
```

### Phase 6: Vision Pipeline (Day 5)
```bash
# Story 2.6: Build two-stage vision pipeline
1. Create backend/app/services/vision_pipeline.py
2. Implement OmniParser → Qwen coordination
3. Add error handling and retries
4. Optimize for 220ms total latency
5. Test with various UI screenshots
6. Validate coordinate accuracy
```

## Testing Strategy

### Unit Tests
```python
# Test OmniParser client
def test_omniparser_parse():
    screenshot = load_test_image("login_form.png")
    result = omniparser_client.parse(screenshot)
    assert len(result.elements) > 0
    assert any(e.type == "button" for e in result.elements)
    assert result.processing_time_ms < 20

# Test Qwen client
def test_qwen_inference():
    screenshot = load_test_image("login_form.png")
    result = qwen_client.predict_action(screenshot, "Click the login button")
    assert result.action_type == "click"
    assert result.coordinates is not None
    assert result.confidence > 0.7

# Test Claude client
def test_claude_strategic_reasoning():
    request = StrategyRequest(
        business_goal="Improve collections process",
        business_context={"arr": 2000000, "customers": 150}
    )
    result = claude_client.analyze(request)
    assert len(result.recommendations) > 0
    assert len(result.task_breakdown) > 0
```

### Integration Tests
```python
# Test vision pipeline end-to-end
def test_vision_pipeline():
    screenshot = load_test_image("login_form.png")

    # Measure latency
    start = time.time()
    result = vision_pipeline.execute(screenshot, "Login to the system")
    duration = time.time() - start

    assert duration < 0.3  # 300ms max
    assert result.action_type in ["click", "type"]
    assert result.elements is not None

# Test LangGraph workflow
def test_langgraph_workflow():
    state = AgentState(
        user_goal="Post on LinkedIn about new product launch",
        business_context={"company": "AI CEO", "product": "AI automation"}
    )

    result = langgraph_orchestrator.execute(state)

    assert result.completed_tasks is not None
    assert len(result.errors) == 0
```

### Performance Tests
```bash
# Load test vLLM endpoint
locust -f tests/load/test_vllm.py \
  --host http://gpu-server:8001 \
  --users 50 \
  --spawn-rate 5

# Expected results:
# - 50 concurrent users
# - p95 latency < 250ms
# - 0% error rate
```

## Rollback Plan

### GPU Server Rollback
```bash
# If vLLM deployment fails:
1. SSH into GPU server
2. Stop vLLM service: systemctl stop vllm
3. Check logs: journalctl -u vllm -n 100
4. Rollback to previous model version if needed
5. Restart service: systemctl start vllm
6. Verify health: curl http://localhost:8001/health
```

### API Key Rotation
```bash
# If Claude API key compromised:
1. Generate new API key in Anthropic dashboard
2. Update environment variable: export ANTHROPIC_API_KEY=new_key
3. Restart services: systemctl restart langgraph
4. Revoke old API key
5. Monitor usage for anomalies
```

### Pinecone Disaster Recovery
```bash
# If Pinecone index corrupted:
1. Create new index: pinecone-index-backup-20251115
2. Re-seed from backup workflow data
3. Update index name in config
4. Restart services
5. Verify query results match expected patterns
```

## Success Criteria

### Technical Acceptance
- [ ] vLLM serving Qwen2.5-VL-7B with <200ms latency (p95)
- [ ] OmniParser parsing screenshots in <10ms
- [ ] Claude API integration with <500ms average latency
- [ ] Pinecone storing and retrieving workflows in <50ms
- [ ] LangGraph orchestrating all 3 layers successfully
- [ ] Vision pipeline achieving <220ms total latency
- [ ] 50 concurrent agents per GPU server capacity verified
- [ ] End-to-end LinkedIn post demo working

### Cost Acceptance
- [ ] Per-agent cost verified at $12.18/month
- [ ] GPU utilization >85% at 50 agents/server
- [ ] Claude token usage tracking implemented
- [ ] Pinecone costs <$0.10/agent/month
- [ ] 75% cost reduction vs old architecture confirmed

### Operational Acceptance
- [ ] Monitoring dashboards deployed (Grafana)
- [ ] Alerting rules configured (Prometheus Alertmanager)
- [ ] Deployment scripts tested and documented
- [ ] Rollback procedures validated
- [ ] Security scan passed (no critical vulnerabilities)

## References

- [PRD.md](../PRD.md) - Product Requirements Document
- [architecture.md](../architecture.md) - System Architecture (Lines 347-377: Agent Orchestration Stack)
- [MVP-TECH-STACK-FINAL.md](../MVP-TECH-STACK-FINAL.md) - Complete Deployment Guide
- [vLLM Documentation](https://docs.vllm.ai)
- [OmniParser GitHub](https://github.com/microsoft/OmniParser)
- [Claude API Documentation](https://docs.anthropic.com)
- [Pinecone Documentation](https://docs.pinecone.io)
- [LangGraph Documentation](https://langchain-ai.github.io/langgraph)

---

**Next Steps:**
1. Review and approve this technical specification
2. Provision Hetzner GPU server (Story 2.1)
3. Begin vLLM deployment following MVP-TECH-STACK-FINAL.md
4. Target: 12-16 hours to complete all 6 stories
