import assert from "node:assert/strict";
import { spawnSync } from "node:child_process";
import { mkdirSync, mkdtempSync, rmSync, symlinkSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";
import test from "node:test";

const script = fileURLToPath(new URL("./patch-appimage.sh", import.meta.url));

function runFixture(t, { stagedPlugin = "executable", symlink = false } = {}) {
  const root = mkdtempSync(join(tmpdir(), "stream-gui-appimage-"));
  t.after(() => rmSync(root, { recursive: true, force: true }));
  const put = (path, body, mode = 0o755) => {
    mkdirSync(dirname(join(root, path)), { recursive: true });
    writeFileSync(join(root, path), `#!/usr/bin/env bash\n${body}\n`, { mode });
  };
  const input = "build output/Stream GUI RS_1.2.3_amd64.AppImage";
  put("bin/uname", 'test "$1" = -m && echo x86_64');
  put(input, `case "$1" in
  --appimage-extract)
    mkdir -p squashfs-root/usr/lib
    touch squashfs-root/usr/lib/libwayland-client.so.0 ;;
  --appimage-offset) echo 16 ;;
  *) exit 99 ;;
esac`);
  put("cache/tauri/linuxdeploy-plugin-appimage.AppImage", 'echo "used stale cache" >&2; exit 43');
  if (stagedPlugin !== "missing") {
    put("build output/tools/linuxdeploy-plugin-appimage.AppImage", `
test "$1" = --appimage-extract || exit 99
echo "used staged plugin" >&2
exit 42`, stagedPlugin === "executable" ? 0o755 : 0o644);
  }
  if (symlink) symlinkSync(input, join(root, "latest.AppImage"));
  const inputArg = symlink ? "latest.AppImage" : input;
  return spawnSync("bash", [script, inputArg, "Stream-GUI-RS_1.2.3_x86_64.AppImage", "1.2.3"], {
    cwd: root,
    encoding: "utf8",
    env: { ...process.env, PATH: `${join(root, "bin")}:${process.env.PATH}`, XDG_CACHE_HOME: join(root, "cache") },
  });
}

for (const symlink of [false, true]) {
  test(`the AppImage repacker uses the staged plugin for ${symlink ? "a symlink" : "a bundle path"}`, (t) => {
    const result = runFixture(t, { symlink });
    assert.equal(result.status, 42, result.stderr);
    assert.match(result.stderr, /used staged plugin/);
    assert.doesNotMatch(result.stderr, /used stale cache/);
  });
}

for (const stagedPlugin of ["missing", "non-executable"]) {
  test(`the AppImage repacker rejects a ${stagedPlugin} staged plugin without using the cache`, (t) => {
    const result = runFixture(t, { stagedPlugin });
    assert.equal(result.status, 1, result.stderr);
    assert.match(result.stderr, /Tauri did not stage an executable AppImage packaging plugin/);
    assert.doesNotMatch(result.stderr, /used stale cache/);
  });
}
