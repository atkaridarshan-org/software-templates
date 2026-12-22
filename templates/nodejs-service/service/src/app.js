import { createServer } from "node:http";

const version = process.env.APP_VERSION || "dev";

const routes = {
  "GET /": () => ({ service: "${{ values.name }}", version }),
  // Liveness and readiness. Keep databases out of it, or an outage there restarts every pod.
  "GET /healthz": () => ({ status: "ok" }),
};

export const app = createServer((request, response) => {
  const path = request.url.split("?")[0];
  const route = routes[`${request.method} ${path}`];
  const status = route ? 200 : 404;
  response.writeHead(status, { "content-type": "application/json" });
  response.end(JSON.stringify(route ? route() : { message: "Not found" }));
  if (path !== "/healthz") {
    console.log(JSON.stringify({ time: new Date().toISOString(), method: request.method, path, status }));
  }
});
