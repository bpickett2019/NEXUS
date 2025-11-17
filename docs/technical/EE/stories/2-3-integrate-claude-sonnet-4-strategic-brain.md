# Story 2.3: Integrate Claude Sonnet 4 Strategic Brain

Status: ready-for-dev

## Story

As a developer,
I want Claude Sonnet 4 API integrated as the strategic reasoning brain,
so that AI CEO can perform McKinsey-level business analysis on text data.

## Acceptance Criteria

1. Anthropic Python SDK installed and configured
2. API key securely stored in environment variables
3. Strategic reasoning prompts designed for business analysis
4. Service layer created: `backend/app/services/claude_client.py`
5. Input validation: Business data (text only - no vision)
6. Output format: Strategic recommendations + task prioritization (JSON)
7. Temperature set to 0.7 for balanced reasoning
8. Max tokens configured at 4096 for detailed analysis
9. Token usage tracking implemented for billing
10. Error handling with retry logic (3 attempts, exponential backoff)
11. Integration tests passing with sample business scenarios

## Tasks / Subtasks

- [ ] Install Anthropic Python SDK and verify API key (AC: #1, #2)
  - [ ] Add `anthropic==0.39.0` to `backend/requirements.txt`
  - [ ] Configure `ANTHROPIC_API_KEY` in `.env` and deployment config
  - [ ] Test API connection with simple message

- [ ] Create Claude Client service layer (AC: #4, #5, #6)
  - [ ] Create `backend/app/services/claude_client.py`
  - [ ] Implement `ClaudeClient` class with `analyze()` method
  - [ ] Define Pydantic schemas: `StrategyRequest`, `StrategyResponse`
  - [ ] Configure model: `claude-sonnet-4-20250514`
  - [ ] Set temperature: 0.7, max_tokens: 4096

- [ ] Design strategic reasoning prompts (AC: #3, #7, #8)
  - [ ] Create system prompt for business analysis role
  - [ ] Design user prompt template for task decomposition
  - [ ] Add structured output format (JSON with recommendations + tasks)
  - [ ] Test with sample business scenarios from PRD

- [ ] Implement token usage tracking (AC: #9)
  - [ ] Track input/output tokens from API response
  - [ ] Store in PostgreSQL `business_metrics` table
  - [ ] Calculate monthly cost per agent: ($3/M × input) + ($15/M × output)

- [ ] Add error handling and retry logic (AC: #10)
  - [ ] Implement exponential backoff with tenacity
  - [ ] Handle rate limits (5000 req/min)
  - [ ] Handle API timeouts (>30s)
  - [ ] Log errors with structured logging

- [ ] Write integration tests (AC: #11)
  - [ ] Test strategic analysis with e-commerce scenario
  - [ ] Test task decomposition for collections workflow
  - [ ] Verify JSON output format
  - [ ] Validate token tracking accuracy

## Dev Notes

### Strategic Brain Architecture (PRD Lines 126-135)

Claude Sonnet 4 serves as **Layer 1: Strategic Brain** - McKinsey-level business analysis without vision. This is distinct from the vision models (Qwen2.5-VL for UI understanding).

**Key Responsibilities:**
- Business data analysis (QuickBooks, Gmail, CRM - text only)
- Strategic recommendations with business justification
- Task prioritization and decomposition
- Conversation mode for user queries ("What should I focus on today?")

**Performance Targets:**
- Latency: 500ms average, 800ms with large context
- Cost: $3.83/agent/month (~100 conversations)
- Rate limit: 5000 requests/min (Enterprise tier)

### Integration Pattern

```python
# backend/app/services/claude_client.py
import anthropic
from app.schemas.strategy import StrategyRequest, StrategyResponse

class ClaudeClient:
    def __init__(self):
        self.client = anthropic.Anthropic(
            api_key=os.environ["ANTHROPIC_API_KEY"]
        )

    async def analyze(self, request: StrategyRequest) -> StrategyResponse:
        """Strategic business analysis via Claude Sonnet 4"""
        message = self.client.messages.create(
            model="claude-sonnet-4-20250514",
            max_tokens=4096,
            temperature=0.7,
            messages=[
                {
                    "role": "user",
                    "content": self._build_prompt(request)
                }
            ]
        )

        # Track token usage for billing
        await self._track_tokens(
            input_tokens=message.usage.input_tokens,
            output_tokens=message.usage.output_tokens
        )

        return self._parse_response(message.content[0].text)
```

### Prompt Design Strategy

System role: McKinsey consultant with deep business expertise

User prompt structure:
```
Business Context: {company data}
Goal: {user objective}
Current State: {metrics, issues}

Provide:
1. Strategic analysis (WHY this matters)
2. Top 3-5 recommendations with ROI estimates
3. Executable task breakdown
4. Risk assessment

Format: JSON with structure from StrategyResponse schema
```

### Cost Tracking Implementation

Per Tech Spec (Lines 546-550):
- 100 conversations/month/agent
- ~10K input + 2K output tokens per conversation
- Input cost: $3/M × 1M = $3.00
- Output cost: $15/M × 0.2M = $3.00
- Total: $3.83/agent/month

Store in PostgreSQL:
```sql
INSERT INTO business_metrics (
    tenant_id, agent_id, metric_type, amount, recorded_at
) VALUES (
    'tenant-123', 'agent-456', 'api_cost_claude', 0.12, NOW()
);
```

### Project Structure Notes

Per architecture.md (Lines 152-169):
```
backend/
├── app/
│   ├── services/
│   │   ├── claude_client.py          # THIS STORY - Claude API integration
│   │   ├── vision_pipeline.py        # Story 2.6 - Vision coordination
│   │   └── pinecone_client.py        # Story 2.4 - Collective intelligence
│   ├── schemas/
│   │   └── strategy.py               # Pydantic models for Claude I/O
│   └── core/
│       └── config.py                 # Environment vars, settings
```

Service layer pattern (architecture.md Lines 1110-1131):
- Business logic lives in `services/` (NOT in API routes)
- API routes are thin controllers
- Services call other services (no circular dependencies)

### Error Handling Pattern

Per architecture.md (Lines 929-958):
```python
from tenacity import retry, stop_after_attempt, wait_exponential

@retry(
    stop=stop_after_attempt(3),
    wait=wait_exponential(multiplier=1, min=2, max=10)
)
async def call_claude_api(prompt: str):
    """Retry Claude API calls on transient failures"""
    return await claude_client.analyze(prompt)
```

Handle specific errors:
- `anthropic.RateLimitError`: Exponential backoff, alert at 10/min
- `anthropic.APITimeoutError`: Retry with increased timeout
- `anthropic.APIConnectionError`: Check network, retry

### Testing Strategy

Per Tech Spec (Lines 757-785):

**Unit Tests:**
```python
def test_claude_strategic_reasoning():
    request = StrategyRequest(
        business_goal="Improve collections process",
        business_context={"arr": 2000000, "customers": 150}
    )
    result = claude_client.analyze(request)
    assert len(result.recommendations) > 0
    assert len(result.task_breakdown) > 0
    assert result.reasoning is not None
```

**Integration Tests:**
- E-commerce scenario (PRD example)
- Collections workflow (from Tech Spec)
- Verify JSON output matches `StrategyResponse` schema
- Validate token usage tracking accuracy

### References

- [Tech Spec - Epic 002](../epics/tech-spec-epic-002.md) - Lines 712-721 (deployment), 365-378 (API config)
- [PRD](../PRD.md) - Lines 126-135 (Strategic Brain), 540-555 (Business Audit)
- [Architecture](../architecture.md) - Lines 347-377 (Agent Orchestration Stack), 1110-1131 (Service Layer Pattern)
- [Claude API Docs](https://docs.anthropic.com/en/api/messages) - Messages API reference
- [Anthropic Python SDK](https://github.com/anthropics/anthropic-sdk-python) - Official SDK docs

## Dev Agent Record

### Context Reference

- [2-3-integrate-claude-sonnet-4-strategic-brain.context.xml](docs/technical/EE/stories/2-3-integrate-claude-sonnet-4-strategic-brain.context.xml)

### Agent Model Used

<!-- Agent model name/version will be recorded here during dev-story execution -->

### Debug Log References

<!-- Links to debug logs will be added during implementation -->

### Completion Notes List

<!-- SM/Dev agents will document completion notes here during story-done -->

### File List

<!-- List of files created/modified will be tracked here during implementation -->
