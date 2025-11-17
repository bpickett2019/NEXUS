# AI CEO - Next Steps Guide

## <‰ Installation Complete!

Your AI CEO technology stack is now installed and ready for development. Here's what to do next to build your Week 1 MVP.

---

## =Ë Quick Status Check

**What's Installed:**
-  FastAPI + LangGraph backend template (`ai-ceo-backend/`)
-  Python 3.11.14 virtual environment
-  Core dependencies: `mlx-lm`, `browser-use`, `stagehand`, `playwright`, `transformers`, `torch`
-  ML stack: `langchain`, `langgraph`, `huggingface-hub`
-  noVNC + websockify for VM streaming (`noVNC/`)
-  Environment configuration (`.env` file created)

**Architecture Documents:**
- =Ä [`docs/architecture.md`](docs/architecture.md) - Master architecture document (58KB)
- =Ä [`docs/architecture-decisions.md`](docs/architecture-decisions.md) - 15 detailed decisions with code (62KB)
- =Ä [`docs/architecture-tech-stack.md`](docs/architecture-tech-stack.md) - All 16 GitHub repos (27KB)

---

## =€ Step 1: Configure Environment Variables

**1.1 Edit the `.env` file:**

```bash
cd ai-ceo-backend
nano .env  # or use your preferred editor
```

**1.2 Update these REQUIRED values:**

```bash
# Database password
POSTGRES_PASSWORD=your_secure_password_here

# JWT secret (generate with: openssl rand -hex 32)
JWT_SECRET_KEY=$(openssl rand -hex 32)

# Encryption key (generate with: openssl rand -base64 32)
ENCRYPTION_KEY=$(openssl rand -base64 32)

# VNC password for VM streaming
VNC_PASSWORD=your_vnc_password

# API Key salt
API_KEY_SALT=$(openssl rand -hex 16)
```

**1.3 Get Port.io Credentials (Week 1-12 catalog):**

1. Go to https://app.getport.io/
2. Sign up or log in
3. Navigate to Settings ’ Developers ’ API Tokens
4. Create new token and copy:
   - `PORT_CLIENT_ID`
   - `PORT_CLIENT_SECRET`
5. Add them to `.env`

---

## =Ä Step 2: Initialize PostgreSQL Database

**2.1 Start Docker services:**

```bash
cd ai-ceo-backend
docker-compose up -d postgres redis
```

**2.2 Wait for PostgreSQL to be ready:**

```bash
docker-compose logs -f postgres
# Wait until you see "database system is ready to accept connections"
# Press Ctrl+C to exit logs
```

**2.3 Create database schema:**

The complete database schema is in [`docs/architecture-decisions.md`](docs/architecture-decisions.md) Section 1.2.

```bash
# Connect to PostgreSQL
docker-compose exec postgres psql -U aiceo -d aiceo

# Or copy the schema from docs/architecture-decisions.md and run:
# psql -U aiceo -d aiceo -f schema.sql
```

**2.4 Create the 15 core tables:**

Copy and run the SQL from [`docs/architecture-decisions.md:183-385`](docs/architecture-decisions.md#L183-L385):

- `tenants`
- `users`
- `agents`
- `agent_tasks`
- `business_problems`
- `rl_training_data`
- `rl_checkpoints`
- `pattern_library`
- `agent_configurations`
- `business_metrics`
- `revenue_events`
- `audit_logs`
- `encrypted_credentials`
- `agent_api_keys`
- `webhooks`

---

## =7 Step 3: Configure Port.io Blueprints

**3.1 Create 4 blueprints in Port.io:**

Use the Port.io UI or API to create these blueprints. Complete definitions are in [`docs/architecture-decisions.md:402-540`](docs/architecture-decisions.md#L402-L540).

**Blueprint 1: Tenant**
```yaml
identifier: tenant
title: Tenant
schema:
  properties:
    name: {type: string}
    tier: {type: string, enum: [starter, professional, enterprise]}
    subscription_status: {type: string}
    money_spent: {type: number}
    money_made: {type: number}
relations:
  agents: {target: agent, many: true}
```

**Blueprint 2: Agent**
```yaml
identifier: agent
title: Agent
schema:
  properties:
    agent_type: {type: string}
    status: {type: string, enum: [active, paused, failed, training]}
    platform: {type: string}
    success_rate: {type: number}
    revenue_impact: {type: number}
```

**Blueprint 3: AgentTask**
```yaml
identifier: agent_task
title: Agent Task
schema:
  properties:
    task_type: {type: string}
    status: {type: string}
    steps_completed: {type: number}
    screenshot_url: {type: string}
```

**Blueprint 4: BusinessProblem**
```yaml
identifier: business_problem
title: Business Problem
schema:
  properties:
    problem_type: {type: string}
    severity: {type: string}
    estimated_impact: {type: number}
    recommended_agent: {type: string}
```

**3.2 Set up Port.io webhook (optional for Week 1):**

See [`docs/architecture-decisions.md:592-632`](docs/architecture-decisions.md#L592-L632) for webhook configuration.

---

## > Step 4: Download AI Models Locally

**4.1 Download Florence-2 (Vision Model):**

```bash
cd ai-ceo-backend
source venv/bin/activate

python3 << 'EOF'
from transformers import AutoModelForCausalLM, AutoProcessor
import torch

print("Downloading Florence-2 model...")
model = AutoModelForCausalLM.from_pretrained(
    "microsoft/Florence-2-base",
    trust_remote_code=True
)
processor = AutoProcessor.from_pretrained(
    "microsoft/Florence-2-base",
    trust_remote_code=True
)
print(" Florence-2 downloaded successfully!")
EOF
```

**4.2 Download Llama 3.3 70B (Planning LLM):**

```bash
# Download 4-bit quantized version for M4 Max
python3 -m mlx_lm.convert --hf-path meta-llama/Llama-3.3-70B-Instruct \
    --mlx-path ~/.cache/huggingface/mlx_models/Llama-3.3-70B-Instruct-4bit \
    --quantize 4bit
```

**Expected time:** 20-30 minutes for both models (~50GB total)

---

## <× Step 5: Implement Week 1 MVP - GHL Lead Follow-Up Agent

**Epic 1 Details:** See [`docs/epics.md`](docs/epics.md) Lines 1-500

**5.1 Core Components to Build:**

### A. AI CEO Brain (Supervisor Agent)

File: `ai-ceo-backend/app/agents/ai_ceo_brain.py`

Reference: [`docs/architecture.md:726-792`](docs/architecture.md#L726-L792)

```python
# Implement the AI CEO Brain using LangGraph Supervisor pattern
# - Florence-2 for vision (screenshot analysis)
# - Llama 3.3 70B for planning/reasoning
# - LangGraph for state management
```

### B. GHL Lead Follow-Up Worker Agent

File: `ai-ceo-backend/app/agents/ghl_lead_followup.py`

```python
# Implement using:
# - Browser-Use for automation
# - LangGraph for task decomposition
# - Port.io for tracking
```

### C. Browser Automation Layer

File: `ai-ceo-backend/app/browser/browser_manager.py`

Reference: [`docs/architecture.md:828-888`](docs/architecture.md#L828-L888)

```python
# Implement Browser-Use with fallback to Stagehand
# - Screenshot capture
# - Element detection via Florence-2
# - Action execution
```

### D. FastAPI Endpoints

File: `ai-ceo-backend/app/api/v1/endpoints/agents.py`

```python
# Implement REST API:
# POST /api/v1/tenants - Create tenant
# POST /api/v1/agents - Deploy agent
# GET /api/v1/agents/{agent_id}/status - Get agent status
# GET /api/v1/agents/{agent_id}/stream - WebSocket for live updates
```

**5.2 Code Templates:**

All implementation code templates are in [`docs/architecture-decisions.md`](docs/architecture-decisions.md):

- **Section 1.5:** FastAPI Server Setup (Lines 645-732)
- **Section 5.1:** AI CEO Brain Implementation (Lines 1283-1378)
- **Section 5.2:** Worker Agent Template (Lines 1395-1476)
- **Section 5.3:** Browser-Use Integration (Lines 1493-1581)
- **Section 5.4:** Florence-2 Vision Model (Lines 1598-1681)
- **Section 5.5:** Llama 3.3 70B Planning (Lines 1698-1776)

---

## =¥ Step 6: Set Up VM Streaming (Warmwind-style)

**6.1 Start VNC Desktop Container:**

```bash
cd ai-ceo-backend

# Add to docker-compose.yml:
cat >> docker-compose.yml << 'EOF'

  vnc-desktop:
    image: fcwu/docker-ubuntu-vnc-desktop:latest
    ports:
      - "6080:6080"  # noVNC web interface
      - "5900:5900"  # VNC port
    environment:
      - VNC_PASSWORD=${VNC_PASSWORD}
      - RESOLUTION=${VNC_RESOLUTION}
    volumes:
      - vnc-data:/home/ubuntu
    networks:
      - aiceo-network

volumes:
  vnc-data:
EOF

docker-compose up -d vnc-desktop
```

**6.2 Access VM streaming:**

Open browser: http://localhost:6080

You'll see the Ubuntu desktop where agents run. This provides Warmwind-style transparency.

**6.3 Configure noVNC:**

```bash
cd ../noVNC
./utils/novnc_proxy --vnc localhost:5900 --listen 6081
```

---

## >ê Step 7: Test the Week 1 MVP

**7.1 Start all services:**

```bash
cd ai-ceo-backend
docker-compose up -d
```

**7.2 Run the API server:**

```bash
source venv/bin/activate
uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
```

**7.3 Test tenant creation:**

```bash
curl -X POST http://localhost:8000/api/v1/tenants \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Test Company",
    "tier": "starter",
    "ghl_api_key": "your_ghl_api_key"
  }'
```

**7.4 Deploy GHL Lead Follow-Up Agent:**

```bash
curl -X POST http://localhost:8000/api/v1/agents \
  -H "Content-Type: application/json" \
  -d '{
    "tenant_id": "tenant-uuid-from-step-7.3",
    "agent_type": "ghl_lead_followup",
    "config": {
      "followup_delay_hours": 24,
      "max_followups": 3,
      "platforms": ["email", "sms"]
    }
  }'
```

**7.5 Watch agent in action:**

- Open http://localhost:6080 (VM streaming)
- Open http://localhost:8000/docs (Swagger UI)
- Use WebSocket endpoint `/api/v1/agents/{agent_id}/stream` for live updates

---

## = Step 8: Implement RL Training Loop

**8.1 Set up training pipeline:**

Reference: [`docs/epics.md:445-500`](docs/epics.md#L445-L500) (Story 1.5)

```bash
# Create training script
touch ai-ceo-backend/app/training/rl_trainer.py
```

**8.2 Implement reward signal collection:**

When an agent completes a task:
1. Capture state (screenshot + context)
2. Record action taken
3. Calculate reward (success/failure + business impact)
4. Store in `rl_training_data` table

**8.3 Fine-tune models with Unsloth:**

See [`docs/architecture-decisions.md:1144-1214`](docs/architecture-decisions.md#L1144-L1214)

```python
# app/training/rl_trainer.py
from unsloth import FastLanguageModel

# Fine-tune Llama 3.3 70B with LoRA
# Use 80% proven patterns, 20% experimental
```

---

## =Ê Step 9: Monitor with Port.io

**9.1 View catalog in Port.io:**

- Go to https://app.getport.io/
- Navigate to Software Catalog
- View your tenants, agents, tasks, and problems

**9.2 Set up custom dashboards:**

Create dashboards in Port.io for:
- Agent success rates
- Revenue impact per agent
- Active tasks by status
- Business problems detected

---

## <¯ Step 10: Week 1 Success Criteria

**Verify these capabilities:**

 **Core Platform:**
- [ ] PostgreSQL database with 15 tables created
- [ ] Port.io blueprints configured
- [ ] FastAPI server running on http://localhost:8000
- [ ] VM streaming accessible at http://localhost:6080

 **AI Models:**
- [ ] Florence-2 vision model downloaded (~10GB)
- [ ] Llama 3.3 70B planning model downloaded (~40GB)
- [ ] Both models load successfully on M4 Max

 **GHL Lead Follow-Up Agent:**
- [ ] Can authenticate with GHL API
- [ ] Detects stale leads automatically
- [ ] Sends follow-up messages (email/SMS)
- [ ] Records results in Port.io catalog

 **RL Training:**
- [ ] Captures state-action-reward tuples
- [ ] Stores training data in PostgreSQL
- [ ] LoRA fine-tuning pipeline functional

 **Transparency:**
- [ ] VM streaming shows agent actions live
- [ ] Screenshots captured every action
- [ ] Audit logs track all agent activities

---

## =Ú Key Reference Documents

1. **[docs/architecture.md](docs/architecture.md)** - Master architecture (58KB)
   - System overview, components, data flow
   - Security architecture, deployment architecture
   - Development guidelines

2. **[docs/architecture-decisions.md](docs/architecture-decisions.md)** - Implementation code (62KB)
   - Complete code examples for every component
   - Database schema, Port.io blueprints
   - AI model integration code

3. **[docs/architecture-tech-stack.md](docs/architecture-tech-stack.md)** - GitHub repos (27KB)
   - All 16 repositories with links
   - Installation commands
   - Architecture diagram

4. **[docs/PRD.md](docs/PRD.md)** - Product requirements (68KB)
   - Full product vision
   - Feature specifications
   - Non-functional requirements

5. **[docs/epics.md](docs/epics.md)** - 7 epics with stories (111KB)
   - Epic 1: Foundation & Core Infrastructure (Week 1)
   - Complete user story breakdown

---

## =§ Troubleshooting

### Issue: Models not loading
**Solution:** Check M4 Max memory:
```bash
sudo powermetrics --samplers smc -n 1 | grep "GPU Power"
# Ensure <40GB GPU memory usage
```

### Issue: Browser-Use failing
**Solution:** Verify Playwright installation:
```bash
playwright install chromium
```

### Issue: Port.io API errors
**Solution:** Verify credentials:
```bash
curl -X GET "https://api.getport.io/v1/blueprints" \
  -H "Authorization: Bearer YOUR_TOKEN"
```

### Issue: PostgreSQL connection failed
**Solution:** Check Docker services:
```bash
docker-compose ps
docker-compose logs postgres
```

---

## <‰ Ready to Build!

You now have:
-  Complete architecture documentation
-  Technology stack installed
-  Environment configured
-  Clear implementation path

**Next:** Start with **Step 1** (Configure Environment Variables) and work through to **Step 10** (Verify Week 1 MVP).

**Timeline:**
- **Day 1:** Steps 1-4 (Configuration + Models)
- **Day 2-3:** Step 5 (Implement GHL Agent)
- **Day 4:** Steps 6-7 (VM Streaming + Testing)
- **Day 5:** Steps 8-10 (RL Training + Verification)

**Questions?** Review the architecture documents in [`docs/`](docs/) - they contain complete implementation details.

---

**Week 1 Goal:** Working GHL Lead Follow-Up Agent with RL training, running locally on M4 Max, with Warmwind-style VM streaming.

Let's build! =€
