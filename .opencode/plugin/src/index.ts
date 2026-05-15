import { tool, type ToolContext, type ToolResult } from "@opencode-ai/plugin"
import { z } from "zod"
import { readFileSync, writeFileSync, existsSync, mkdirSync, renameSync } from "fs"
import { join } from "path"

// ─── State Persistence ──────────────────────────────────────────────

const STATE_DIR = ".shapeship"
const STATE_FILE = join(STATE_DIR, "state.json")

interface ScopeState {
  id: string
  hill_position: number
  status: string
  last_checkpoint?: string
  updated_at?: string
}

interface ShapeshipState {
  current_scope?: string
  scopes: Record<string, ScopeState>
  checkpoints: string[]
  verify_results: Record<string, { passed: boolean; output: string; timestamp: string }>
}

function loadState(): ShapeshipState {
  if (!existsSync(STATE_FILE)) {
    return { scopes: {}, checkpoints: [], verify_results: {} }
  }
  try {
    return JSON.parse(readFileSync(STATE_FILE, "utf-8"))
  } catch {
    return { scopes: {}, checkpoints: [], verify_results: {} }
  }
}

function saveState(state: ShapeshipState): void {
  if (!existsSync(STATE_DIR)) {
    mkdirSync(STATE_DIR, { recursive: true })
  }
  const tmp = STATE_FILE + ".tmp"
  writeFileSync(tmp, JSON.stringify(state, null, 2))
  renameSync(tmp, STATE_FILE)
}

// ─── Tool Definitions ────────────────────────────────────────────────

const updateHill = tool("update_hill", {
  description: "Update the hill chart position for a scope. Uphill (0.0–0.5) means figuring out the approach. Downhill (0.5–1.0) means executing with known approach. 1.0 means done.",
  args: z.object({
    scope_id: z.string().describe("The scope ID to update"),
    position: z.number().min(0).max(1).describe("Hill position: 0.0=started, 0.5=approach_known, 1.0=done"),
    note: z.string().optional().describe("Optional note about progress")
  }),
  async execute({ scope_id, position, note }, ctx: ToolContext): Promise<ToolResult> {
    const state = loadState()
    if (!state.scopes[scope_id]) {
      state.scopes[scope_id] = { id: scope_id, hill_position: 0, status: "shaped" }
    }
    state.scopes[scope_id].hill_position = position
    state.scopes[scope_id].updated_at = new Date().toISOString()
    if (position >= 1.0) state.scopes[scope_id].status = "done"
    else if (position >= 0.5) state.scopes[scope_id].status = "downhill"
    else state.scopes[scope_id].status = "uphill"
    saveState(state)

    const direction = position < 0.5 ? "uphill (figuring out approach)" :
                      position < 1.0 ? "downhill (executing with known approach)" :
                      "done"
    return `Hill position for ${scope_id}: ${position} (${direction})${note ? `. ${note}` : ""}. State saved to ${STATE_FILE}`
  }
})

const checkpoint = tool("checkpoint", {
  description: "Mark a checkpoint in the Shape Up process. Creates an audit trail of human-gated decisions.",
  args: z.object({
    scope_id: z.string().describe("The scope ID this checkpoint belongs to"),
    name: z.string().describe("Checkpoint name (e.g., 'shape-vision', 'work-plan-approved', 'qa-ready')"),
    decision: z.enum(["approved", "changes_requested", "blocked"]).describe("The human's decision at this checkpoint"),
    notes: z.string().optional().describe("Optional notes about the decision")
  }),
  async execute({ scope_id, name, decision, notes }, ctx: ToolContext): Promise<ToolResult> {
    const state = loadState()
    const entry = `[${new Date().toISOString()}] ${scope_id}/${name}: ${decision}${notes ? ` — ${notes}` : ""}`
    state.checkpoints.push(entry)
    if (state.scopes[scope_id]) {
      state.scopes[scope_id].last_checkpoint = name
    }
    saveState(state)
    return `Checkpoint recorded: ${scope_id}/${name} → ${decision}. ${state.checkpoints.length} checkpoints total.`
  }
})

const verifyScope = tool("verify_scope", {
  description: "Run verify.sh for a scope and capture the result. Returns pass/fail with output.",
  args: z.object({
    scope_id: z.string().describe("The scope ID being verified"),
    command: z.string().default("./verify.sh").describe("The verify command to run (defaults to ./verify.sh)")
  }),
  async execute({ scope_id, command }, ctx: ToolContext): Promise<ToolResult> {
    try {
      const { execSync } = require("child_process")
      const output = execSync(command, { timeout: 60000, encoding: "utf-8" })
      const state = loadState()
      state.verify_results[scope_id] = {
        passed: true,
        output: output.slice(-500),
        timestamp: new Date().toISOString()
      }
      saveState(state)
      return `✅ Verification PASSED for ${scope_id}. ${output.slice(-200)}`
    } catch (err: any) {
      const state = loadState()
      state.verify_results[scope_id] = {
        passed: false,
        output: (err.stdout || "") + (err.stderr || ""),
        timestamp: new Date().toISOString()
      }
      saveState(state)
      return `❌ Verification FAILED for ${scope_id}. ${(err.stderr || err.message || "").slice(0, 500)}`
    }
  }
})

// ─── Session Compaction Hook ─────────────────────────────────────────

// When context gets compacted, re-inject the current state so the LLM
// doesn't lose track of hill positions and checkpoints.
const compactingHook = {
  "experimental.session.compacting": async () => {
    const state = loadState()
    const current = state.current_scope ? state.scopes[state.current_scope] : null
    const parts: Record<string, unknown>[] = []

    parts.push({ type: "text", text: `[shapeship:state] Compaction recovery — re-injecting state:` })
    parts.push({ type: "text", text: `Current scope: ${state.current_scope || "none"}` })

    for (const [id, scope] of Object.entries(state.scopes)) {
      parts.push({ type: "text", text: `  ${id}: hill=${scope.hill_position} status=${scope.status} last_cp=${scope.last_checkpoint || "none"}` })
    }

    if (state.checkpoints.length > 0) {
      const recent = state.checkpoints.slice(-5)
      parts.push({ type: "text", text: `Recent checkpoints:\n${recent.join("\n")}` })
    }

    return parts
  }
}

// ─── File Change Tracking Hook ────────────────────────────────────

const fileChangeHooks = {
  "tool.execute.before": async (args: { tool: string; input: unknown }, ctx: unknown) => {
    // Track file changes for scope awareness — no-op for now, can be extended
    return args
  },
  "tool.execute.after": async (args: { tool: string; input: unknown; output: unknown }, ctx: unknown) => {
    // After verify.sh runs, we could auto-update state — extended later
    return args
  }
}

// ─── Exports ─────────────────────────────────────────────────────────

export const serverPlugin = () => ({
  tools: { update_hill: updateHill, checkpoint, verify_scope: verifyScope } as Record<string, typeof updateHill>,
  hooks: {
    ...compactingHook,
    ...fileChangeHooks
  }
})

export default serverPlugin