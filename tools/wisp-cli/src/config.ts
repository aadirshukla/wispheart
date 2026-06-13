/**
 * Configuration loader for the WISP CLI.
 * Mirrors tools/wisp-mcp/src/config.ts — sourced from environment variables.
 */

import os from "node:os";
import path from "node:path";

export interface WispCliConfig {
  sensingServerUrl: string;
  apiToken: string | undefined;
  poseCogBinary: string;
  countCogBinary: string;
  jobsDir: string;
}

function envOrDefault(key: string, fallback: string): string {
  return process.env[key] ?? fallback;
}

export function loadConfig(): WispCliConfig {
  return {
    sensingServerUrl: envOrDefault(
      "WISP_SENSING_SERVER_URL",
      "http://localhost:3000"
    ),
    apiToken: process.env["WISP_API_TOKEN"],
    poseCogBinary: envOrDefault("WISP_POSE_COG_BINARY", "cog-pose-estimation"),
    countCogBinary: envOrDefault("WISP_COUNT_COG_BINARY", "cog-person-count"),
    jobsDir: envOrDefault(
      "WISP_JOBS_DIR",
      path.join(os.homedir(), ".wisp", "jobs")
    ),
  };
}
