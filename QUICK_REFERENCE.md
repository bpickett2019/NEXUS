# AI CEO - Quick Reference Card

## 🚀 Essential Commands

### Start Development Environment
```bash
cd ai-ceo-backend
source venv/bin/activate
docker-compose up -d
uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
```

### Access Points
- **API Server:** http://localhost:8000
- **API Docs (Swagger):** http://localhost:8000/docs
- **VM Streaming:** http://localhost:6080
- **PostgreSQL:** localhost:5432
- **Redis:** localhost:6379
- **Port.io Dashboard:** https://app.getport.io/

### Generate Secrets
```bash
# JWT secret
openssl rand -hex 32

# Encryption key
openssl rand -base64 32

# API key salt
openssl rand -hex 16
```

## 📁 Project Structure
```
/Users/bp/AI CEO/
├── ai-ceo-backend/              ← Backend codebase
│   ├── app/                     ← FastAPI application
│   ├── venv/                    ← Python virtual environment
│   ├── .env                     ← Environment config (UPDATE THIS!)
│   └── docker-compose.yml       ← Docker services
├── noVNC/                       ← VM streaming
│   └── utils/websockify/        ← WebSocket bridge
└── docs/                        ← Architecture documentation
    ├── NEXT_STEPS.md            ← Step-by-step guide
    ├── architecture.md          ← Master architecture
    ├── architecture-decisions.md← Implementation code
    ├── architecture-tech-stack.md← GitHub repos
    ├── PRD.md                   ← Product requirements
    └── epics.md                 ← User stories
```

## 🔧 Environment Variables (MUST UPDATE)
```bash
# Edit this file:
nano ai-ceo-backend/.env

# Required updates:
POSTGRES_PASSWORD=            # Change from "changeme_secure_password"
JWT_SECRET_KEY=               # Generate with: openssl rand -hex 32
ENCRYPTION_KEY=               # Generate with: openssl rand -base64 32
VNC_PASSWORD=                 # Change from "changeme_vnc_password"
PORT_CLIENT_ID=               # Get from Port.io
PORT_CLIENT_SECRET=           # Get from Port.io
```

## 🗄️ Database Setup
```bash
# Start PostgreSQL
docker-compose up -d postgres

# Connect to database
docker-compose exec postgres psql -U aiceo -d aiceo

# Run schema from docs/architecture-decisions.md (15 tables)
```

## 🤖 AI Models to Download
```bash
# Activate venv first
cd ai-ceo-backend
source venv/bin/activate

# Florence-2 (~10GB)
python3 -c "from transformers import AutoModelForCausalLM; AutoModelForCausalLM.from_pretrained('microsoft/Florence-2-base', trust_remote_code=True)"

# Llama 3.3 70B 4-bit (~40GB)
python3 -m mlx_lm.convert --hf-path meta-llama/Llama-3.3-70B-Instruct --mlx-path ~/.cache/huggingface/mlx_models/Llama-3.3-70B-Instruct-4bit --quantize 4bit
```

## 🧪 Testing Week 1 MVP

### 1. Create Tenant
```bash
curl -X POST http://localhost:8000/api/v1/tenants \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Test Company",
    "tier": "starter",
    "ghl_api_key": "your_ghl_api_key"
  }'
```

### 2. Deploy Agent
```bash
curl -X POST http://localhost:8000/api/v1/agents \
  -H "Content-Type: application/json" \
  -d '{
    "tenant_id": "TENANT_UUID",
    "agent_type": "ghl_lead_followup",
    "config": {
      "followup_delay_hours": 24,
      "max_followups": 3
    }
  }'
```

### 3. Watch Agent Live
- Open http://localhost:6080 (VM streaming)
- See agent actions in real-time

## 📚 Documentation Quick Links

**Implementation Guide:**
- [NEXT_STEPS.md](NEXT_STEPS.md) - 10-step build guide

**Architecture:**
- [docs/architecture.md](docs/architecture.md) - System design
- [docs/architecture-decisions.md](docs/architecture-decisions.md) - Code examples

**Product:**
- [docs/PRD.md](docs/PRD.md) - Product vision
- [docs/epics.md](docs/epics.md) - User stories

**Technology:**
- [docs/architecture-tech-stack.md](docs/architecture-tech-stack.md) - 16 GitHub repos

## 🎯 Week 1 MVP Components

### Must Implement:
1. **AI CEO Brain** (`app/agents/ai_ceo_brain.py`)
   - Florence-2 vision
   - Llama 3.3 70B planning
   - LangGraph supervisor

2. **GHL Lead Follow-Up Agent** (`app/agents/ghl_lead_followup.py`)
   - Browser-Use automation
   - Task decomposition
   - Port.io tracking

3. **Browser Manager** (`app/browser/browser_manager.py`)
   - Screenshot capture
   - Element detection
   - Action execution

4. **FastAPI Endpoints** (`app/api/v1/endpoints/`)
   - Tenant CRUD
   - Agent deployment
   - WebSocket streaming

5. **RL Training** (`app/training/rl_trainer.py`)
   - Reward collection
   - Unsloth fine-tuning
   - 80/20 strategy

## 🐛 Troubleshooting

### Models not loading
```bash
# Check M4 Max memory
sudo powermetrics --samplers smc -n 1 | grep "GPU Power"
```

### Browser-Use failing
```bash
playwright install chromium
```

### PostgreSQL connection failed
```bash
docker-compose ps
docker-compose logs postgres
```

### Port.io API errors
```bash
# Verify credentials
curl -X GET "https://api.getport.io/v1/blueprints" \
  -H "Authorization: Bearer YOUR_TOKEN"
```

## 💰 Cost Breakdown

**Week 1 (Local Development):**
- Florence-2: FREE (open source)
- Llama 3.3 70B: FREE (open source)
- Infrastructure: FREE (runs on M4 Max)
- Total: **$0/month**

**Optional Cloud (Week 2+):**
- Training on cloud GPU: $20-50/month
- Only if M4 Max isn't sufficient

## ⏱️ Week 1 Timeline

- **Day 1:** Configuration + Download models (Steps 1-4)
- **Day 2-3:** Implement GHL agent (Step 5)
- **Day 4:** VM streaming + Testing (Steps 6-7)
- **Day 5:** RL training + Verification (Steps 8-10)

## ✅ Week 1 Success Checklist

- [ ] PostgreSQL database with 15 tables
- [ ] Port.io blueprints configured
- [ ] Florence-2 model downloaded and running
- [ ] Llama 3.3 70B model downloaded and running
- [ ] GHL agent detects stale leads
- [ ] Agent sends follow-up messages
- [ ] VM streaming shows live actions
- [ ] RL training captures state-action-reward
- [ ] All results tracked in Port.io

## 🆘 Need Help?

All answers are in the documentation:
1. Check [NEXT_STEPS.md](NEXT_STEPS.md) first
2. Review [docs/architecture-decisions.md](docs/architecture-decisions.md) for code
3. See [docs/architecture.md](docs/architecture.md) for design

---

**Status:** ✅ Installation Complete - Ready to Build!

**Next Action:** Open [NEXT_STEPS.md](NEXT_STEPS.md) and start with Step 1
