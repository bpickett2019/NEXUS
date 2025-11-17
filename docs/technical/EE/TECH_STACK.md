# AI CEO - Technical Architecture & Stack

**Last Updated:** 2025-11-15
**Version:** 3.1 - Updated for OmniParser + Qwen2.5-VL-7B + Claude Sonnet 4
**For:** Technical evaluators, implementation teams, and business stakeholders

---

## Table of Contents

1. [Executive Summary](#executive-summary)
2. [Why OS-Level Automation](#why-os-level-automation)
3. [Three Automation Paths](#three-automation-paths)
4. [Architecture Overview](#architecture-overview)
5. [Component Deep-Dive](#component-deep-dive)
6. [Verification & Reliability](#verification--reliability)
7. [Performance & Cost](#performance--cost)
8. [Test Strategy](#test-strategy)
9. [Risk Assessment](#risk-assessment)
10. [Development Roadmap](#development-roadmap)
11. [Appendices](#appendices)

---

## Executive Summary

AI CEO is an autonomous agent platform that automates business operations by controlling a **custom Linux desktop environment (AI CEO OS)** - enabling agents to work with web applications, desktop software, and legacy systems through **vision-guided OS-level automation**.

**Key Innovation:** Unlike browser-only automation tools (Puppeteer, Playwright), AI CEO provides **universal automation** - if a human can do it on a desktop, our agents can automate it.

**Three Automation Paths:**
1. **Web Automation** (Playwright + Browser-Use) - Fast, semantic control via DevTools Protocol
2. **Desktop Automation** (Wayland + ydotool + grim) - Universal coverage for any app
3. **Legacy Support** (Terminal + OCR) - Mainframes, green screens, proprietary systems

**Differentiators:**
- ✅ OS-level control = No CAPTCHAs, no rate limits, no browser detection
- ✅ 18,000+ Flatpak apps = Automate ANY desktop software
- ✅ Multi-model vision (73% cost savings) = Efficient + accurate
- ✅ Collective intelligence = Agents learn from thousands of businesses

---

## Why OS-Level Automation

### The Problem with Browser-Only Automation

| Capability | Browser-Only Tools | AI CEO (OS-Level) |
|------------|-------------------|-------------------|
| **Web apps** | ✅ Yes | ✅ Yes |
| **Desktop apps** (QuickBooks, Excel) | ❌ No | ✅ Yes |
| **Legacy terminals** (Mainframes) | ❌ No | ✅ Yes |
| **Communication tools** (Slack, Teams) | ⚠️ Web only | ✅ Desktop apps |
| **File management** | ❌ No | ✅ Yes |
| **Multi-app workflows** | ❌ No | ✅ Yes |
| **CAPTCHA handling** | ❌ Blocked | ✅ OS-level = undetectable |

### Real Business Impact

**Sales automation example:**
- Browser-only: Can automate LinkedIn (web) but NOT SalesForce Desktop, NOT QuickBooks, NOT Outlook Desktop
- AI CEO: Automates the ENTIRE workflow - LinkedIn → SalesForce → QuickBooks → Email → Calendar

**70% of business software runs as desktop applications** - browser automation can only handle 30% of real workflows.

---

## Three Automation Paths

### Decision Tree: Which Path for Which Application?

```
┌─────────────────────────────────────┐
│   Analyze Application Type          │
└─────────────────┬───────────────────┘
                  │
            ┌─────▼─────┐
            │  Is it a  │
            │  web app? │
            └─────┬─────┘
                  │
        ┌─────────┴─────────┐
        YES                  NO
        │                    │
┌───────▼────────┐     ┌────▼──────────┐
│ PATH 1: WEB    │     │ Check Desktop │
│ - Playwright   │     │ App Type      │
│ - Browser-Use  │     └────┬──────────┘
│ Latency: 100ms │          │
│ Success: 99.5% │   ┌──────┴───────┐
└────────────────┘   YES             NO
                     │               │
            ┌────────▼────────┐ ┌───▼────────┐
            │ PATH 2: DESKTOP │ │PATH 3:     │
            │ - ydotool+grim  │ │LEGACY      │
            │ - KWin          │ │- OCR+Vision│
            │ - AT-SPI        │ │- Terminal  │
            │ Latency: 500ms  │ │Lat: 1500ms │
            │ Success: 90-95% │ │Succ: 85-90%│
            └─────────────────┘ └────────────┘
```

### Path 1: Web Automation (Fast Path)

**Technology Stack:**
- **Playwright** - Browser DevTools Protocol (CDP)
- **Browser-Use** - High-level browser automation library
- **Chromium/Firefox** - Browser engines

**How it Works:**
```python
# Semantic control via DOM
button = await page.query_selector('button[aria-label="Submit"]')
await button.click()  # Latency: ~50ms
```

**Performance:**
- Latency: 100-300ms per action
- Success Rate: 99.5% (DOM-based, reliable)
- Cost: Minimal (local execution)

**Use Cases:**
- Gmail, Google Sheets, Salesforce web
- Any modern web application with accessible DOM

---

### Path 2: Desktop Automation (Universal Path)

**Technology Stack:**
- **grim** - Wayland screenshot capture (<10ms)
- **ydotool** - Wayland input injection (mouse/keyboard)
- **KWin scripts** - Window management
- **OmniParser** - Fast UI element detection (CPU-based, ~10ms)
- **Qwen2.5-VL-7B** - Vision-language model for action prediction (200ms with vLLM)
- **AT-SPI** - Accessibility API fallback (Qt/GTK apps)

**How it Works:**
```python
# Vision-guided automation with OmniParser + Qwen
screenshot = await grim.capture()  # 10ms
parsed = await omniparser.parse_screen(screenshot)  # 10ms - fast UI detection
elements = await qwen_vl.analyze_ui(screenshot, parsed)  # 200ms with vLLM
submit_btn = elements.find(label="Submit", type="button")

# Execute with verification
await ydotool.click(submit_btn.x, submit_btn.y)  # 50ms
await asyncio.sleep(0.5)  # Wait for UI transition

# Verify success
after = await grim.capture()
success = await qwen_vl.verify_transition(screenshot, after, expected="Form submitted")
```

**Performance:**
- Latency: 220-500ms per action (OmniParser 10ms + Qwen 200ms)
- Success Rate: 90-95% (with verification retry)
- Cost: $0.02 per vision call (self-hosted vLLM, 50 agents per GPU)

**Use Cases:**
- Desktop applications: LibreOffice, QuickBooks Desktop, Slack, Teams
- 18,000+ Flatpak apps from Flathub
- Proprietary software without APIs

**Fallback Strategy:**
1. **Primary:** Vision-guided pixel control (ydotool + OmniParser + Qwen2.5-VL-7B)
2. **Fallback:** AT-SPI accessibility API (for GTK/Qt apps)
3. **Last Resort:** XWayland compatibility layer (for X11-only apps)

---

### Path 3: Legacy System Automation (Specialized Path)

**Technology Stack:**
- **Terminal emulation** (Alacritty, Konsole)
- **OCR** (Tesseract + custom training)
- **Qwen2.5-VL** - Document understanding
- **SSH/Telnet** - Protocol handling

**How it Works:**
```python
# OCR-based terminal automation
screenshot = await grim.capture_terminal()
text = await tesseract.ocr(screenshot, mode="terminal")
cursor_pos = await qwen_vl.find_cursor_position(screenshot)

# Type command at correct position
await ydotool.type_text("SELECT * FROM ACCOUNTS WHERE...")
await ydotool.press("Enter")
```

**Performance:**
- Latency: 1000-3000ms per action (OCR + verification)
- Success Rate: 85-90% (terminal ambiguity challenges)
- Cost: $0.08 per OCR call

**Use Cases:**
- Mainframes (IBM 3270, AS/400)
- Green screen terminals
- SSH-based legacy systems
- Custom proprietary terminals

---

## Architecture Overview

```
┌─────────────────────────────────────────────────────────────────────────┐
│                         USER (Web Dashboard)                             │
│  Next.js 14 + Tailwind CSS + shadcn/ui + Embedded noVNC Client         │
└──────────────────────────┬──────────────────────────────────────────────┘
                           │ HTTPS + WebSocket (VNC Streaming)
                           ↓
┌─────────────────────────────────────────────────────────────────────────┐
│                      CONTROL PLANE (FastAPI)                             │
│  • Tenant Management      • Agent Orchestration   • Billing (Stripe)   │
│  • Port.io Integration    • WebSocket Server      • Auth (Auth0)        │
└──────────────────────────┬──────────────────────────────────────────────┘
                           │
                           ├─────────────────┐
                           ↓                 ↓
┌────────────────────────────────┐  ┌──────────────────────────────────┐
│  TENANT VMs (Hetzner CX21)     │  │  AI INFERENCE SERVERS            │
│  ┌──────────────────────────┐  │  │  ┌────────────────────────────┐ │
│  │   AI CEO OS (Ubuntu 22.04)│  │  │  │  OmniParser (CPU)          │ │
│  │   ├─ KWin + Wayland      │  │  │  │  • Hetzner CCX22 CPU       │ │
│  │   ├─ Plasma Desktop      │  │  │  │  • No GPU needed           │ │
│  │   ├─ Flatpak Apps:       │  │  │  │  • 10ms latency            │ │
│  │   │  • Firefox ESR       │  │  │  │  • UI element detection    │ │
│  │   │  • Chromium          │  │  │  └────────────────────────────┘ │
│  │   │  • LibreOffice       │  │  │  ┌────────────────────────────┐ │
│  │   │  • Slack, Teams      │  │  │  │  Qwen2.5-VL-7B (Vision)    │ │
│  │   │  • VS Code           │  │  │  │  • Hetzner CCX43 L40S GPU  │ │
│  │   ├─ wayvnc (VNC Server) │  │  │  │  • vLLM (50 agents/GPU)    │ │
│  │   ├─ Agent Daemon:       │  │  │  │  • 200ms latency           │ │
│  │   │  • grim (screenshots)│←─┼──┼──│  • Action prediction       │ │
│  │   │  • ydotool (input)   │  │  │  └────────────────────────────┘ │
│  │   │  • KWin scripts      │  │  │  ┌────────────────────────────┐ │
│  │   │  • Playwright        │  │  │  │  Claude Sonnet 4 (API)     │ │
│  │   └─ MCP Servers         │  │  │  │  • Strategic brain         │ │
│  └──────────────────────────┘  │  │  │  • McKinsey analysis       │ │
└────────────────────────────────┘  │  │  • Business insights       │ │
                                    │  │  • Conversation mode       │ │
                                    │  │  • $3.83/agent/month       │ │
                                    │  └────────────────────────────┘ │
                                    └──────────────────────────────────┘
```

---

## Intelligence Architecture: From Business Goals to Button Clicks

**Critical Understanding:** The previous sections describe the **execution layer** (how to click buttons). This section describes the **intelligence layers** that determine **WHAT** to click and **WHY**.

### The 4-Layer Hierarchy

```
┌─────────────────────────────────────────────────────────────┐
│ Layer 1: Business Intelligence (Strategic)                │
│ ┌─────────────────────────────────────────────────────┐   │
│ │ Claude Sonnet 4 API + MCP Data Connectors         │   │
│ │ Input: Business state (invoices, emails, CRM)      │   │
│ │ Output: Prioritized actions with justification     │   │
│ └─────────────────────────────────────────────────────┘   │
└──────────────────────┬──────────────────────────────────────┘
                       │ "Collect $15K from Acme Corp (priority 1)"
┌──────────────────────▼──────────────────────────────────────┐
│ Layer 2: Task Decomposition (Tactical)                     │
│ ┌─────────────────────────────────────────────────────┐   │
│ │ Workflow Templates + Qwen2.5-VL-7B Planning       │   │
│ │ Input: High-level action                            │   │
│ │ Output: Task sequence from Pinecone catalog         │   │
│ └─────────────────────────────────────────────────────┘   │
└──────────────────────┬──────────────────────────────────────┘
                       │ [query_invoice, draft_email, send, log]
┌──────────────────────▼──────────────────────────────────────┐
│ Layer 3: Application Knowledge (Operational)               │
│ ┌─────────────────────────────────────────────────────┐   │
│ │ Pinecone ApplicationCatalog + DesktopPattern       │   │
│ │ Input: App-specific task                            │   │
│ │ Output: Step-by-step UI navigation                  │   │
│ └─────────────────────────────────────────────────────┘   │
└──────────────────────┬──────────────────────────────────────┘
                       │ "Click Customers → Search → Select Invoice"
┌──────────────────────▼──────────────────────────────────────┐
│ Layer 4: Vision + Planning + Execution (Execution)         │
│ ┌─────────────────────────────────────────────────────┐   │
│ │ OmniParser + Qwen2.5-VL-7B + ydotool + grim + KWin │   │
│ │ Input: UI action ("click Customers")                │   │
│ │ Output: Pixel coords + mouse click + verification   │   │
│ └─────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────┘
```

### Layer 1: Business Intelligence Engine

**Purpose:** Analyze business data to answer "What should I work on?"

**Implementation:**
```python
class BusinessIntelligenceEngine:
    """Analyzes business state and identifies high-value actions"""

    def __init__(self):
        self.strategic_brain = ClaudeSonnet4()  # API-based strategic reasoning
        self.mcp_quickbooks = MCPQuickBooksConnector()
        self.mcp_gmail = MCPGmailConnector()
        self.mcp_crm = MCPCRMConnector()

    async def analyze_collections_priorities(self) -> List[Action]:
        # 1. Gather business data via MCP
        invoices = await self.mcp_quickbooks.get_overdue_invoices()
        customer_history = await self.mcp_crm.get_payment_patterns()
        past_emails = await self.mcp_gmail.search_collections_emails()

        # 2. Analyze with business context
        analysis_prompt = f"""
        You are an AR collections specialist analyzing overdue accounts.

        Overdue Invoices:
        {json.dumps(invoices, indent=2)}

        Customer Payment History:
        {json.dumps(customer_history, indent=2)}

        Recent Collection Attempts:
        {json.dumps(past_emails, indent=2)}

        Prioritize collection actions based on:
        - Amount owed (higher = more urgent)
        - Days overdue (>60 = critical, 30-60 = important, <30 = normal)
        - Customer lifetime value (high-value customers = gentle approach)
        - Payment history (chronic late vs one-time issue)
        - Previous collection attempts (don't spam, escalate if ignored)

        Output top 5 actions in JSON:
        {{
          "priority": 1-5,
          "customer": "company name",
          "invoice_id": "INV-xxxxx",
          "amount": dollar amount,
          "days_overdue": number,
          "recommended_action": "friendly_email|firm_email|phone_call|escalate",
          "rationale": "brief explanation",
          "estimated_recovery_probability": 0.0-1.0
        }}
        """

        response = await self.strategic_brain.generate(
            prompt=analysis_prompt,
            temperature=0.3,  # More deterministic for business decisions
            max_tokens=2000
        )

        return json.loads(response)
```

**Data Sources (via MCP):**
- QuickBooks: Invoice data, customer accounts, payment history
- Gmail: Past email communications, response rates
- CRM: Customer relationship data, lifetime value, notes
- Port.io: MoneyMetrics, BusinessProblem blueprints

---

### Layer 2: Task Decomposition Engine

**Purpose:** Break "collect payment" into executable steps

**Workflow Template Storage (Port.io DesktopPattern):**
```yaml
pattern_id: "collections_email_friendly"
category: "accounts_receivable"
description: "Send friendly payment reminder for overdue invoice"
success_rate: 0.87  # Learned from 1,247 executions across users
avg_duration_seconds: 142

parameters:
  - name: invoice_id
    type: string
    required: true
  - name: customer_email
    type: string
    required: true
  - name: tone
    type: enum
    values: [friendly, firm, urgent]
    default: friendly

task_sequence:
  - task_id: "query_invoice"
    app: "quickbooks_desktop"
    action: "get_invoice_details"
    params:
      invoice_id: "{invoice_id}"
    output_var: "invoice_data"
    estimated_duration_ms: 3200

  - task_id: "check_email_history"
    app: "gmail"
    action: "search_emails"
    params:
      to: "{customer_email}"
      subject_contains: "{invoice_data.invoice_number}"
      date_range: "last_90_days"
    output_var: "past_communications"
    estimated_duration_ms: 1800

  - task_id: "draft_email"
    app: "gmail"
    action: "compose_email"
    params:
      to: "{customer_email}"
      subject: "Payment Reminder: Invoice {invoice_data.invoice_number}"
      body_template: "collections_{tone}"
      template_variables:
        customer_name: "{invoice_data.customer_name}"
        invoice_number: "{invoice_data.invoice_number}"
        invoice_date: "{invoice_data.date}"
        amount_due: "{invoice_data.amount}"
        days_overdue: "{invoice_data.days_overdue}"
      attachments:
        - type: "pdf"
          source: "{invoice_data.pdf_path}"
    output_var: "draft_email"
    estimated_duration_ms: 2500

  - task_id: "send_email"
    app: "gmail"
    action: "send_draft"
    params:
      draft_id: "{draft_email.id}"
    require_human_approval: true  # MVP: Human-in-loop
    estimated_duration_ms: 500

  - task_id: "log_activity"
    app: "crm"
    action: "create_activity_log"
    params:
      customer_id: "{invoice_data.customer_id}"
      activity_type: "collections_email_sent"
      notes: "Sent {tone} payment reminder for {invoice_data.amount}"
      next_followup_date: "{calc_next_followup(days_overdue)}"
    estimated_duration_ms: 1200

error_handling:
  - error_type: "invoice_not_found"
    action: "escalate_to_human"
    message: "Cannot find invoice {invoice_id} in QuickBooks"

  - error_type: "email_send_failed"
    action: "retry"
    max_retries: 2
    fallback: "escalate_to_human"
```

**Dynamic Planning (No Template Exists):**
```python
async def decompose_novel_task(self, high_level_goal: str) -> List[Task]:
    """Use LLM reasoning when no workflow template exists"""

    prompt = f"""
    You are a task planning agent. Break down this high-level goal into executable steps.

    Goal: {high_level_goal}

    Available applications: QuickBooks Desktop, Gmail, Outlook, Excel, CRM
    Available actions per app:
    - QuickBooks: get_invoice, create_invoice, get_customer, export_report
    - Gmail: send_email, search_emails, get_thread
    - (etc.)

    Output a task sequence in JSON:
    [
      {{
        "task_id": "unique_id",
        "app": "application_name",
        "action": "action_name",
        "params": {{"param1": "value1"}},
        "depends_on": ["task_id"]
      }},
      ...
    ]
    """

    response = await self.planning_llm.generate(prompt, temperature=0.5)
    tasks = json.loads(response)

    # Save successful novel workflows to Port.io for future use
    await self.save_workflow_template(high_level_goal, tasks)

    return tasks
```

---

### Layer 3: Application Knowledge Base

**Purpose:** Store "how to navigate QuickBooks" knowledge learned from all users

**Port.io ApplicationCatalog Blueprint:**
```yaml
app_id: "quickbooks_desktop_2024"
app_name: "QuickBooks Desktop"
version: "2024"
install_method: "flatpak"
flatpak_id: "com.intuit.QuickBooks"

common_actions:
  get_invoice_details:
    description: "Navigate to specific invoice and extract data"
    success_rate: 0.94  # From 1,247 successful executions
    avg_latency_ms: 3200
    ui_navigation_steps:
      - step: "click_customers_menu"
        type: "click"
        target:
          selector: "button[aria-label='Customers']"
          visual_landmark: "Top menu bar, third item from left"
          keyboard_shortcut: "Alt+C"
          fallback: "vision_search_text('Customers')"
        coordinates_learned:
          x: 245
          y: 42
          confidence: 0.92

      - step: "click_customer_center"
        type: "click"
        target:
          selector: "menuitem[text='Customer Center']"
          visual_landmark: "First item in Customers dropdown"
        wait_condition:
          type: "window_title_contains"
          value: "Customer Center"

      - step: "search_customer"
        type: "type"
        target:
          selector: "input[placeholder='Search']"
          keyboard_shortcut: "Ctrl+F"
        input_value: "{customer_name}"

      - step: "select_invoices_tab"
        type: "click"
        target:
          selector: "tab[text='Invoices']"
          visual_landmark: "Tab bar below customer details"

      - step: "open_invoice"
        type: "double_click"
        target:
          selector: "row[invoice_id='{invoice_id}']"
          visual_landmark: "Invoice list grid"

    data_extraction:
      invoice_number:
        field: "input[name='invoice_number']"
        type: "text"
      invoice_date:
        field: "input[name='invoice_date']"
        type: "date"
      amount_due:
        field: "input[name='total']"
        type: "currency"
      customer_email:
        field: "input[name='email']"
        type: "email"

    learned_patterns:
      - pattern: "If search returns no results, check spelling"
      - pattern: "Wait 500ms after clicking Customers for menu to appear"
      - pattern: "Invoice list may be paginated, check for 'Next' button"
```

**Collective Intelligence Learning:**
```python
async def learn_from_execution(
    self,
    app: str,
    action: str,
    execution_result: ExecutionResult
):
    """Update application knowledge based on successful/failed executions"""

    pattern = await port.get_application_pattern(app, action)

    # Update success rate
    pattern.total_executions += 1
    if execution_result.success:
        pattern.successful_executions += 1

    pattern.success_rate = (
        pattern.successful_executions / pattern.total_executions
    )

    # Learn new UI coordinates if changed
    if execution_result.ui_coordinates_used:
        pattern.learned_coordinates.append({
            "x": execution_result.x,
            "y": execution_result.y,
            "confidence": execution_result.vision_confidence,
            "timestamp": datetime.now()
        })

    # Update average latency
    pattern.avg_latency_ms = (
        (pattern.avg_latency_ms * (pattern.total_executions - 1) +
         execution_result.latency_ms) /
        pattern.total_executions
    )

    # Save updated pattern to Port.io
    await port.update_entity(
        blueprint="applicationCatalog",
        identifier=pattern.id,
        properties=pattern.dict()
    )
```

---

### Layer 4: Vision + Planning + Execution

**(Already documented in "Three Automation Paths" section)**

This layer receives specific UI actions from Layer 3 (e.g., "click Customers menu") and executes them using vision-guided automation.

---

## Complete Integration Example

**User says:** "Help me collect overdue payments"

**System executes all 4 layers:**

```python
# ═══════════════════════════════════════════════════════
# LAYER 1: Business Intelligence
# ═══════════════════════════════════════════════════════
business_engine = BusinessIntelligenceEngine()
priorities = await business_engine.analyze_collections_priorities()
# Returns: [
#   {priority: 1, customer: "Acme Corp", invoice_id: "INV-12345",
#    amount: 15000, action: "friendly_email", probability: 0.85},
#   ...
# ]

# ═══════════════════════════════════════════════════════
# LAYER 2: Task Decomposition
# ═══════════════════════════════════════════════════════
top_action = priorities[0]
workflow = await port.get_workflow_template("collections_email_friendly")
tasks = workflow.instantiate(
    invoice_id=top_action["invoice_id"],
    customer_email="billing@acmecorp.com",
    tone="friendly"
)
# Returns: [
#   {task_id: "query_invoice", app: "quickbooks", action: "get_invoice_details"},
#   {task_id: "draft_email", app: "gmail", action: "compose_email"},
#   {task_id: "send_email", app: "gmail", action: "send_draft"},
#   {task_id: "log_activity", app: "crm", action: "create_activity_log"}
# ]

# ═══════════════════════════════════════════════════════
# LAYER 3: Application Knowledge
# ═══════════════════════════════════════════════════════
for task in tasks:
    app_knowledge = await port.get_application_pattern(
        app=task["app"],
        action=task["action"]
    )
    # Returns: {
    #   ui_navigation_steps: [
    #     {step: "click_customers_menu", target: {...}, coordinates: {x: 245, y: 42}},
    #     {step: "search_customer", target: {...}, input: "{customer_name}"},
    #     ...
    #   ]
    # }

    # ═══════════════════════════════════════════════════════
    # LAYER 4: Vision + Execution
    # ═══════════════════════════════════════════════════════
    for ui_step in app_knowledge.ui_navigation_steps:
        # Path 2: Desktop Automation (Vision-guided)
        screenshot = await grim.capture()
        ui_analysis = await qwen_vl.analyze(screenshot, ui_step.target)
        action_plan = await llama_70b.plan_action(ui_analysis, ui_step)
        success = await execute_with_verification(action_plan)

        if success:
            await learn_from_execution(task.app, task.action, execution_result)
```

---

## Component Deep-Dive

### 5.1. AI CEO OS (Custom Linux Distribution)

**Base System:**
- **Distribution:** Ubuntu 22.04 LTS (stable, enterprise-grade base)
- **Kernel:** Linux 5.15 LTS with Wayland support
- **Init System:** systemd
- **Package Manager:** apt (system) + Flatpak (applications)

**Desktop Environment:**
```yaml
Display Protocol: Wayland (NOT X11)
  - Modern, secure
  - Better performance
  - Prevents keylogger attacks

Window Manager: KWin
  - KDE's mature compositor
  - Excellent Wayland support
  - Scriptable via JavaScript

Desktop: Plasma Desktop (minimal)
  - Dolphin file manager
  - Konsole terminal
  - System settings
```

**Automation Stack:**
```yaml
Screenshot Capture:
  - Tool: grim + slurp
  - Protocol: Wayland screencopy
  - Format: PNG → base64 → vision models
  - Speed: <10ms capture time

Input Injection:
  - Tool: ydotool
  - Protocol: Wayland uinput
  - Capabilities: Mouse (absolute/relative), keyboard, touch
  - Compatibility: Works with ALL Wayland apps

VNC Streaming:
  - Server: wayvnc
  - Protocol: RFB (VNC) over WebSocket
  - Client: noVNC (browser-based)
  - Compression: H.264 hardware encoding when available

Window Management:
  - Tool: KWin scripts (JavaScript)
  - Capabilities: Window positioning, focus, virtual desktops
  - Automation: Headless operation without user interaction
```

**Application Delivery:**
```yaml
Flatpak:
  - Repository: Flathub (18,000+ apps)
  - Benefits:
    - Sandboxed execution
    - Dependency isolation
    - Automatic updates
    - Consistent across distros

Pre-installed Apps:
  - Firefox ESR (web automation)
  - Chromium (backup browser)
  - Alacritty (terminal)
  - Dolphin (file manager)

On-Demand Apps:
  - LibreOffice, OnlyOffice
  - Slack, Discord, Teams (Flatpak)
  - Zoom, Thunderbird
  - QuickBooks (custom integration)
  - VS Code, development tools
```

**Security:**
```yaml
VM Isolation:
  - Per-tenant VMs (Hetzner CX21)
  - Encrypted storage (LUKS)
  - No GPU passthrough (models on separate servers)

Wayland Security:
  - Screen isolation prevents app spying
  - Input isolation prevents keyloggers
  - Better than X11's shared memory model

AppArmor Profiles:
  - MCP server restrictions
  - File system access control
  - Network access limits
```

---

### 2. Agent Daemon (Python)

**Core Components:**

```python
class AICEOAgent:
    """Main agent control loop running in AI CEO OS"""

    def __init__(self):
        self.vision_orchestrator = VisionOrchestrator()
        self.wayland_capture = WaylandScreenCapture()  # grim wrapper
        self.wayland_input = WaylandInput()            # ydotool wrapper
        self.kwin_manager = KWinWindowManager()
        self.flatpak_manager = FlatpakManager()
        self.mcp_servers = MCPServerManager()
        self.control_plane = ControlPlaneClient()

    async def execute_task(self, task: Task):
        """Main execution loop"""
        for step in range(max_steps):
            # 1. Capture current state
            screenshot = await self.wayland_capture.capture()

            # 2. Analyze with vision model
            vision_result = await self.vision_orchestrator.analyze_ui(
                screenshot,
                task.description
            )

            # 3. Plan next action
            action = await self.control_plane.plan_action(
                vision_result,
                task.context
            )

            # 4. Execute action
            if action.type == "click":
                await self.wayland_input.click(action.x, action.y)
            elif action.type == "type":
                await self.wayland_input.type_text(action.text)
            elif action.type == "open_app":
                await self.flatpak_manager.ensure_app_available(action.app)
                await self.kwin_manager.launch_app(action.app)

            # 5. Verify success
            await asyncio.sleep(0.5)  # Wait for UI update
            after_screenshot = await self.wayland_capture.capture()
            success = await self.vision_orchestrator.verify_action(
                screenshot,
                after_screenshot,
                action.expected_change
            )

            if success:
                await self.control_plane.report_milestone(task.id, step)
            else:
                # Error recovery
                await self.control_plane.request_replanning(task.id, step)
```

**Integration Points:**

```yaml
WebSocket Connection to Control Plane:
  - Real-time bidirectional communication
  - Task assignment from Port.io webhooks
  - Milestone reporting
  - Error reporting

Port.io API Integration:
  - Query DesktopPattern catalog
  - Download ApplicationCatalog
  - Check AgentCoordination
  - Update MoneyMetrics

GPU Inference Servers:
  - HTTP/2 connections to vLLM endpoints
  - Load balancing across ScreenAI/Qwen/Molmo
  - Automatic retries with exponential backoff
```

---

### 3. Simplified Vision Stack (OmniParser + Qwen2.5-VL-7B)

**Architecture:**

```python
class VisionOrchestrator:
    """Two-stage vision pipeline: OmniParser → Qwen2.5-VL-7B"""

    def __init__(self):
        self.omniparser = OmniParserClient("http://cpu-server:8000")  # CPU-based
        self.qwen_vl = QwenVLClient("http://gpu-server:8001")  # vLLM on L40S GPU
        self.claude = ClaudeSonnet4Client()  # Strategic brain (API)

    async def analyze_ui(self, screenshot: bytes, task_description: str):
        """Two-stage analysis: fast parsing + intelligent action prediction"""

        # Stage 1: OmniParser - Fast UI element detection (10ms)
        parsed_elements = await self.omniparser.parse_screen(screenshot)
        # Returns: {buttons: [...], inputs: [...], text_fields: [...]}

        # Stage 2: Qwen2.5-VL-7B - Action prediction with context (200ms)
        action = await self.qwen_vl.predict_action(
            screenshot=screenshot,
            parsed_elements=parsed_elements,
            task=task_description
        )

        return action
```

**Performance:**

| Component | Purpose | Latency | Infrastructure | Cost per Action |
|-----------|---------|---------|----------------|-----------------|
| OmniParser | UI element detection | 10ms | CPU (Hetzner CCX22) | Included in infra |
| Qwen2.5-VL-7B | Action prediction | 200ms | GPU (vLLM, 50 agents/GPU) | $0.02 |
| Claude Sonnet 4 | Strategic brain | 500ms | API (text-only) | $0.01 per conversation |
| **Total** | **Complete workflow** | **220ms** | **Self-hosted + API** | **$0.02/action** |

**Cost Savings:** 75% cheaper than previous multi-model approach ($0.02 vs $0.08)

---

### 4. Control Plane (FastAPI Backend)

**Tech Stack:**
```yaml
Framework: FastAPI 0.104+
  - Async/await support
  - WebSocket server
  - OpenAPI docs
  - Type validation (Pydantic)

Database: PostgreSQL 15
  - User accounts
  - Subscription management
  - Agent tasks
  - Audit logs

Cache: Redis 7
  - Session management
  - Rate limiting
  - WebSocket connection tracking
  - Pattern caching

Queue: Celery + Redis
  - VM provisioning
  - Model inference (when serverless)
  - Background jobs

Auth: Auth0 / Supabase
  - OAuth 2.0
  - JWT tokens
  - Role-based access control

Billing: Stripe
  - Subscriptions ($99/$299/$999)
  - Usage-based overages
  - Invoice generation

Monitoring:
  - Prometheus (metrics)
  - Grafana (dashboards)
  - Loki (logs)
  - Sentry (errors)
```

**API Endpoints:**

```python
# Tenant Management
POST   /api/v1/tenants/                    # Create new tenant
GET    /api/v1/tenants/{id}                # Get tenant details
PUT    /api/v1/tenants/{id}                # Update tenant
DELETE /api/v1/tenants/{id}                # Delete tenant

# Agent Management
POST   /api/v1/agents/                     # Deploy new agent
GET    /api/v1/agents/{id}                 # Get agent status
POST   /api/v1/agents/{id}/tasks           # Assign task
GET    /api/v1/agents/{id}/vnc-url         # Get VNC streaming URL

# Port.io Integration
GET    /api/v1/catalog/desktop-patterns    # Query DesktopPattern
GET    /api/v1/catalog/applications        # Query ApplicationCatalog
POST   /api/v1/catalog/patterns            # Create new pattern

# WebSocket
WS     /ws/agent/{id}                      # Bidirectional agent communication
WS     /ws/dashboard/{tenant_id}           # Real-time dashboard updates
```

---

### 5. Web Dashboard (Next.js Frontend)

**Tech Stack:**
```yaml
Framework: Next.js 14 (App Router)
  - Server-side rendering
  - API routes
  - Streaming

Styling:
  - Tailwind CSS 3.4
  - shadcn/ui components
  - Radix UI primitives

State Management:
  - Zustand (lightweight)
  - TanStack Query (server state)

VNC Client:
  - noVNC (JavaScript VNC client)
  - Canvas-based rendering
  - H.264 video decoding
  - Touch/mouse/keyboard events
```

**Key Features:**

```tsx
// Dashboard with embedded VNC viewer
export default function AgentDashboard() {
  return (
    <div className="grid grid-cols-2 gap-4">
      {/* Left: Agent Desktop (VNC Viewer) */}
      <div className="col-span-1">
        <VNCViewer
          url={agent.vncUrl}
          width={1920}
          height={1080}
          viewOnly={false}  // Allow user interaction
        />
      </div>

      {/* Right: Agent Status */}
      <div className="col-span-1">
        <AgentStatus agent={agent} />
        <TaskTimeline tasks={agent.tasks} />
        <MoneyMetrics metrics={agent.moneyMetrics} />
      </div>
    </div>
  )
}
```

---

### 6. AI Inference Infrastructure

**MVP (Self-Hosted vLLM on Hetzner):**
```yaml
Provider: Hetzner
Deployment: Dedicated GPU servers with vLLM

Servers:
  cpu-server (OmniParser):
    specs: CCX22 (4 vCPU, 16GB RAM)
    model: OmniParser (CPU-based)
    cost: $43/month (shared with orchestration)
    capacity: 50+ agents

  gpu-server (Qwen2.5-VL-7B):
    specs: CCX43 (L40S 48GB GPU)
    model: Qwen2.5-VL-7B via vLLM
    cost: $190/month
    capacity: 50 agents per server
    latency: 200ms with vLLM batching

  strategic-brain (Claude Sonnet 4):
    deployment: Anthropic API
    usage: ~100 conversations/agent/month
    cost: $3.83/agent/month
    latency: 500ms average

Total for 50 agents: $3,800/month GPU + $425/month CPU = $4,225/month
Per-agent cost: $3.80 (GPU) + $4.35 (VM) + $3.83 (Claude) = $11.98/month
```

**Optimized (Month 6+):**
```yaml
Optimizations:
  - Multi-GPU servers: 4x L40S per CCX63 = 200 agents/server
  - Intelligent batching: Increase agents per GPU from 50 → 70
  - API cost reduction: Optimize Claude prompt lengths

Cost Structure (1000 agents):
  GPU servers: 14x CCX43 @ $190 = $2,660/month
  CPU orchestration: 20x CCX22 @ $43 = $860/month
  Claude API: 1000 agents × $3.83 = $3,830/month
  Total: $7,340/month for 1000 agents = $7.34/agent

Savings vs MVP: 39% reduction ($11.98 → $7.34)
```

---

### 7. VM Hosting Infrastructure

**Current (MVP):**
```yaml
Provider: Hetzner
Location: EU (Nuremberg)
VM Type: CX21
  - 2 vCPU (AMD EPYC)
  - 4 GB RAM
  - 40 GB NVMe SSD
  - 1 Gbit/s network
  - Cost: €3.29/month per VM ($3.50)

Deployment: 1 VM per tenant
Orchestration: Manual provisioning via API
```

**Optimized (Month 6):**
```yaml
Orchestration: Kubernetes + KubeVirt
Deployment: 3 tenants per VM (multi-tenant)

StatefulSet:
  replicas: auto-scale based on demand
  resources:
    memory: 10Gi per tenant
    cpu: 2.5 per tenant

Cost per tenant: €9/month (67% reduction)
```

---

### 8. Port.io Integration

**Blueprints:**
```yaml
Core Entities:
  - Tenant: Subscription tier, agents, money metrics
  - Agent: Type, status, platform, success rate, VM ID
  - AgentTask: Status, milestones, execution time
  - BusinessProblem: Severity, financial impact, solved by agent

Collective Intelligence:
  - DesktopPattern: App, action sequence, wayland coords, KWin rules
  - ApplicationCatalog: Flatpak ID, use cases, success rates
  - LegacySystemPattern: System type, OCR patterns, SSH config
  - VNCOptimization: Bandwidth, compression, quality settings

Self-Learning:
  - AgentScorecard: Performance rules, auto-remediation
  - Experiment: A/B variants, results, collective learning
```

**API Integration:**
```python
# Query patterns before execution
patterns = await port.query_entities(
    blueprint="desktopPattern",
    filters={
        "app_name": "firefox",
        "action_type": "email_send",
        "success_rate": {"$gte": 0.90}
    },
    sort=[{"success_rate": "desc"}]
)

# Create new pattern after discovery
await port.create_entity(
    blueprint="desktopPattern",
    properties={
        "app_name": "quickbooks",
        "action_sequence": ["File", "Export", "Invoices"],
        "success_rate": 0.98,
        "wayland_coordinates": [[100, 50], [150, 200]],
        "kwin_window_rules": "windowrole=export"
    }
)
```

---

## Verification & Reliability

### Multi-Layer Verification Strategy

**Problem:** Vision-guided automation has inherent race conditions - UI state can change between screenshot and action execution.

**Solution:** Three-layer verification prevents catastrophic failures:

#### Layer 1: Pre-Action Verification

```python
async def safe_click(x: int, y: int, expected_element: str):
    """Safe click with pre-verification"""

    # 1. Freeze UI updates temporarily (KWin)
    await kwin.disable_window_updates(window_id)

    # 2. Verify element still exists at coordinates
    fresh_screenshot = await grim.capture()
    verification = await qwen_vl.verify_element(
        fresh_screenshot,
        expected_element,
        tolerance_px=10
    )

    if not verification.found:
        # Element moved! Re-locate before clicking
        new_coords = await qwen_vl.find_element(fresh_screenshot, expected_element)
        x, y = new_coords

    # 3. Execute click
    await ydotool.click(x, y)

    # 4. Re-enable updates
    await kwin.enable_window_updates(window_id)
```

#### Layer 2: Semantic Anchoring (Preferred Over Pixels)

For modern apps with accessibility APIs, use semantic element identification instead of pixel coordinates:

```python
# ❌ BAD: Pixel-based (fragile)
await ydotool.click(450, 320)  # What if page scrolls?

# ✅ GOOD: Semantic-based (robust)
submit_button = await at_spi.find_element(role="button", name="Submit")
coords = await at_spi.get_coordinates(submit_button)
await ydotool.click(*coords)  # Automatically handles scrolling
```

**Semantic anchoring available for:**
- Web apps (Playwright DOM selectors)
- Qt apps (AT-SPI accessibility tree)
- GTK apps (AT-SPI accessibility tree)

#### Layer 3: Post-Action Verification

```python
# Before action
state_before = {
    "screenshot": await grim.capture(),
    "url": await browser.get_url() if web_app else None,
    "focused_window": await kwin.get_active_window()
}

# Execute action
await ydotool.click(x, y)
await asyncio.sleep(0.5)  # Wait for UI transition

# After action
state_after = {
    "screenshot": await grim.capture(),
    "url": await browser.get_url() if web_app else None,
    "focused_window": await kwin.get_active_window()
}

# Verification via vision model
success = await qwen_vl.verify_state_transition(
    state_before,
    state_after,
    expected_change="Form submitted, confirmation page loaded"
)

if not success:
    # Failure! Trigger error recovery
    await planning_llm.replan(context=state_after)
```

### Confidence Thresholds & Error Handling

| Confidence Level | Action | Rationale |
|-----------------|--------|-----------|
| **0.99+** | Auto-execute | High confidence, low risk |
| **0.90-0.99** | Execute + immediate verification | Medium confidence, verify success |
| **0.80-0.90** | Request human approval | Low confidence, pause for review |
| **<0.80** | Fail fast, escalate | Too ambiguous, human needed |

### Error Recovery Decision Tree

```
┌──────────────────────────┐
│   Action Failed          │
└───────────┬──────────────┘
            │
      ┌─────▼──────┐
      │ Retry with │
      │ verification│
      └─────┬──────┘
            │
    ┌───────▼────────┐
    │  Success?      │
    └───────┬────────┘
            │
   ┌────────┴─────────┐
   YES               NO
   │                 │
┌──▼──┐      ┌───────▼────────┐
│Done │      │ Try Alternative│
└─────┘      │ Strategy       │
             └───────┬────────┘
                     │
            ┌────────▼─────────┐
            │ Web → AT-SPI     │
            │ Desktop → OCR    │
            │ Legacy → Manual  │
            └────────┬─────────┘
                     │
            ┌────────▼─────────┐
            │   Success?       │
            └────────┬─────────┘
                     │
           ┌─────────┴──────────┐
           YES                  NO
           │                    │
    ┌──────▼─────┐     ┌───────▼──────┐
    │ Done       │     │ Human        │
    │ (learned)  │     │ Escalation   │
    └────────────┘     └──────────────┘
```

### Reliability Targets by Automation Path

| Path | Per-Step Accuracy | 20-Step Workflow Success | Target |
|------|------------------|-------------------------|--------|
| **Web (Playwright)** | 99.5% | 90.5% | ✅ Acceptable |
| **Desktop (Vision)** | 95.0% | 35.8% | ❌ Insufficient |
| **Desktop (Vision + Verification)** | 99.5% | 90.5% | ✅ Acceptable |
| **Legacy (OCR)** | 90.0% | 12.2% | ❌ Insufficient |
| **Legacy (OCR + Human-in-Loop)** | 99.0% | 81.8% | ⚠️ Acceptable for MVP |

**Key Insight:** Verification + retry + fallback strategies are REQUIRED to achieve production-ready reliability.

---

## Performance & Cost

### Latency Budgets by Automation Path

| Operation | Target (p50) | Target (p95) | Target (p99) |
|-----------|-------------|--------------|--------------|
| **Web automation (Playwright)** | 100ms | 300ms | 500ms |
| **Desktop automation (vision)** | 500ms | 1200ms | 2000ms |
| **Legacy automation (OCR)** | 1000ms | 2500ms | 4000ms |
| **Vision model inference (ScreenAI)** | 200ms | 300ms | 500ms |
| **Vision model inference (Qwen2.5-VL)** | 800ms | 1200ms | 1800ms |
| **Planning LLM (Llama 3.3)** | 1000ms | 2000ms | 3000ms |

### Cost Structure (Optimized - Month 6+)

**Per-Tenant Monthly Cost:**
```yaml
Infrastructure:
  VM (Hetzner CX21): €3.29/month ($3.50)
  VNC bandwidth: $2/month

Model Inference (Usage-based):
  Vision (80% ScreenAI, 15% Qwen, 5% Molmo): $5-15/month
  Planning (Llama 3.3): $3-8/month

Total per tenant: $20-35/month
```

**Pricing Tiers:**
```yaml
Starter ($99/month):
  - 1 agent
  - 100 hours automation/month
  - Standard support
  - Margin: 65-79%

Professional ($299/month):
  - 3 agents
  - 500 hours automation/month
  - Priority support
  - Margin: 71-82%

Enterprise ($999/month):
  - 10 agents
  - Unlimited automation
  - Dedicated support
  - Margin: 76-85%
```

### Optimization Roadmap Impact

| Optimization | Timeline | Savings | Cumulative Margin |
|--------------|----------|---------|-------------------|
| **Baseline (MVP)** | Week 1 | - | 55% |
| Serverless GPU | Month 6 | 78% GPU cost | 64% |
| Multi-tenant VMs | Month 6 | 67% VM cost | 69% |
| Intelligent caching | Month 9 | 40% model calls | 72% |
| **Target State** | Month 12 | - | **75%+** |

---

## Test Strategy

### Test Pyramid by Automation Layer

#### Level 1: Unit Tests (Fast, Deterministic)

```python
# Test grim screenshot capture
def test_grim_capture_speed():
    start = time.time()
    screenshot = await grim.capture()
    latency = time.time() - start
    assert latency < 0.015  # <15ms
    assert screenshot.width == 1920
    assert screenshot.height == 1080

# Test ydotool input generation
def test_ydotool_click_coordinates():
    commands = ydotool.generate_click(x=450, y=320)
    assert commands == ["click", "450", "320"]

# Test vision model inference (mocked)
def test_vision_model_element_detection():
    mock_screenshot = load_test_image("ui_with_button.png")
    elements = await qwen_vl.detect_elements(mock_screenshot)
    assert any(el.label == "Submit" and el.type == "button" for el in elements)
```

#### Level 2: Integration Tests (Moderate Speed, Some Flakiness)

```python
# Test full screenshot → vision → action loop
async def test_button_click_integration():
    # Launch test app with known UI state
    app = await flatpak.launch("org.test.ButtonApp")
    await asyncio.sleep(2)  # Wait for app load

    # Capture screenshot
    screenshot = await grim.capture()

    # Detect button
    elements = await qwen_vl.detect_elements(screenshot)
    submit_btn = next(el for el in elements if el.label == "Submit")

    # Click button
    await ydotool.click(submit_btn.x, submit_btn.y)
    await asyncio.sleep(0.5)

    # Verify action success
    after = await grim.capture()
    success = await qwen_vl.verify_transition(
        screenshot, after, expected="Button clicked, confirmation shown"
    )
    assert success == True
```

#### Level 3: End-to-End Tests (Slow, High Value)

```python
# Test real-world workflow
async def test_quickbooks_invoice_creation():
    """Test creating invoice in QuickBooks Desktop"""

    # Setup: Launch QuickBooks
    await flatpak.launch("com.intuit.QuickBooks")
    await wait_for_window_title("QuickBooks")

    # Step 1: Navigate to Invoices
    await agent.execute_action("Click 'Customers' menu")
    await agent.execute_action("Click 'Create Invoices'")

    # Step 2: Fill invoice form
    await agent.execute_action("Type 'John Doe' in customer field")
    await agent.execute_action("Type '1000.00' in amount field")

    # Step 3: Save invoice
    await agent.execute_action("Click 'Save & Close'")

    # Verification: Check invoice was created
    screenshot = await grim.capture()
    success = await qwen_vl.verify_text_present(screenshot, "Invoice saved successfully")
    assert success == True

    # Record session for manual review
    await vnc.save_recording(f"test_invoice_{timestamp}.mp4")
```

### Acceptance Criteria (Production Readiness)

| Metric | Target | Measurement |
|--------|--------|-------------|
| **Per-action success rate** (Web) | >99% | Integration tests |
| **Per-action success rate** (Desktop) | >95% | Integration tests |
| **Per-action success rate** (Legacy) | >85% | E2E tests with human review |
| **20-step workflow success** (Web) | >90% | E2E tests |
| **20-step workflow success** (Desktop) | >85% | E2E tests |
| **Vision model accuracy** (UI elements) | >95% | Golden dataset (1000 images) |
| **False positive rate** | <2% | Verification incorrectly reports success |
| **False negative rate** | <5% | Verification incorrectly reports failure |
| **Mean action latency** (Web) | <300ms | Performance monitoring |
| **Mean action latency** (Desktop) | <800ms | Performance monitoring |
| **p95 action latency** (Desktop) | <1500ms | Performance monitoring |

### Failure Mode Testing (Critical)

**Must Test These Edge Cases:**
```python
test_ui_scroll_during_action()       # Page scrolls mid-click
test_window_focus_loss()             # Window loses focus
test_app_crash_mid_workflow()        # Application crashes
test_network_timeout()               # API calls timeout
test_vision_model_low_confidence()   # Ambiguous UI state
test_concurrent_ui_updates()         # Multiple UI changes simultaneously
test_screenshot_capture_failure()    # grim fails
test_input_injection_failure()       # ydotool fails
test_kwin_compositor_crash()         # Desktop environment crashes
```

---

## Risk Assessment

### Critical Risks & Mitigation

| Risk | Impact | Probability | Mitigation Strategy |
|------|--------|-------------|---------------------|
| **Wayland automation fails** | High (system unusable) | Low (5%) | XWayland fallback + AT-SPI |
| **Vision model inaccuracy** | High (wrong actions) | Medium (15%) | Confidence thresholds + verification |
| **ydotool permission issues** | High (no input control) | Low (10%) | Systemd service with CAP_SYS_ADMIN |
| **KWin compositor crashes** | Medium (blind agent) | Low (5%) | Systemd watchdog + auto-restart |
| **GPU inference timeout** | Medium (workflow pause) | Medium (20%) | Retry logic + fallback to CPU |
| **VM provisioning delays** | Low (user waits) | Medium (30%) | Pre-warm VM pool |
| **Port.io API downtime** | Low (catalog unavailable) | Low (5%) | Local cache + graceful degradation |

### Fallback Strategy Matrix

| Primary Method | Fallback 1 | Fallback 2 | Last Resort |
|----------------|------------|------------|-------------|
| **Wayland (ydotool)** | XWayland (xdotool) | AT-SPI (accessibility) | Human escalation |
| **Vision (Qwen2.5-VL)** | ScreenAI-5B | OCR (Tesseract) | Human verification |
| **GPU inference** | CPU inference (slow) | Queue + retry | Human escalation |
| **Playwright (web)** | Vision-guided clicking | Manual browser control | Human execution |

### Security Considerations

**ydotool Elevated Privileges:**
- **Risk:** Agent daemon with root access could be compromised
- **Mitigation:**
  - Run ydotool as separate systemd service with CAP_SYS_ADMIN only
  - Agent daemon connects via Unix socket (no root)
  - AppArmor profile restricts file system access

**VM Tenant Isolation:**
- **Risk:** One tenant could spy on another tenant's VM
- **Mitigation:**
  - Dedicated VM per tenant (no sharing)
  - Encrypted storage (LUKS)
  - Network isolation via VPC

**Vision Model Data Privacy:**
- **Risk:** Screenshots contain sensitive business data
- **Mitigation:**
  - Self-hosted models (no third-party API calls)
  - Screenshots encrypted in transit (TLS)
  - No screenshot persistence (ephemeral)

---

## Complete Data Flow

```
1. User Signs Up ($99/month)
   ↓
2. Control Plane creates Tenant in Port.io
   ↓
3. Hetzner API provisions VM with AI CEO OS
   ↓
4. VM boots, connects to Control Plane via WebSocket
   ↓
5. Agent Daemon starts, queries Port.io for DesktopPattern catalog
   ↓
6. User assigns task via Dashboard
   ↓
7. Port.io webhook → Control Plane → Agent WebSocket
   ↓
8. Agent executes task loop:
   a) grim captures screenshot
   b) Upload to ScreenAI/Qwen2.5-VL (intelligent routing)
   c) Vision model analyzes → returns UI state
   d) Control Plane calls Llama 3.3 for planning
   e) Planning LLM determines action
   f) ydotool executes (click/type/scroll)
   g) grim captures verification screenshot
   h) ScreenAI verifies success (<200ms)
   i) Report milestone to Port.io
   ↓
9. Task completes → Update MoneyMetrics in Port.io
   ↓
10. User watches via VNC (noVNC in Dashboard)
    ↓
11. Collective learning: If new pattern discovered, create DesktopPattern
```

---

## Development Roadmap

### Phase 1: MVP (Weeks 1-4)
- [x] Build AI CEO OS base (Arch + KWin + Wayland)
- [x] Implement wayvnc VNC streaming
- [x] Create Wayland automation (grim + ydotool)
- [x] Deploy vision models (ScreenAI + Qwen2.5-VL)
- [ ] Build agent daemon with WebSocket
- [ ] Create FastAPI control plane
- [ ] Integrate Port.io blueprints
- [ ] Build Next.js dashboard with noVNC

### Phase 2: Beta (Months 1-3)
- [ ] Deploy to 20 beta users
- [ ] Implement Flatpak manager
- [ ] Create DesktopPattern learning
- [ ] Build MCP server integrations
- [ ] Add Stripe billing
- [ ] Monitor cost & performance metrics

### Phase 3: Scale (Months 4-6)
- [ ] Migrate to serverless GPU (78% cost reduction)
- [ ] Implement multi-tenant VMs (67% cost reduction)
- [ ] Add intelligent caching (40% hit rate)
- [ ] Build A/B testing framework
- [ ] Optimize to 60%+ gross margins

### Phase 4: Enterprise (Months 7-12)
- [ ] SOC 2 compliance
- [ ] On-premise deployment option
- [ ] Custom Flatpak repository hosting
- [ ] Dedicated GPU clusters for enterprise
- [ ] Build proprietary "AI CEO Command Center"

---

## Tech Stack Summary

| Layer | Technology | Purpose |
|-------|------------|---------|
| **OS** | Ubuntu 22.04 + KWin + Wayland | Agent desktop environment |
| **Apps** | Flatpak (18,000+ apps) | Application delivery |
| **Automation** | grim + ydotool + KWin scripts | Desktop control |
| **VNC** | wayvnc + noVNC | Browser-based streaming |
| **Vision** | OmniParser (CPU) + Qwen2.5-VL-7B (vLLM) | Two-stage vision pipeline |
| **Strategic Brain** | Claude Sonnet 4 (API) | McKinsey-level business analysis |
| **Inference** | vLLM on Hetzner L40S GPUs | Model serving (50 agents/GPU) |
| **Orchestration** | LangGraph | Multi-agent workflow state machines |
| **Agent** | Python (FastAPI client) | Task execution loop |
| **Control Plane** | FastAPI + PostgreSQL + Redis | Backend API |
| **Dashboard** | Next.js 14 + Tailwind CSS | User interface |
| **Catalog** | Pinecone | Collective intelligence (vector DB) |
| **VMs** | Hetzner CX21 (agents), CCX22 (OmniParser) | Tenant hosting |
| **Auth** | Auth0/Supabase | Authentication |
| **Billing** | Stripe | Subscriptions |
| **Monitoring** | Prometheus + Grafana + Loki | Observability |

---

**Cost Structure (MVP):**
- Per-agent infrastructure: $12.19/month
  - VM hosting: $4.36/month
  - Vision inference (Qwen via vLLM): $3.80/month
  - Strategic brain (Claude API): $3.83/month
  - DevOps overhead: $0.20/month
- **Pricing:** $99/$199/$399 per month
- **Margins:** 88-97% gross profit ✅

---

## Appendices

### Appendix A: Architecture Decision Records (ADRs)

#### ADR-001: Wayland over X11

**Status:** Accepted
**Date:** 2025-11-10
**Context:** Need desktop automation with security and performance

**Decision:** Use Wayland (KWin compositor) instead of X11

**Alternatives Considered:**
| Option | Pros | Cons | Decision |
|--------|------|------|----------|
| **Wayland + KWin** | ✅ Better security (screen/input isolation)<br>✅ Better performance (direct rendering)<br>✅ Modern, actively developed | ⚠️ Requires ydotool (needs CAP_SYS_ADMIN)<br>⚠️ Some legacy apps need XWayland | **CHOSEN** |
| **X11 + xdotool** | ✅ Mature ecosystem<br>✅ xdotool well-tested | ❌ Security vulnerabilities (screen spying)<br>❌ Performance issues<br>❌ Deprecated | Rejected |
| **Weston (Wayland)** | ✅ Reference Wayland compositor | ❌ Less mature than KWin<br>❌ Fewer features | Rejected |

**Consequences:**
- ✅ Security: Wayland isolates screen capture and input between apps
- ✅ Performance: Direct rendering reduces latency
- ⚠️ Compatibility: XWayland fallback required for legacy apps (5-10%)
- ⚠️ Permissions: ydotool requires elevated privileges (mitigated via systemd service)

---

#### ADR-002: OmniParser + Qwen2.5-VL-7B Simplified Stack

**Status:** Accepted
**Date:** 2025-11-15 (Updated)
**Context:** Simplify vision stack, reduce latency, lower costs with vLLM

**Decision:** Two-stage pipeline (OmniParser CPU parsing → Qwen2.5-VL-7B action prediction)

**Alternatives Considered:**
| Option | Latency | Infrastructure | Accuracy | Decision |
|--------|---------|----------------|----------|----------|
| **OmniParser + Qwen2.5-VL-7B** | 220ms | CPU + L40S GPU | 95% | **CHOSEN** |
| **ScreenAI-5B + Qwen2.5-VL-72B** | 260ms | 2x A10 + 2x A100 | 95% | Rejected (complex, expensive) |
| **GPT-4V only** | 1500ms | API | 98% | Rejected (API dependency, latency) |
| **Qwen2.5-VL-7B only** | 200ms | L40S GPU | 93% | Rejected (no UI element detection) |

**Architecture:**
```python
# Stage 1: OmniParser - Fast UI detection (10ms on CPU)
parsed = await omniparser.parse_screen(screenshot)

# Stage 2: Qwen2.5-VL-7B - Action prediction (200ms with vLLM)
action = await qwen_vl.predict_action(screenshot, parsed, task)
```

**Consequences:**
- ✅ **75% cost reduction** vs multi-model ($0.02 vs $0.08/action)
- ✅ **220ms total latency** (10ms + 200ms vs previous 260ms)
- ✅ **Simple architecture** - only 2 components instead of 4
- ✅ **vLLM batching** enables 50 agents per GPU vs 5-8
- ✅ **No routing logic complexity**

**Monthly Cost Impact (50 tenants):**
- Old multi-model: 50 × 1000 actions × $0.08 = $4,000/month
- New simplified: 50 × 1000 actions × $0.02 = $1,000/month
- **Savings: $3,000/month (75% reduction)**

---

#### ADR-003: ydotool vs dotool for Wayland Input

**Status:** Accepted (ydotool), with dotool migration path
**Date:** 2025-11-10
**Context:** Need reliable Wayland input injection with minimal security risk

**Decision:** Use ydotool for MVP, evaluate dotool for Month 6

**Alternatives Considered:**
| Option | Maturity | Architecture | Privileges Required | Decision |
|--------|----------|--------------|---------------------|----------|
| **ydotool** | ✅ Mature, 5+ years | Monolithic | CAP_SYS_ADMIN | **CHOSEN for MVP** |
| **dotool** | ⚠️ Newer, 2 years | Client-server | CAP_SYS_ADMIN (server only) | Migration candidate |
| **wtype + wl-pointer** | ❌ Fragmented | Multiple tools | Compositor-specific | Rejected (not universal) |

**ydotool Pros:**
- ✅ Battle-tested, stable
- ✅ Works with ALL Wayland compositors
- ✅ Well-documented

**ydotool Cons:**
- ⚠️ Requires CAP_SYS_ADMIN (security concern)
- ⚠️ No feedback mechanism (fire-and-forget)

**dotool Pros:**
- ✅ Client-server architecture (better separation)
- ✅ Server runs privileged, clients unprivileged
- ✅ Active development

**dotool Cons:**
- ⚠️ Newer, less battle-tested
- ⚠️ Smaller ecosystem

**Migration Path:**
- **MVP (Weeks 1-4):** ydotool via systemd service with CAP_SYS_ADMIN
- **Month 6:** Evaluate dotool stability, migrate if proven reliable
- **Fallback:** Always keep ydotool as backup

**Security Mitigation:**
```yaml
# Systemd service for ydotool
[Service]
Type=simple
ExecStart=/usr/bin/ydotoold
CapabilityBoundingSet=CAP_SYS_ADMIN  # Limit to only required capability
NoNewPrivileges=true
PrivateTmp=true
ProtectSystem=strict
ProtectHome=true
```

---

#### ADR-004: Port.io Temporary, Proprietary Long-Term

**Status:** Accepted
**Date:** 2025-11-10
**Context:** Need fast MVP launch vs long-term moat

**Decision:** Port.io for Weeks 1-12, build proprietary catalog by Year 2

**Alternatives Considered:**
| Option | Time to Launch | Cost | Defensibility | Decision |
|--------|----------------|------|---------------|----------|
| **Port.io (Temporary)** | 1 week | $0-200/month | ❌ No moat | **CHOSEN for MVP** |
| **Build Proprietary** | 3+ months | $50K+ dev cost | ✅ Strong moat | **Year 2 migration** |
| **Hasura + PostgreSQL** | 1 month | $50/month | ⚠️ Moderate moat | Rejected (still 4 weeks) |

**Consequences:**
- ✅ **Launch in weeks, not months** - Port.io provides ready-made blueprint system
- ✅ **Learn what matters** - Discover which catalog features drive value
- ⚠️ **Migration effort in Year 2** - Plan 3-month migration project
- ✅ **Proprietary = defensible moat** - Custom catalog becomes competitive advantage

**Migration Timeline:**
```yaml
Weeks 1-12: Port.io MVP
  - DesktopPattern catalog
  - ApplicationCatalog
  - AgentCoordination
  - MoneyMetrics

Month 6: Start proprietary design
  - Document learned requirements
  - Design custom schema
  - Plan migration strategy

Year 2: Build proprietary catalog
  - 3-month development sprint
  - Migrate data from Port.io
  - Deprecate Port.io dependency
```

---

#### ADR-005: Three Automation Paths (Web, Desktop, Legacy)

**Status:** Accepted
**Date:** 2025-11-11
**Context:** Need universal automation coverage with optimal performance

**Decision:** Implement three distinct automation paths with intelligent routing

**Path Comparison:**

| Path | Technology | Use Cases | Latency | Success Rate | Cost |
|------|------------|-----------|---------|--------------|------|
| **1. Web** | Playwright + Browser-Use | Gmail, Salesforce, Google Sheets | 100-300ms | 99.5% | Minimal |
| **2. Desktop** | ydotool + grim + Qwen2.5-VL | LibreOffice, QuickBooks, Slack | 500-1500ms | 90-95% | $0.08/action |
| **3. Legacy** | Terminal + OCR + Qwen2.5-VL | Mainframes, SSH, green screens | 1000-3000ms | 85-90% | $0.08/action |

**Routing Decision Tree:**
```python
def select_automation_path(app):
    if app.has_devtools_protocol():
        return PlaywrightPath()  # Fast, reliable
    elif app.has_accessibility_api():
        return DesktopPath(fallback="AT-SPI")  # Vision + accessibility
    elif app.is_terminal():
        return LegacyPath()  # OCR + vision
    else:
        return DesktopPath(fallback="XWayland")  # Vision-guided
```

**Consequences:**
- ✅ **99.5% success rate for web apps** (Playwright DOM-based)
- ✅ **90-95% success rate for desktop apps** (vision + verification)
- ⚠️ **85-90% success rate for legacy** (acceptable for MVP with human-in-loop)
- ✅ **Optimal latency** - use fastest method available
- ✅ **Graceful fallbacks** - each path has backup strategies

---

#### ADR-006: Qwen2.5-VL-7B over 72B for Vision

**Status:** Accepted
**Date:** 2025-11-15 (Updated)
**Context:** Vision model selection for desktop automation - balance of accuracy, latency, cost

**Decision:** Use Qwen2.5-VL-7B self-hosted with vLLM over larger models

**Benchmark Comparison:**
| Model | MMMU Score | Latency (vLLM) | GPU Capacity | Cost/Agent | Decision |
|-------|------------|----------------|--------------|------------|----------|
| **Qwen2.5-VL-7B** | 65.4 | 200ms | 50 agents/GPU | $3.80/mo | **CHOSEN** |
| **Qwen2.5-VL-72B** | 70.2 | 800ms | 5 agents/GPU | $38.00/mo | Rejected (10x cost) |
| **GPT-4V** | ~69 | 1500ms | API | $15-30/mo | Rejected (API dependency) |
| **LLaVA-1.6** | 51.1 | 500ms | 30 agents/GPU | $6.33/mo | Rejected (lower accuracy) |

**Why Qwen2.5-VL-7B:**
- ✅ **200ms latency** with vLLM (4x faster than 72B)
- ✅ **50 agents per GPU** vs 5 for 72B (10x capacity)
- ✅ **$3.80/agent** vs $38/agent for 72B (90% cost savings)
- ✅ **65.4 MMMU score** - sufficient for UI automation (vs 70.2 for 72B)
- ✅ **Self-hosted** - data privacy, no vendor lock-in
- ✅ **vLLM continuous batching** - efficient multi-agent serving

**Why NOT 72B:**
- ❌ **10x higher cost** - $38/agent vs $3.80/agent
- ❌ **4x slower** - 800ms vs 200ms
- ❌ **10x lower capacity** - 5 agents/GPU vs 50
- ⚠️ **Only 7% accuracy gain** - not worth the cost for UI automation

**Economic Impact:**
- 1000 agents with 7B: 20 GPUs × $190 = $3,800/month
- 1000 agents with 72B: 200 GPUs × $190 = $38,000/month
- **Savings: $34,200/month (90% reduction)**

---

#### ADR-007: Claude Sonnet 4 for Strategic Brain

**Status:** Accepted
**Date:** 2025-11-15
**Context:** Need strategic business analysis and conversation capabilities

**Decision:** Use Claude Sonnet 4 API for strategic brain (text-only, no vision)

**Alternatives Considered:**
| Option | Context | Reasoning | Cost/Agent | Control | Decision |
|--------|---------|-----------|------------|---------|----------|
| **Claude Sonnet 4 API** | 200K | Excellent | $3.83/mo | API | **CHOSEN** |
| **Llama 3.3 70B (self-host)** | 128K | Good | $3.50/mo | ✅ Full | Rejected (infra complexity) |
| **GPT-4 Turbo API** | 128K | Excellent | $8-12/mo | API | Rejected (2-3x cost) |
| **Qwen2.5-72B (self-host)** | 128K | Good | $7.60/mo | ✅ Full | Rejected (2x cost, lower quality) |

**Why Claude Sonnet 4:**
- ✅ **McKinsey-level reasoning** - superior business analysis vs open-source
- ✅ **200K context** - can analyze large business datasets
- ✅ **Similar cost to self-hosting** - $3.83/mo vs $3.50/mo for Llama 3.3 70B
- ✅ **Zero infrastructure** - no GPU servers to manage for planning
- ✅ **Conversation mode** - natural dialogue for AI CEO chat feature
- ✅ **500ms latency** - acceptable for strategic decisions (non-blocking)
- ✅ **Proven reliability** - Anthropic SLA vs managing own Llama infrastructure

**Why NOT Self-Host Llama 3.3 70B:**
- ❌ **Infrastructure complexity** - 2x A100 GPUs required ($1,555/month base cost)
- ❌ **Break-even at 445 agents** - not economical until scale
- ⚠️ **Lower reasoning quality** - good but not Claude-level for strategy
- ❌ **DevOps burden** - model updates, monitoring, scaling

**Cost Analysis:**
```yaml
Claude Sonnet 4 API:
  - Usage: ~100 conversations/agent/month
  - Input: 50K tokens/month @ $3/M = $0.15
  - Output: 20K tokens/month @ $15/M = $0.30
  - Total: ~$3.83/agent/month
  - Scale: Linear, no infrastructure cost

Llama 3.3 70B Self-Host:
  - Infrastructure: 2x A100 ($1,555/month)
  - Capacity: 445 concurrent agents
  - Cost/agent: $3.50/month (at full capacity)
  - Break-even: Need 445+ agents
  - DevOps: +20 hours/month management
```

**Decision Criteria:**
- **MVP (1-400 agents):** Claude Sonnet 4 API wins (no upfront infra)
- **Scale (445+ agents):** Re-evaluate self-hosted Llama 3.3 70B
- **Quality:** Claude wins for strategic reasoning, worth $0.33/mo premium

---

### Appendix B: Glossary

**Wayland:** Modern display protocol for Linux, replacing X11. Provides better security and performance through compositor-based architecture.

**ydotool:** Wayland input injection tool. Allows programmatic keyboard/mouse control by writing to /dev/uinput. Requires CAP_SYS_ADMIN capability.

**grim:** Wayland screenshot capture tool using screencopy protocol. Fast (<10ms) and works with all Wayland compositors.

**KWin:** KDE's window manager and Wayland compositor. Scriptable via JavaScript for window management automation.

**Flatpak:** Universal Linux application packaging format. Provides sandboxed apps with consistent dependencies across distributions.

**AT-SPI:** Assistive Technology Service Provider Interface. Linux accessibility API used to query UI element trees programmatically.

**XWayland:** Compatibility layer that allows X11 applications to run on Wayland compositors.

**vLLM:** High-performance inference server for large language models. Optimized for low latency and high throughput.

**DevTools Protocol (CDP):** Browser automation protocol. Allows programmatic control of Chromium-based browsers (Chrome, Edge, Brave).

**OCR:** Optical Character Recognition. Converts images of text into machine-readable text.

**OmniParser:** Microsoft Research screen parsing model. CPU-based UI element detection with bounding boxes. Fast (~10ms) detection of buttons, inputs, and text fields.

**Qwen2.5-VL-7B:** Vision-language model by Alibaba. 65.4 MMMU score, optimized for UI automation with vLLM serving. 200ms latency, 50 agents per GPU capacity.

**Claude Sonnet 4:** Anthropic's strategic reasoning model. 200K context window, McKinsey-level business analysis capabilities. Used for strategic brain and conversation mode.

**MCP:** Model Context Protocol. Anthropic's protocol for connecting AI models to external tools and data sources.

**AWQ:** Activation-aware Weight Quantization. 4-bit quantization technique that preserves model accuracy while reducing memory.

---

### Appendix C: Alternatives Considered (Full Comparison Tables)

#### OS/Desktop Environment

| Choice | Pros | Cons | Decision |
|--------|------|------|----------|
| **Arch + KWin + Wayland** | ✅ Rolling release = latest features<br>✅ KWin most mature Wayland compositor<br>✅ Lightweight, minimal | ⚠️ Rolling release = occasional breakage | **CHOSEN** |
| **Ubuntu + GNOME + X11** | ✅ LTS stability<br>✅ Large ecosystem | ❌ X11 security issues<br>❌ GNOME heavier than KDE | Rejected |
| **Fedora + Sway + Wayland** | ✅ Cutting-edge Wayland<br>✅ Sway lightweight | ❌ Sway less mature<br>❌ wlroots-specific limitations | Rejected |

---

#### Browser Automation

| Choice | Pros | Cons | Decision |
|--------|------|------|----------|
| **Playwright** | ✅ Multi-browser (Chrome, Firefox, Safari)<br>✅ Auto-wait, network intercept<br>✅ Modern async API | ⚠️ Slightly heavier than Puppeteer | **CHOSEN** |
| **Puppeteer** | ✅ Mature, well-tested<br>✅ Large ecosystem | ❌ Chrome-only<br>❌ No multi-browser support | Rejected |
| **Selenium** | ✅ Industry standard<br>✅ Multi-language support | ❌ Slower<br>❌ Older architecture<br>❌ More brittle | Rejected |

---

#### Planning LLM

| Choice | Context | Tokens/sec | Cost (Self-host) | Decision |
|--------|---------|------------|------------------|----------|
| **Llama 3.3 70B** | 128K | 40 | $1,555/month (2x A100) | **CHOSEN** |
| **Llama 3.1 405B** | 128K | 15 | $5,000+/month (8x A100) | Rejected (too expensive) |
| **Claude 3.5 Sonnet API** | 200K | N/A | $0.003/1K tokens | Rejected (vendor lock-in) |
| **GPT-4 Turbo API** | 128K | N/A | $0.01/1K tokens | Rejected (vendor lock-in) |

---

#### VM Hosting

| Provider | Specs | Monthly Cost | Cost per Tenant (3x density) | Decision |
|----------|-------|--------------|------------------------------|----------|
| **Hetzner CX21** | 2 vCPU, 4GB, NVMe | €3.29 ($3.50) | $3.50 | **CHOSEN** |
| **AWS EC2 (c6i.2xlarge)** | 8 vCPU, 16GB | $200+ | $66+ | Rejected (7x cost) |
| **DigitalOcean (8vCPU)** | 8 vCPU, 16GB | $96 | $32 | Rejected (3.3x cost) |
| **Linode (8GB Dedicated)** | 4 vCPU, 8GB | $60 | N/A (insufficient RAM) | Rejected |

---

### Appendix D: FAQ for Technical Evaluators

**Q: Why Wayland instead of X11?**
A: Security and performance. X11 allows any application to spy on screen contents and keystrokes from other apps. Wayland isolates each app's screen and input, preventing this attack vector. Performance is better due to direct rendering without X server overhead.

**Q: What happens if ydotool doesn't work for a specific app?**
A: Three-tier fallback: (1) XWayland compatibility layer for X11 apps, (2) AT-SPI accessibility API for GTK/Qt apps, (3) Human escalation if both fail. 95%+ of apps work with one of these methods.

**Q: How do you handle vision model hallucinations?**
A: Multi-layer verification: (1) Confidence thresholds (<80% = fail fast), (2) Pre-action verification (re-check element exists), (3) Post-action verification (screenshot diff + vision model confirms expected state change). This achieves 99.5% reliability vs 95% without verification.

**Q: What's your security model for ydotool elevated privileges?**
A: ydotool runs as separate systemd service with CAP_SYS_ADMIN only (not full root). Agent daemon connects via Unix socket without any elevated privileges. AppArmor profile restricts file system and network access. VMs are isolated per tenant.

**Q: How do you prevent agents from going rogue and damaging user data?**
A: Three safeguards: (1) Supervised mode (human approves each action before execution), (2) Verification layer (agent confirms expected outcome after each action), (3) VM snapshots (rollback to known-good state if corruption detected).

**Q: Can AI CEO automate CAPTCHAs?**
A: Yes, OS-level automation is undetectable by web-based CAPTCHA systems. We're not using browser automation APIs that sites can detect - we're controlling the OS directly, making agent actions indistinguishable from human actions.

**Q: What's your migration path away from Port.io?**
A: Port.io is temporary (Weeks 1-12) to accelerate MVP launch. By Year 2, we'll build proprietary catalog system with learned requirements. 3-month migration project, zero downtime for customers. Port.io taught us what catalog features matter most.

**Q: How do you handle different screen resolutions?**
A: All tenant VMs run at 1920x1080 standard resolution. Vision models are trained on this resolution. KWin handles scaling if user's display differs. For mobile/tablet automation (future), separate VM profiles with appropriate resolutions.

**Q: What's your disaster recovery plan if GPU servers go down?**
A: (1) Immediate: Retry with exponential backoff, (2) 30 seconds: Failover to backup GPU cluster, (3) 5 minutes: Degrade to CPU inference (slower but functional), (4) Human escalation if all inference unavailable. Prometheus alerts ops team immediately.

---

### Appendix E: References & Links

**Wayland Ecosystem:**
- Wayland Protocol: https://wayland.freedesktop.org/
- KWin Wayland: https://userbase.kde.org/KWin
- grim: https://sr.ht/~emersion/grim
- ydotool: https://github.com/ReimuNotMoe/ydotool
- dotool: https://git.sr.ht/~geb/dotool
- wayvnc: https://github.com/any1/wayvnc

**Vision & AI Models:**
- OmniParser: https://github.com/microsoft/OmniParser
- Qwen2.5-VL: https://github.com/QwenLM/Qwen2-VL
- Claude Sonnet 4: https://www.anthropic.com/claude
- vLLM: https://github.com/vllm-project/vllm

**Infrastructure:**
- Hetzner Cloud: https://www.hetzner.com/cloud
- Pinecone: https://www.pinecone.io/
- LangGraph: https://github.com/langchain-ai/langgraph

**Browser Automation:**
- Playwright: https://playwright.dev/
- Browser-Use: https://github.com/browser-use/browser-use

**Accessibility:**
- AT-SPI: https://www.freedesktop.org/wiki/Accessibility/AT-SPI2/

---

**End of Technical Architecture Documentation**

For questions or clarifications, contact the architecture team.
