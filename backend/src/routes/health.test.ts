import { beforeAll, describe, expect, it } from "bun:test";
import { runSeed } from "../seed";
import { getHealthHandler } from "./health";

beforeAll(() => {
  runSeed(); // ensure fixture data exists before testing
});

describe("GET /api/health", () => {
  it("returns ok:true with a HealthStatus", async () => {
    const res = getHealthHandler(new Request("http://localhost/api/health"));
    expect(res.status).toBe(200);
    const body = (await res.json()) as { ok: boolean; data: { message: string; status: string } };
    expect(body.ok).toBe(true);
    expect(typeof body.data.message).toBe("string");
    expect(body.data.message.length).toBeGreaterThan(0);
    expect(body.data.status).toBe("ok");
  });

  it("message matches the seeded fixture text", async () => {
    const res = getHealthHandler(new Request("http://localhost/api/health"));
    const body = (await res.json()) as { data: { message: string } };
    expect(body.data.message).toContain("database fixture");
  });
});
