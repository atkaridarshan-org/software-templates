import assert from "node:assert/strict";
import { after, before, test } from "node:test";
import { app } from "../src/app.js";

let url;
before(() => new Promise((resolve) => app.listen(0, () => resolve((url = `http://localhost:${app.address().port}`)))));
after(() => app.close());

test("reports its name and version", async () => {
  const response = await fetch(url);
  assert.equal(response.status, 200);
  assert.deepEqual(await response.json(), { service: "${{ values.name }}", version: "dev" });
});

test("is healthy", async () => {
  assert.equal((await fetch(`${url}/healthz`)).status, 200);
});

test("answers 404 for an unknown path", async () => {
  assert.equal((await fetch(`${url}/nope`)).status, 404);
});
