import { beforeAll, describe, expect, it } from "bun:test";
import { HTTP_STATUS } from "../constants/http";
import { runSeed } from "../seed";
import { healthRouter } from "./health";

beforeAll(async () => {
  await runSeed();
});

describe("GET /health", () => {
  it("returns ok:true with a HealthStatus", async () => {
    const res = await healthRouter.request("/health");
    expect(res.status).toBe(HTTP_STATUS.OK);
    const json: Promise<unknown> = res.json();
    // type-coverage:ignore-next-line
    const body = (await json) as { ok: boolean; data: { message: string; status: string } };
    expect(body.ok).toBe(true);
    expect(typeof body.data.message).toBe("string");
    expect(body.data.message.length).toBeGreaterThan(0);
    expect(body.data.status).toBe("ok");
  });

  it("message matches the seeded fixture text", async () => {
    const res = await healthRouter.request("/health");
    const json: Promise<unknown> = res.json();
    // type-coverage:ignore-next-line
    const body = (await json) as { data: { message: string } };
    expect(body.data.message).toContain("database fixture");
  });
});
