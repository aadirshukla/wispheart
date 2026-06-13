/**
 * Zod input schemas for all 20 ADR-124 MCP tools.
 *
 * §4.1  — 15 sensing tools (presence, vitals, pose, primitives, bfld, node, vector)
 * §4.1a — 5 policy / governance tools (WISP-POLICY)
 *
 * Each exported schema is named `<CamelCase>InputSchema` matching the tool
 * name from the ADR-124 §4.1 catalog table. The parallel `TOOL_NAMES` array
 * is the single source of truth asserted by the schema-coverage test.
 */

import { z } from "zod";
import {
  NodeIdSchema,
  DurationSSchema,
  WindowSSchema,
  SemanticPrimitiveKindSchema,
  PosePersonResultSchema,
} from "./common.js";

// ── §4.1 Presence ──────────────────────────────────────────────────────────

/** wisp.presence.now */
export const PresenceNowInputSchema = z.object({
  node_id: NodeIdSchema,
});

// ── §4.1 Vitals ───────────────────────────────────────────────────────────

/** wisp.vitals.get_breathing */
export const VitalsGetBreathingInputSchema = z.object({
  node_id: NodeIdSchema,
  window_s: WindowSSchema,
});

/** wisp.vitals.get_heart_rate */
export const VitalsGetHeartRateInputSchema = z.object({
  node_id: NodeIdSchema,
  window_s: WindowSSchema,
});

/** wisp.vitals.get_all */
export const VitalsGetAllInputSchema = z.object({
  node_id: NodeIdSchema,
});

// ── §4.1 Pose ─────────────────────────────────────────────────────────────

/** wisp.pose.latest */
export const PoseLatestInputSchema = z.object({
  node_id: NodeIdSchema,
});

/** wisp.pose.subscribe */
export const PoseSubscribeInputSchema = z.object({
  node_id: NodeIdSchema,
  duration_s: DurationSSchema,
  callback_url: z
    .string()
    .url()
    .optional()
    .describe("Webhook URL to receive PoseDataMessage events (optional)."),
});

// ── §4.1 Primitives ───────────────────────────────────────────────────────

/** wisp.primitives.get */
export const PrimitivesGetInputSchema = z.object({
  node_id: NodeIdSchema,
  primitive: SemanticPrimitiveKindSchema,
});

/** wisp.primitives.list_active */
export const PrimitivesListActiveInputSchema = z.object({
  node_id: NodeIdSchema,
});

/** wisp.primitives.subscribe */
export const PrimitivesSubscribeInputSchema = z.object({
  node_id: NodeIdSchema,
  primitive: SemanticPrimitiveKindSchema.optional().describe(
    "Subscribe to a specific primitive. Omit to receive all active primitives."
  ),
  duration_s: DurationSSchema,
});

// ── §4.1 BFLD ────────────────────────────────────────────────────────────

/** wisp.bfld.last_scan */
export const BfldLastScanInputSchema = z.object({
  node_id: NodeIdSchema,
});

/** wisp.bfld.subscribe */
export const BfldSubscribeInputSchema = z.object({
  node_id: NodeIdSchema,
  duration_s: DurationSSchema,
});

// ── §4.1 Node ────────────────────────────────────────────────────────────

/** wisp.node.list — empty input per ADR-124 §4.1 table */
export const NodeListInputSchema = z.object({});

/** wisp.node.status */
export const NodeStatusInputSchema = z.object({
  node_id: z.string().min(1).describe("Node id to query status for."),
});

// ── §4.1 Vector ──────────────────────────────────────────────────────────

/** wisp.vector.search_pose */
export const VectorSearchPoseInputSchema = z.object({
  query_embedding: z
    .array(z.number())
    .min(1)
    .describe("Dense embedding vector to query against the HNSW index."),
  k: z
    .number()
    .int()
    .positive()
    .max(100)
    .optional()
    .default(10)
    .describe("Number of nearest neighbours to return (default 10, max 100)."),
  node_id: NodeIdSchema,
});

/** wisp.vector.store_pose */
export const VectorStorePoseInputSchema = z.object({
  pose: PosePersonResultSchema,
  node_id: z.string().min(1).describe("Node id that observed this pose."),
});

// ── §4.1a Policy / governance tools ──────────────────────────────────────

/** wisp.policy.can_access_vitals */
export const PolicyCanAccessVitalsInputSchema = z.object({
  agent_id: z.string().min(1).describe("Calling agent identifier."),
  node_id: z.string().min(1).describe("Target sensing node."),
  vital: z
    .enum(["breathing", "heart_rate", "all"])
    .describe("Which vital the agent is requesting."),
});

/** wisp.policy.can_query_presence */
export const PolicyCanQueryPresenceInputSchema = z.object({
  agent_id: z.string().min(1),
  scope: z
    .enum(["node", "fleet"])
    .describe("node = single node; fleet = all nodes / aggregated count."),
  node_id: NodeIdSchema,
  zone: z
    .string()
    .optional()
    .describe("Named zone within a node (e.g. 'living_room')."),
});

/** wisp.policy.can_subscribe */
export const PolicyCanSubscribeInputSchema = z.object({
  agent_id: z.string().min(1),
  topic: z
    .string()
    .min(1)
    .describe("MQTT topic or tool name the agent wishes to subscribe to."),
  duration_s: DurationSSchema,
});

/** wisp.policy.redact_identity_fields */
export const PolicyRedactIdentityFieldsInputSchema = z.object({
  payload: z.record(z.unknown()).describe("Tool return value to redact."),
  agent_id: z.string().min(1),
});

/** wisp.policy.audit_log */
export const PolicyAuditLogInputSchema = z.object({
  agent_id: z.string().optional().describe("Filter to a specific agent."),
  since_ts: z
    .number()
    .optional()
    .describe("Return events after this Unix timestamp (ms)."),
});

// ── Catalog ───────────────────────────────────────────────────────────────

/**
 * Single source of truth: every tool name in the ADR-124 §4.1 + §4.1a catalog.
 * The schema-coverage test asserts this list exactly matches the exported schemas.
 */
export const TOOL_NAMES = [
  // §4.1 — 15 sensing tools
  "wisp.presence.now",
  "wisp.vitals.get_breathing",
  "wisp.vitals.get_heart_rate",
  "wisp.vitals.get_all",
  "wisp.pose.latest",
  "wisp.pose.subscribe",
  "wisp.primitives.get",
  "wisp.primitives.list_active",
  "wisp.primitives.subscribe",
  "wisp.bfld.last_scan",
  "wisp.bfld.subscribe",
  "wisp.node.list",
  "wisp.node.status",
  "wisp.vector.search_pose",
  "wisp.vector.store_pose",
  // §4.1a — 5 policy tools
  "wisp.policy.can_access_vitals",
  "wisp.policy.can_query_presence",
  "wisp.policy.can_subscribe",
  "wisp.policy.redact_identity_fields",
  "wisp.policy.audit_log",
] as const;

export type ToolName = (typeof TOOL_NAMES)[number];

/**
 * Map from tool name → its Zod input schema. Used by the MCP server's
 * CallTool handler for uniform schema-validation before dispatch.
 */
export const TOOL_INPUT_SCHEMAS: Record<ToolName, z.ZodTypeAny> = {
  "wisp.presence.now": PresenceNowInputSchema,
  "wisp.vitals.get_breathing": VitalsGetBreathingInputSchema,
  "wisp.vitals.get_heart_rate": VitalsGetHeartRateInputSchema,
  "wisp.vitals.get_all": VitalsGetAllInputSchema,
  "wisp.pose.latest": PoseLatestInputSchema,
  "wisp.pose.subscribe": PoseSubscribeInputSchema,
  "wisp.primitives.get": PrimitivesGetInputSchema,
  "wisp.primitives.list_active": PrimitivesListActiveInputSchema,
  "wisp.primitives.subscribe": PrimitivesSubscribeInputSchema,
  "wisp.bfld.last_scan": BfldLastScanInputSchema,
  "wisp.bfld.subscribe": BfldSubscribeInputSchema,
  "wisp.node.list": NodeListInputSchema,
  "wisp.node.status": NodeStatusInputSchema,
  "wisp.vector.search_pose": VectorSearchPoseInputSchema,
  "wisp.vector.store_pose": VectorStorePoseInputSchema,
  "wisp.policy.can_access_vitals": PolicyCanAccessVitalsInputSchema,
  "wisp.policy.can_query_presence": PolicyCanQueryPresenceInputSchema,
  "wisp.policy.can_subscribe": PolicyCanSubscribeInputSchema,
  "wisp.policy.redact_identity_fields": PolicyRedactIdentityFieldsInputSchema,
  "wisp.policy.audit_log": PolicyAuditLogInputSchema,
};
