# Story 2.4: Set Up Pinecone Collective Intelligence Database

Status: ready-for-dev

## Story

As a developer,
I want Pinecone vector database configured for collective intelligence,
So that agents can learn from successful workflows across 1000+ businesses.

## Acceptance Criteria

1. **Pinecone Account and Index Creation**
   - Pinecone serverless account created with valid API key
   - Primary index created with 1536 dimensions (text-embedding-3-small compatible)
   - Cosine similarity metric configured for semantic matching
   - Namespaces defined: `action-history-{tenant_id}`, `collective-intelligence`, `customer-context-{tenant_id}`

2. **Embedding Model Integration**
   - Embedding model configured: OpenAI `text-embedding-3-small` or equivalent
   - Dimension: 1536 vectors
   - Test embeddings generated successfully
   - Embedding service created in `backend/app/services/embedding_service.py`

3. **Pinecone Client Service**
   - `backend/app/services/pinecone_client.py` created with methods:
     - `save_action_embedding(action: AgentAction)` - Store agent actions as vectors
     - `query_similar_patterns(task_description: str, tenant_id: str)` - Semantic search for patterns
     - `save_collective_pattern(pattern_data: dict)` - Store anonymized cross-tenant patterns
   - Retry logic and error handling implemented
   - Connection pooling configured

4. **Database Schema and Metadata**
   - Workflow vectors schema: successful task sequences with metadata
   - Business pattern vectors: industry-specific workflows
   - Error resolution vectors: recovery strategies for common failures
   - Metadata fields: `business_type`, `task_type`, `success_rate`, `timestamp`, `platform`, `anonymized: true/false`

5. **RAG Retrieval Testing**
   - Can store workflow patterns via `upsert()`
   - Can retrieve similar patterns via `query()` with semantic search
   - Namespace filtering works correctly (tenant isolation)
   - Metadata filtering works (e.g., `success_rate >= 0.90`)

6. **Cost Validation**
   - Estimated cost: ~$0.10/agent/month for vector storage
   - Serverless pricing validated for 1000+ agents scale

## Tasks / Subtasks

- [ ] Task 1: Pinecone Account Setup (AC: #1)
  - [ ] Subtask 1.1: Create Pinecone serverless account at pinecone.io
  - [ ] Subtask 1.2: Generate and securely store API key
  - [ ] Subtask 1.3: Create primary index with 1536 dimensions, cosine metric
  - [ ] Subtask 1.4: Configure namespaces: `action-history-{tenant_id}`, `collective-intelligence`, `customer-context-{tenant_id}`

- [ ] Task 2: Embedding Model Setup (AC: #2)
  - [ ] Subtask 2.1: Set up OpenAI API access for `text-embedding-3-small` model
  - [ ] Subtask 2.2: Create `backend/app/services/embedding_service.py` with `embed_text(text) → vector` method
  - [ ] Subtask 2.3: Test embedding generation with sample text
  - [ ] Subtask 2.4: Validate embedding dimensions (1536) match Pinecone index

- [ ] Task 3: Pinecone Client Service Development (AC: #3)
  - [ ] Subtask 3.1: Create `backend/app/services/pinecone_client.py` with PineconeClient class
  - [ ] Subtask 3.2: Implement `save_action_embedding(action: AgentAction)` method
  - [ ] Subtask 3.3: Implement `query_similar_patterns(task_description: str, tenant_id: str)` method with RAG
  - [ ] Subtask 3.4: Implement `save_collective_pattern(pattern_data: dict)` method for cross-tenant learning
  - [ ] Subtask 3.5: Add retry logic with exponential backoff (3 attempts)
  - [ ] Subtask 3.6: Add error handling and logging (structlog)

- [ ] Task 4: Database Schema Implementation (AC: #4)
  - [ ] Subtask 4.1: Define metadata schema for workflow vectors
  - [ ] Subtask 4.2: Define metadata schema for business pattern vectors
  - [ ] Subtask 4.3: Define metadata schema for error resolution vectors
  - [ ] Subtask 4.4: Implement anonymization logic for collective intelligence embeddings (no PII)

- [ ] Task 5: Integration Testing (AC: #5)
  - [ ] Subtask 5.1: Test storing action embeddings with `save_action_embedding()`
  - [ ] Subtask 5.2: Test semantic search with `query_similar_patterns()`
  - [ ] Subtask 5.3: Test namespace filtering (tenant-isolated vs. cross-tenant)
  - [ ] Subtask 5.4: Test metadata filtering (e.g., `success_rate >= 0.90`)
  - [ ] Subtask 5.5: Verify tenant data isolation (can't query other tenant's action history)

- [ ] Task 6: Cost Validation and Documentation (AC: #6)
  - [ ] Subtask 6.1: Calculate estimated cost for 1000 agents
  - [ ] Subtask 6.2: Document Pinecone integration in docs/pinecone-integration.md
  - [ ] Subtask 6.3: Add environment variables to .env.example: PINECONE_API_KEY, PINECONE_ENVIRONMENT, PINECONE_INDEX_NAME

## Dev Notes

### Relevant Architecture Patterns and Constraints

**Pinecone Semantic Memory Pattern** (from architecture.md):
- Vector-based collective intelligence with semantic pattern matching
- Two index strategy: `action-history` (tenant-specific) and `collective-intelligence` (cross-tenant, anonymized)
- Embedding strategy: Action description + outcome + context for semantic richness
- Namespace isolation: `action-history-{tenant_id}` vs. `collective-intelligence` (global)

**Key Architectural Constraints:**
1. ALL Pinecone access must go through `PineconeClient` service (abstraction layer)
2. Action embeddings MUST include outcome + context for semantic richness
3. Collective intelligence embeddings MUST be anonymized (no tenant/customer PII)
4. Query filters MUST isolate tenant data vs. shared data
5. Namespace strategy: tenant-specific vs. global namespaces

**Integration Points:**
- **LangGraph Coordinator** will query Pinecone for RAG (similar pattern retrieval before task execution)
- **Backend FastAPI** will use PineconeClient for storing/retrieving patterns
- **VM Agents** will NEVER access Pinecone directly (only via LangGraph coordinator)

**Error Handling:**
- Retry logic with exponential backoff (3 attempts)
- Fallback: If Pinecone unavailable, agents continue without pattern retrieval (degraded mode)
- Structured logging with structlog for debugging

### Project Structure Notes

Alignment with unified project structure:

**New Files Created:**
```
backend/
├── app/
│   └── services/
│       ├── pinecone_client.py       # Pinecone vector database client (NEW)
│       └── embedding_service.py     # Embedding model service (NEW)
docs/
└── pinecone-integration.md          # Integration guide (NEW)
```

**Environment Variables Added:**
```
PINECONE_API_KEY=<your-api-key>
PINECONE_ENVIRONMENT=us-east-1-aws
PINECONE_INDEX_NAME=ai-ceo-collective-intelligence
OPENAI_API_KEY=<your-openai-key>  # For text-embedding-3-small
```

**Dependencies Added:**
```python
# requirements.txt
pinecone-client==3.0.3
openai==1.6.1  # For embeddings API
```

### References

**Architecture Documentation:**
- [architecture.md - Pinecone Semantic Memory Pattern](../architecture.md) (Lines 714-783) - Vector-based collective intelligence
- [architecture.md - Pinecone Integration Requirements](../architecture.md) (Lines 858-928) - Implementation patterns
- [architecture.md - Pinecone Data Flow](../architecture.md) (Lines 786-850) - Complete cycle example

**PRD References:**
- [PRD.md - Intelligence Architecture](../PRD.md) (Lines 163-245) - 3-Layer architecture with Pinecone
- [PRD.md - Agent Coordination & Memory Infrastructure](../PRD.md) (Lines 236-245) - Pinecone for semantic memory

**Epic Context:**
- Epic 2: Self-Hosted AI Inference Layer
- Story dependencies: Story 2.1 (Infrastructure provisioned)

**Technical References:**
- Pinecone Documentation: https://docs.pinecone.io/
- OpenAI Embeddings API: https://platform.openai.com/docs/guides/embeddings
- Semantic search with cosine similarity: https://docs.pinecone.io/docs/query-data

## Dev Agent Record

### Context Reference

- [2-4-set-up-pinecone-collective-intelligence-database.context.xml](2-4-set-up-pinecone-collective-intelligence-database.context.xml)

### Agent Model Used

<!-- Agent model details will be added during story execution -->

### Debug Log References

<!-- Links to debug logs will be added during story execution -->

### Completion Notes List

<!-- Story completion notes will be added here -->

### File List

<!-- Files created/modified will be listed here during story execution -->
