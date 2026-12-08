import {
  mkdtempSync,
  mkdirSync,
  readFileSync,
  rmSync,
  writeFileSync,
} from "node:fs";
import { tmpdir } from "node:os";
import { join, resolve } from "node:path";
import { spawnSync } from "node:child_process";
import { expect, it } from "vitest";

const updater = resolve(
  import.meta.dirname,
  "../../../.local/bin/opencode-update",
);

function runUpdate(options: { pluginUpdateFails?: boolean } = {}) {
  const root = mkdtempSync(join(tmpdir(), "opencode-update-test-"));
  const bin = join(root, "bin");
  mkdirSync(bin);
  const scripts = {
    mise: `#!/bin/bash
printf 'mise %s\\n' "$*" >> "$OC_UPDATE_TEST_ROOT/trace"
`,
    opencode: `#!/bin/bash
printf 'opencode %s\\n' "$*" >> "$OC_UPDATE_TEST_ROOT/trace"
if [[ "$1 $2" == "plugin update" && $OC_UPDATE_TEST_FAIL == 1 ]]; then exit 17; fi
`,
  };
  try {
    for (const [name, script] of Object.entries(scripts)) {
      writeFileSync(join(bin, name), script, { mode: 0o755 });
    }
    const result = spawnSync("bash", [updater], {
      encoding: "utf8",
      env: {
        ...process.env,
        PATH: `${bin}:${process.env.PATH ?? "/usr/bin"}`,
        OC_UPDATE_TEST_ROOT: root,
        OC_UPDATE_TEST_FAIL: options.pluginUpdateFails ? "1" : "0",
        TMPDIR: root,
      },
    });
    return {
      status: result.status,
      trace: readFileSync(join(root, "trace"), "utf8"),
      stdout: result.stdout,
    };
  } finally {
    rmSync(root, { recursive: true, force: true });
  }
}

it("updates package plugins and leaves the CLI to Omarchy's package", () => {
  const result = runUpdate();
  expect(result.status).toBe(0);
  expect(result.trace).toBe("opencode plugin update\n");
  expect(result.stdout).toContain("package plugins updated");
  expect(result.stdout).toContain("omarchy update");
});

it("propagates a plugin update failure without claiming success", () => {
  const result = runUpdate({ pluginUpdateFails: true });
  expect(result.status).toBe(17);
  expect(result.stdout).not.toContain("package plugins updated");
});
