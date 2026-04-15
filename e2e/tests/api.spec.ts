import { test, expect } from "@playwright/test";

// Direct HTTP tests against the backend — no browser needed
test.describe("Backend API", () => {
  test("GET /api/health returns ok:true with fixture message", async ({ request }) => {
    const res = await request.get("http://localhost:3001/api/health");
    expect(res.ok()).toBe(true);

    const body = await res.json();
    expect(body.ok).toBe(true);
    expect(body.data.status).toBe("ok");
    expect(body.data.message).toContain("database fixture");
    expect(body.data.version).toBe("0.0.1");
  });

  test("GET /api/users returns seeded users", async ({ request }) => {
    const res = await request.get("http://localhost:3001/api/users");
    expect(res.ok()).toBe(true);

    const body = await res.json();
    expect(body.ok).toBe(true);
    expect(body.data).toHaveLength(2);
    expect(body.data[0].name).toBe("Alice");
    expect(body.data[1].name).toBe("Bob");
  });

  test("unknown routes return 404 with ok:false", async ({ request }) => {
    const res = await request.get("http://localhost:3001/api/nonexistent");
    expect(res.status()).toBe(404);
    const body = await res.json();
    expect(body.ok).toBe(false);
  });
});
