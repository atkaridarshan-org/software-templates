import { app, log } from "./app.js";

const port = process.env.PORT || 8080;
app.listen(port, () => log("info", "started", { port }));

// Kubernetes sends SIGTERM before it stops a pod: finish open requests, then exit
process.on("SIGTERM", () => app.close());
