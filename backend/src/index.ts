import type { ApiResult } from "@myproject/shared";
import { Hono } from "hono";
import { cors } from "hono/cors";
import { env } from "./env";
import { HTTP_STATUS } from "./http.constants";
import { healthRouter } from "./routes/health";
import { usersRouter } from "./routes/users";
import { runSeed } from "./seed";

await runSeed();

const app = new Hono().basePath("/api");
app.use("*", cors());
app.route("/", healthRouter);
app.route("/", usersRouter);
app.notFound((c) =>
  c.json<ApiResult<never>>({ ok: false, error: "Not Found" }, HTTP_STATUS.NOT_FOUND)
);

const server = Bun.serve({ port: env.BACKEND_PORT, fetch: app.fetch });
console.log(`Backend running at http://localhost:${server.port}`);
