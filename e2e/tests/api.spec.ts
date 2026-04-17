import type { ApiResult, HealthStatus, User } from "@myproject/shared";
import { expect, test } from "@playwright/test";

const HTTP_NOT_FOUND = 404;

// Direct HTTP tests against the backend — no browser needed
test.describe("Backend API", () => {
  test("GET /api/health returns ok:true with fixture message", async ({ request }) => {
    const res = await request.get("http://localhost:3001/api/health");
    expect(res.ok()).toBe(true);

    const body = (await res.json()) as ApiResult<HealthStatus>;
    expect(body.ok).toBe(true);
    if (!body.ok) {
      return;
    }
    expect(body.data.status).toBe("ok");
    expect(body.data.message).toContain("database fixture");
    expect(body.data.version).toBe("1.0.0");
  });

  test("GET /api/users returns seeded users", async ({ request }) => {
    const res = await request.get("http://localhost:3001/api/users");
    expect(res.ok()).toBe(true);

    const body = (await res.json()) as ApiResult<User[]>;
    expect(body.ok).toBe(true);
    if (!body.ok) {
      return;
    }
    expect(body.data).toHaveLength(2);
    expect(body.data[0]?.name).toBe("Alice");
    expect(body.data[1]?.name).toBe("Bob");
  });

  test("unknown routes return 404 with ok:false", async ({ request }) => {
    const res = await request.get("http://localhost:3001/api/nonexistent");
    expect(res.status()).toBe(HTTP_NOT_FOUND);
    const body = (await res.json()) as ApiResult<never>;
    expect(body.ok).toBe(false);
  });
});
