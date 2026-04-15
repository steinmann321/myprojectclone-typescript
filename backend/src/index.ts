import { Router } from "./router";
import { getHealthHandler } from "./routes/health";
import { getUsersHandler } from "./routes/users";
import { runSeed } from "./seed";
import { env } from "./env";

// Run fixture data on every startup (idempotent)
runSeed();

const router = new Router();
router.get("/api/health", getHealthHandler);
router.get("/api/users", getUsersHandler);

const server = Bun.serve({ port: env.BACKEND_PORT, fetch: (req) => router.handle(req) });
console.log(`Backend running at http://localhost:${server.port}`);
