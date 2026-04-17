import { beforeAll, describe, expect, it } from "bun:test";
import { runSeed } from "../seed";
import { usersRouter } from "./users";

beforeAll(async () => {
  await runSeed();
});

describe("GET /users", () => {
  it("returns ok:true with an array of users from the DB", async () => {
    const res = await usersRouter.request("/users");
    const json: Promise<unknown> = res.json();
    // type-coverage:ignore-next-line
    const body = (await json) as { ok: boolean; data: unknown[] };
    expect(body.ok).toBe(true);
    expect(Array.isArray(body.data)).toBe(true);
    expect(body.data.length).toBeGreaterThanOrEqual(2);
  });

  it("users have the correct shape", async () => {
    const res = await usersRouter.request("/users");
    const json: Promise<unknown> = res.json();
    // type-coverage:ignore-next-line
    const body = (await json) as { data: Array<{ id: string; email: string; role: string }> };
    const user = body.data[0];
    if (user === undefined) {
      throw new Error("No users in response");
    }
    expect(typeof user.id).toBe("string");
    expect(typeof user.email).toBe("string");
    expect(["admin", "member", "viewer"]).toContain(user.role);
  });
});
