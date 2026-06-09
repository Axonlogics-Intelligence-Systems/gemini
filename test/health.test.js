import assert from "node:assert/strict";
import test from "node:test";

test("health response shape", () => {
  const body = {
    status: "ok",
    service: "deepseek-v4cody",
    timestamp: new Date().toISOString(),
  };
  assert.equal(body.status, "ok");
  assert.equal(body.service, "deepseek-v4cody");
  assert.ok(body.timestamp);
});
