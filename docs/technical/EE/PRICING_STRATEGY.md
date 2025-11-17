# AI CEO - Pricing Strategy

**Last Updated:** 2025-11-11
**Status:** Revised based on infrastructure cost analysis

---

## Executive Summary

**Current Challenge:** Cost analysis reveals breakeven requires ~1,000 users at current pricing ($50-500/month). This is due to high GPU inference costs ($3,456/month infrastructure + $27/month per-tenant VM costs).

**Strategic Solution:** Multi-phase pricing strategy that optimizes for early growth, then scales to profitability through infrastructure optimization and usage-based pricing.

---

## Cost Analysis Findings

### Infrastructure Economics (Per Month)

**Fixed Infrastructure Costs:**
- Vision Primary (ScreenAI): $216/month
- Vision Fallback (Qwen2.5-VL): $1,555/month
- Planning LLM (Llama 3.3): $1,555/month
- Experimental (Molmo): $130/month
- **Total:** $3,456/month

**Variable Costs Per User:**
- Tenant VM (Hetzner CCX33): $27/month
- Model inference costs (varies by usage)

### Current Pricing Analysis

| Tier | Price | Cost | Profit | Margin |
|------|-------|------|--------|--------|
| Starter | $50 | $113 | -$63 | -126% ❌ |
| Professional | $200 | $203 | -$3 | -1% ❌ |
| Enterprise | $500 | $431 | $69 | 14% ✅ |

**Key Insight:** Only Enterprise tier is profitable. Breakeven requires 1,000 users due to high fixed infrastructure costs amortized across small user base.

---

## Revised Pricing Strategy

### Phase 1: Launch & Validation (Months 1-6)
**Goal:** Prove product-market fit, not profitability

**Pricing:**
- **Starter:** $99/month (up from $50)
  - 1 agent deployed
  - 60 hours/month active automation
  - Support: Email only

- **Professional:** $299/month (up from $200)
  - Up to 5 agents
  - 180 hours/month active automation
  - Priority support + Slack channel

- **Enterprise:** $999/month (up from $500)
  - Unlimited agents
  - Unlimited active hours
  - Dedicated success manager
  - Custom integrations

**Justification:**
- Target cost savings of $50k/year (employee replacement)
- $999/month = $11,988/year (76% cost savings vs. employee)
- Even at $299/month = $3,588/year (93% cost savings)
- **Value proposition remains incredibly strong**

### Phase 2: Infrastructure Optimization (Months 6-12)
**Goal:** Reduce per-user costs through technical improvements

**Cost Reduction Strategies:**

1. **Serverless GPU Inference** ($3,456 → $800/month)
   - Move from dedicated GPUs to serverless (RunPod Serverless, Modal)
   - Pay only for actual inference time (not idle hours)
   - ScreenAI: $0.0002/sec ($0.72/hour when active)
   - Qwen2.5-VL: $0.0012/sec ($4.32/hour when active)
   - **Savings:** ~$2,600/month at current usage

2. **Multi-Tenant VMs** ($27 → $9/month per user)
   - Use container-based isolation instead of full VMs
   - 3 users per VM with namespaces + cgroups
   - **Savings:** $18/month per user

3. **Model Quantization** (Already planned)
   - Qwen2.5-VL: AWQ 4-bit (current) → GGUF Q4_K_M
   - Reduces VRAM: 80GB → 48GB (can use 1x A100 instead of 2x)
   - **Savings:** $1,080/month

4. **Intelligent Caching**
   - Cache common UI patterns (login screens, compose buttons)
   - 40% cache hit rate = 40% fewer inference calls
   - **Savings:** ~$500/month in model costs

**Total Potential Savings:** $4,198/month
**New Infrastructure Cost:** $1,058/month

### Phase 3: Scale & Profitability (Month 12+)
**Goal:** Achieve 60%+ margins at scale

**Optimized Economics (Post-Optimization):**

| Tier | Price | New Cost | Profit | Margin |
|------|-------|----------|--------|--------|
| Starter | $99 | $45 | $54 | 55% ✅ |
| Professional | $299 | $98 | $201 | 67% ✅ |
| Enterprise | $999 | $312 | $687 | 69% ✅ |

**Breakeven:** 50 users (down from 1,000)

---

## Usage-Based Pricing (Phase 3)

### Hybrid Model: Base + Overages

**Starter Plan: $99/month**
- Base includes: 60 hours automation, 1 agent
- Overages: $2/additional hour

**Professional Plan: $299/month**
- Base includes: 180 hours automation, 5 agents
- Overages: $1.50/additional hour, $50/additional agent

**Enterprise Plan: $999/month**
- Base includes: Unlimited hours, unlimited agents
- Dedicated infrastructure

**Why This Works:**
- 80% of users stay within base limits (predictable revenue)
- 20% power users pay for extra usage (margins improve)
- Aligns pricing with value delivered (more automation = more savings for customer)

---

## Competitive Positioning

### vs. Warmwind (Closest Competitor)

| Feature | AI CEO | Warmwind |
|---------|--------|----------|
| Pricing | $99-999/month | Unknown (stealth) |
| Intelligence Layer | ✅ Strategic AI CEO brain | ❌ Just task execution |
| Collective Learning | ✅ Cross-platform insights | ❌ Single-user learning |
| Universal Platform Support | ✅ Browser + Desktop + Legacy | ❌ Browser only |
| Phased Autonomy | ✅ Trust-building approach | ❌ Full autonomy or manual |

**Key Differentiator:** We're selling the *intelligence layer* that orchestrates agents, not just the execution layer. Our Strategic AI CEO Brain is the value—the VM automation is just the infrastructure.

---

## Revenue Projections

### Conservative Scenario (Optimized Infrastructure)

| Month | Users | Revenue | Costs | Profit | Margin |
|-------|-------|---------|-------|--------|--------|
| 3 | 20 | $4,980 | $1,958 | $3,022 | 61% |
| 6 | 50 | $12,450 | $3,558 | $8,892 | 71% |
| 12 | 150 | $37,350 | $8,358 | $28,992 | 78% |
| 24 | 500 | $124,500 | $23,558 | $100,942 | 81% |

**Assumptions:**
- 40% Starter, 40% Professional, 20% Enterprise mix
- Infrastructure optimization complete by Month 6
- 10% monthly churn
- No overage revenue (conservative)

### With Overage Revenue (Realistic)

| Month | Base Revenue | Overage Revenue | Total Revenue | Profit | Margin |
|-------|--------------|-----------------|---------------|--------|--------|
| 12 | $37,350 | $7,470 (20%) | $44,820 | $36,462 | 81% |
| 24 | $124,500 | $24,900 (20%) | $149,400 | $125,842 | 84% |

---

## Go-To-Market Strategy

### Months 1-3: Beta Waitlist
- **Pricing:** Early adopter discount: $49/month (50% off Starter)
- **Goal:** 20 paying users who provide feedback
- **Requirement:** Willing to provide testimonials + usage data

### Months 4-6: Public Launch
- **Pricing:** Full pricing ($99-999/month)
- **Goal:** 50 users, prove ROI case studies
- **Marketing:** "Replace your $50k/year SDR with a $99/month AI agent"

### Months 7-12: Scale
- **Pricing:** Introduce usage-based overages
- **Goal:** 150 users, optimize infrastructure
- **Focus:** Customer success (95%+ retention)

### Month 12+: Enterprise Focus
- **Pricing:** Custom enterprise plans ($5k-20k/month)
- **Goal:** 10 enterprise customers = $100k+ MRR
- **Offering:** Multi-seat, SOC2 compliance, dedicated GPUs

---

## Pricing Psychology

### Anchoring Strategy

**Positioning:**
1. **Show the employee cost first:** "$50,000/year SDR salary"
2. **Show our annual cost:** "$3,588/year (Professional plan)"
3. **Emphasize savings:** "Save $46,412/year per position"

**Result:** $299/month feels trivially cheap when anchored to $50k employee cost.

### Tiered Pricing Effects

**Why 3 Tiers Works:**
- **Starter ($99):** Decoy tier (makes Pro look like best value)
- **Professional ($299):** Target tier (most users land here)
- **Enterprise ($999):** Aspirational tier (signals scalability)

**Goldilocks Effect:** Most users choose middle option (Professional = $299/month).

---

## Key Metrics to Track

### Unit Economics
- **CAC (Customer Acquisition Cost):** Target <$1,000
- **LTV (Lifetime Value):** Target >$10,000 (28 months retention)
- **LTV:CAC Ratio:** Target >10:1

### Usage Metrics
- **Avg. active hours per user:** Tracks engagement
- **Agent deployment rate:** How many agents per user
- **Task success rate:** Quality metric (target 95%+)
- **Overage percentage:** % of users hitting usage limits

### Financial Health
- **Gross Margin:** Target 75%+ after optimization
- **Net Dollar Retention:** Target 120%+ (expansion revenue)
- **Cash Payback Period:** Target <6 months

---

## Conclusion

**Immediate Actions:**

1. ✅ **Update pricing page:** $99 / $299 / $999 pricing
2. ⏳ **Begin infrastructure optimization:** Serverless GPU migration
3. ⏳ **Build overage tracking:** Usage-based billing system
4. ⏳ **Create ROI calculator:** Show customer savings vs. employee cost

**Success Criteria:**

- **Month 6:** 50 users, positive unit economics
- **Month 12:** 150 users, 75% gross margin
- **Month 24:** 500 users, $100k+ MRR, acquisition offers

The revised pricing ($99-999) aligns with the massive value delivered (employee replacement) while giving us breathing room to optimize infrastructure costs. At scale with serverless GPUs and multi-tenant VMs, we achieve 75%+ margins—a SaaS company's dream.
