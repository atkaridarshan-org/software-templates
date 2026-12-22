import { app } from "./app.js";

const port = process.env.PORT || 8080;
app.listen(port, () => console.log(JSON.stringify({ time: new Date().toISOString(), message: "started", port })));

// Kubernetes sends SIGTERM before it stops a pod: finish open requests, then exit
process.on("SIGTERM", () => app.close());
