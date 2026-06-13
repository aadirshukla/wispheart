#!/usr/bin/env node
/**
 * @ruv/wisp-cli — WISP CLI
 *
 * Shell access to WISP sensing, inference, and training capabilities.
 *
 * Subcommands:
 *   wisp csi tail [--url <url>]                    stream live CSI frames
 *   wisp pose infer [--window <path>]              17-keypoint pose estimation
 *   wisp count infer [--window <path>]             person-count inference
 *   wisp cogs list [--category <cat>] [--search q] list edge module registry
 *   wisp train count --paired <jsonl>              kick off count-cog training
 *   wisp job status --id <job_id>                  poll a training job
 *
 * All subcommands write JSON to stdout and exit 0 on success.
 * WARN-level outputs write to stderr; the exit code is still 0 so pipelines
 * are not broken by a temporarily unreachable sensing-server.
 *
 * Usage:
 *   npx wisp --version
 *   npx wisp csi tail
 *   npx wisp pose infer --window ./window.json
 *   WISP_SENSING_SERVER_URL=http://cognitum-v0:3000 npx wisp cogs list
 *
 * See ADR-104 for the full design rationale and security model.
 */

import yargs from "yargs";
import { hideBin } from "yargs/helpers";
import { csiCommand } from "./commands/csi.js";
import { poseCommand } from "./commands/pose.js";
import { countCommand } from "./commands/count.js";
import { cogsCommand } from "./commands/cogs.js";
import { trainCommand } from "./commands/train.js";
import { jobCommand } from "./commands/job.js";

const cli = yargs(hideBin(process.argv))
  .scriptName("wisp")
  .version("0.0.1")
  .usage("$0 <command> [options]")
  .strict()
  .help()
  .wrap(100);

// Register all top-level commands.
csiCommand(cli);
poseCommand(cli);
countCommand(cli);
cogsCommand(cli);
trainCommand(cli);
jobCommand(cli);

cli.demandCommand(1, "Specify a subcommand. Use --help for a list.").parse();
