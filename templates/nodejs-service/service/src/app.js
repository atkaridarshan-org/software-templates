import { createServer } from "node:http";

const version = process.env.APP_VERSION || "dev";

const routes = {
  "GET /": () => ({ service: "${{ values.name }}", version }),
  // Liveness and readiness. Keep databases out of it, or an outage there restarts every pod.
  "GET /healthz": () => ({ status: "ok" }),
};

// The org's log format. Never log headers, bodies or query strings: they can hold tokens or personal data.
export const log = (level, msg, fields) =>
  console.log(JSON.stringify({ time: new Date().toISOString(), level, msg, ...fields }));

export const app = createServer((request, response) => {
  const start = performance.now();
  const path = request.url.split("?")[0];
  const route = routes[`${request.method} ${path}`];
  const status = route ? 200 : 404;
  response.writeHead(status, { "content-type": "application/json" });
  response.end(JSON.stringify(route ? route() : { message: "Not found" }));
  if (path !== "/healthz") {
    log("info", "request completed", { method: request.method, path, status, durationMs: Math.round(performance.now() - start) });
  }
});
