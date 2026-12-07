import { join } from "node:path";
import { getAgentDir } from "@earendil-works/pi-coding-agent";

export default function () {
  // Respect overrides supplied by the parent process.
  process.env.PI_MEMORY_DIR ??= join(getAgentDir(), "memory");
  process.env.PI_MEMORY_EXIT_SUMMARY ??= "off";
  // Keep the shell task manager without extra agent runners or provider hooks.
  process.env.PI_BG_FEATURES ??= "process";
  process.env.PI_BG_DOCK_SHORTCUT ??= "ctrl+alt+b";
}
