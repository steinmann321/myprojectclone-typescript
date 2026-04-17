import type { ApiResult } from "@myproject/shared";
import { Hono } from "hono";
import { cors } from "hono/cors";
import { HTTP_STATUS } from "./constants/http";
import { env } from "./env";
import { healthRouter } from "./routes/health";
import { usersRouter } from "./routes/users";
import { runSeed } from "./seed";

await runSeed();

const app = new Hono().basePath("/api");
app.use("*", cors());
app.route("/", healthRouter);
app.route("/", usersRouter);
// type-coverage:ignore-next-line
app.notFound((c) =>
  // type-coverage:ignore-next-line
  c.json<ApiResult<never>>({ ok: false, error: "Not Found" }, HTTP_STATUS.NOT_FOUND)
);

Bun.serve({ port: env.BACKEND_PORT, fetch: app.fetch });
