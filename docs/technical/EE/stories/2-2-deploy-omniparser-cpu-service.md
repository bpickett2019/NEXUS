# Story 2.2: Deploy OmniParser CPU Service

Status: ready-for-dev

## Story

As a developer,
I want OmniParser deployed on Hetzner CCX22 CPU server,
So that agents can parse UI elements in 10ms with zero GPU cost.

## Acceptance Criteria

1. **Server Provisioning Complete**
   - Hetzner CCX22 server provisioned (4 vCPU, 16GB RAM, CPU-only)
   - Ubuntu 22.04 LTS installed and configured
   - SSH access configured with key-based authentication
   - Firewall configured (port 8000 open for API, port 22 for SSH)

2. **OmniParser Service Deployed**
   - Python 3.11+ environment configured
   - OmniParser from Microsoft Research installed (CPU-optimized)
   - FastAPI service running on port 8000
   - Service configured as systemd unit for auto-restart
   - Health check endpoint `/health` returns 200 OK

3. **API Functionality Verified**
   - POST `/parse` endpoint accepts screenshot bytes (multipart/form-data)
   - Response format: `{"elements": [{"type": "button", "box": [x1, y1, x2, y2], "text": "Submit"}]}`
   - Performance: ≤10ms per parse (CPU-based)
   - Capacity: 100+ agents per server validated through load testing
   - Error handling for malformed requests and oversized images

4. **Integration Testing Complete**
   - Can send Wayland screenshots (via grim) and receive parsed UI elements
   - Output compatible with Qwen2.5-VL-7B input format (Stage 2 vision pipeline)
   - Server costs verified: $43/month ≈ $0.86/agent for 50 agents

## Tasks / Subtasks

- [ ] Provision Hetzner CCX22 Server (AC: #1)
  - [ ] Create Hetzner Cloud account API token
  - [ ] Provision CCX22 instance via Hetzner Cloud Console or hcloud CLI
  - [ ] Configure firewall rules (ports 22, 8000)
  - [ ] Set up SSH key-based authentication
  - [ ] Verify connectivity and basic system health

- [ ] Install System Dependencies (AC: #1, #2)
  - [ ] Update Ubuntu packages: `apt update && apt upgrade`
  - [ ] Install Python 3.11+: `apt install python3.11 python3.11-venv python3-pip`
  - [ ] Install git for OmniParser clone
  - [ ] Install build tools if needed (gcc, make)
  - [ ] Create application user `omniparser` (non-root)

- [ ] Deploy OmniParser Application (AC: #2)
  - [ ] Clone OmniParser repository: `git clone https://github.com/microsoft/OmniParser`
  - [ ] Create Python virtual environment: `python3.11 -m venv venv`
  - [ ] Install OmniParser dependencies (CPU-optimized, no CUDA)
  - [ ] Install FastAPI + uvicorn for HTTP server
  - [ ] Create `omniparser_service.py` FastAPI wrapper
  - [ ] Test OmniParser parsing locally with sample screenshot

- [ ] Create FastAPI Service (AC: #3)
  - [ ] Implement POST `/parse` endpoint accepting multipart file upload
  - [ ] Implement GET `/health` health check endpoint
  - [ ] Add request validation (file size limits, image format validation)
  - [ ] Add error handling and logging (structured JSON logs)
  - [ ] Configure CORS if needed for cross-origin requests
  - [ ] Add performance metrics logging (parse duration per request)

- [ ] Configure Systemd Service (AC: #2)
  - [ ] Create systemd unit file: `/etc/systemd/system/omniparser.service`
  - [ ] Configure service to run as `omniparser` user
  - [ ] Set working directory and environment variables
  - [ ] Enable auto-restart on failure
  - [ ] Enable service to start on boot: `systemctl enable omniparser`
  - [ ] Start service and verify: `systemctl status omniparser`

- [ ] Integration and Performance Testing (AC: #3, #4)
  - [ ] Send sample Wayland screenshot (grim output) to `/parse` endpoint
  - [ ] Verify response format matches specification
  - [ ] Run load test: 100 concurrent requests, measure latency (should be ≤10ms p95)
  - [ ] Validate output is compatible with Qwen2.5-VL-7B Stage 2 input
  - [ ] Test error handling (corrupted images, oversized files, malformed requests)
  - [ ] Verify capacity: simulate 50+ agent concurrent parsing

- [ ] Create OmniParser Client Library (AC: #3)
  - [ ] Create `backend/app/services/omniparser_client.py`
  - [ ] Implement async HTTP client (httpx or aiohttp)
  - [ ] Add retry logic for transient failures (exponential backoff)
  - [ ] Add request timeout configuration (default 100ms)
  - [ ] Write unit tests for client library

- [ ] Documentation and Monitoring (AC: #2, #4)
  - [ ] Document deployment process in `docs/technical/omniparser-deployment.md`
  - [ ] Document API endpoints and response format
  - [ ] Set up basic monitoring (systemd journal logging)
  - [ ] Verify cost model: $43/month Hetzner CCX22 = $0.86/agent for 50 agents
  - [ ] Create runbook for common operational tasks (restart, logs, troubleshooting)

## Dev Notes

### Architecture Context

**2-Stage Vision Pipeline:**
This story implements Stage 1 of the 2-stage vision pipeline described in architecture.md Lines 347-377:

1. **Stage 1 (This Story): OmniParser** - Fast UI element detection on CPU (~10ms)
   - Parses screenshot into structured elements with bounding boxes
   - Identifies buttons, text fields, dropdowns, icons
   - Runs on CPU (no GPU needed) = zero GPU cost
   - Output: JSON with element types and coordinates

2. **Stage 2 (Story 2.3-2.4): Qwen2.5-VL-7B** - Vision-language reasoning on GPU (200ms)
   - Uses OmniParser structured output + screenshot for action prediction
   - Determines which element to interact with and how
   - Handles verification and complex reasoning

**Cost Efficiency:**
- CPU-based OmniParser: $0.86/agent (included in VM hosting)
- Total vision cost: $0.86 (OmniParser) + $3.80 (Qwen GPU) = $4.66/agent/month
- 75% cheaper than serverless alternatives

### OmniParser Details

**Repository:** https://github.com/microsoft/OmniParser
**Key Features:**
- Microsoft Research open-source model
- CPU-optimized (no GPU required)
- 10ms latency per parse
- Outputs bounding boxes + element labels
- Supports various UI types (web, desktop, mobile)

**Installation Notes:**
```bash
# Clone OmniParser
git clone https://github.com/microsoft/OmniParser
cd OmniParser

# Install CPU-optimized dependencies (skip CUDA)
pip install -r requirements-cpu.txt  # or create CPU-specific requirements
pip install fastapi uvicorn python-multipart httpx

# Test local inference
python test_parse.py --input screenshot.png
```

**Expected Output Format:**
```json
{
  "elements": [
    {
      "type": "button",
      "box": [120, 45, 200, 75],
      "text": "Submit",
      "confidence": 0.95
    },
    {
      "type": "text_field",
      "box": [50, 100, 300, 130],
      "text": "Email Address",
      "confidence": 0.92
    }
  ],
  "parse_duration_ms": 8.5
}
```

### FastAPI Service Implementation

**File:** `omniparser_service.py` (deploy on Hetzner server)

```python
from fastapi import FastAPI, File, UploadFile, HTTPException
from pydantic import BaseModel
import omniparser  # OmniParser library
import time

app = FastAPI()

class ParseResponse(BaseModel):
    elements: list
    parse_duration_ms: float

@app.get("/health")
async def health_check():
    return {"status": "healthy", "service": "omniparser"}

@app.post("/parse", response_model=ParseResponse)
async def parse_screenshot(file: UploadFile = File(...)):
    # Validate file size (max 10MB)
    if file.size > 10 * 1024 * 1024:
        raise HTTPException(status_code=413, detail="File too large (max 10MB)")

    # Read screenshot bytes
    screenshot_bytes = await file.read()

    # Parse with OmniParser
    start_time = time.time()
    elements = omniparser.parse(screenshot_bytes)
    parse_duration_ms = (time.time() - start_time) * 1000

    return ParseResponse(
        elements=elements,
        parse_duration_ms=parse_duration_ms
    )

if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="0.0.0.0", port=8000)
```

**Systemd Unit:** `/etc/systemd/system/omniparser.service`

```ini
[Unit]
Description=OmniParser CPU Service
After=network.target

[Service]
Type=simple
User=omniparser
WorkingDirectory=/home/omniparser/OmniParser
Environment="PATH=/home/omniparser/OmniParser/venv/bin"
ExecStart=/home/omniparser/OmniParser/venv/bin/uvicorn omniparser_service:app --host 0.0.0.0 --port 8000
Restart=always
RestartSec=3

[Install]
WantedBy=multi-tier.target
```

### Client Integration

**File:** `backend/app/services/omniparser_client.py`

```python
import httpx
from typing import List, Dict
import logging

logger = logging.getLogger(__name__)

class OmniParserClient:
    def __init__(self, base_url: str = "http://omniparser-server:8000"):
        self.base_url = base_url
        self.client = httpx.AsyncClient(timeout=0.1)  # 100ms timeout

    async def parse_screenshot(self, screenshot_bytes: bytes) -> List[Dict]:
        """Parse screenshot and return UI elements"""
        try:
            response = await self.client.post(
                f"{self.base_url}/parse",
                files={"file": ("screenshot.png", screenshot_bytes, "image/png")}
            )
            response.raise_for_status()
            data = response.json()
            logger.info(f"OmniParser parsed screenshot in {data['parse_duration_ms']}ms")
            return data["elements"]
        except httpx.TimeoutException:
            logger.error("OmniParser timeout (>100ms)")
            raise
        except Exception as e:
            logger.error(f"OmniParser error: {e}")
            raise

    async def health_check(self) -> bool:
        """Check if OmniParser service is healthy"""
        try:
            response = await self.client.get(f"{self.base_url}/health")
            return response.status_code == 200
        except:
            return False
```

### Testing Strategy

**Load Testing Script:** `test_omniparser_load.py`

```python
import asyncio
import httpx
import time

async def parse_request(client, screenshot_bytes):
    start = time.time()
    response = await client.post(
        "http://omniparser-server:8000/parse",
        files={"file": ("screenshot.png", screenshot_bytes, "image/png")}
    )
    duration = (time.time() - start) * 1000
    return duration

async def load_test(num_requests=100):
    # Load sample screenshot
    with open("sample_screenshot.png", "rb") as f:
        screenshot_bytes = f.read()

    # Send concurrent requests
    async with httpx.AsyncClient(timeout=1.0) as client:
        tasks = [parse_request(client, screenshot_bytes) for _ in range(num_requests)]
        durations = await asyncio.gather(*tasks)

    # Calculate statistics
    avg = sum(durations) / len(durations)
    p95 = sorted(durations)[int(len(durations) * 0.95)]

    print(f"Requests: {num_requests}")
    print(f"Average: {avg:.2f}ms")
    print(f"P95: {p95:.2f}ms")
    print(f"Max: {max(durations):.2f}ms")

if __name__ == "__main__":
    asyncio.run(load_test(100))
```

**Expected Results:**
- Average: 8-10ms
- P95: ≤10ms
- Max: ≤15ms (acceptable for CPU-based parsing)

### Infrastructure Details

**Hetzner CCX22 Specifications:**
- **vCPU:** 4 dedicated cores
- **RAM:** 16GB
- **Storage:** 80GB NVMe SSD
- **Network:** 20TB bandwidth
- **Cost:** $43/month (~€39/month)
- **Location:** Nuremberg, Germany (nbg1) or Falkenstein (fsn1)

**Firewall Configuration:**
```bash
# Allow SSH (port 22)
ufw allow 22/tcp

# Allow OmniParser API (port 8000)
ufw allow 8000/tcp

# Enable firewall
ufw enable
```

**Security Considerations:**
- Run service as non-root user `omniparser`
- Validate file uploads (size, format, content type)
- Rate limit API requests (prevent DoS)
- Monitor resource usage (CPU, memory)
- Regularly update system packages

### Project Structure Notes

This story creates the following files:

**On Hetzner Server:**
- `/home/omniparser/OmniParser/` - OmniParser repository clone
- `/home/omniparser/OmniParser/venv/` - Python virtual environment
- `/home/omniparser/OmniParser/omniparser_service.py` - FastAPI service wrapper
- `/etc/systemd/system/omniparser.service` - Systemd unit file

**In AI CEO Repository:**
- `backend/app/services/omniparser_client.py` - Python client library
- `backend/app/tests/test_omniparser_client.py` - Unit tests
- `docs/technical/omniparser-deployment.md` - Deployment documentation
- `scripts/test_omniparser_load.py` - Load testing script

### References

- **OmniParser Repository:** https://github.com/microsoft/OmniParser
- **Hetzner Cloud Pricing:** https://www.hetzner.com/cloud
- **FastAPI Documentation:** https://fastapi.tiangolo.com/
- **PRD.md:** Lines 135-165 (Vision & Execution Layer - OmniParser details)
- **architecture.md:** Lines 347-377 (Agent Orchestration Stack - vLLM + OmniParser)
- **epics.md:** Story 2.2 specification (this epic)

## Dev Agent Record

### Context Reference

- [docs/technical/EE/stories/2-2-deploy-omniparser-cpu-service.context.xml](2-2-deploy-omniparser-cpu-service.context.xml)

### Agent Model Used

<!-- Model name and version will be recorded during story execution -->

### Debug Log References

<!-- Links to execution logs will be added during development -->

### Completion Notes List

<!-- Notes about implementation choices, deviations, and learnings will be added here -->

### File List

<!-- Final list of files created/modified during story execution will be added here -->
