import "reflect-metadata";
import type { User } from "@myprojectclone-typescript/shared";
import type { NestFastifyApplication } from "@nestjs/platform-fastify";
import supertest from "supertest";
import { afterAll, beforeAll, describe, expect, it } from "vitest";
import { HTTP_STATUS } from "../constants/http";
import { MOCK_USER_COUNT } from "../constants/test";
import { createNestTestApp } from "../test-utils";
import { UsersModule } from "./users.module";

const mockRows = [
  {
    id: "1",
    email: "alice@example.com",
    name: "Alice",
    role: "admin",
    createdAt: new Date("2024-01-01"),
  },
  {
    id: "2",
    email: "bob@example.com",
    name: "Bob",
    role: "member",
    createdAt: new Date("2024-01-02"),
  },
];

const mockPrisma = {
  user: {
    findMany: () => Promise.resolve(mockRows),
  },
};

describe("UsersController", () => {
  let app: NestFastifyApplication;

  beforeAll(async () => {
    app = await createNestTestApp(UsersModule, mockPrisma);
  });

  afterAll(async () => {
    await app.close();
  });

  it("UsersModule is defined", () => {
    expect(UsersModule).toBeDefined();
  });

  it("GET /api/v1/users → 200 with ok:true and an array of users", async () => {
    const res = await supertest(app.getHttpServer()).get("/api/v1/users");
    // BYPASS-JUSTIFICATION: supertest types res.body as any; a typed cast is the only way to assert response fields without introducing untestable runtime type guards in the test.
    // type-coverage:ignore-next-line
    const body = res.body as { ok: true; data: User[] };
    expect(res.status).toBe(HTTP_STATUS.OK);
    expect(body.ok).toBe(true);
    expect(Array.isArray(body.data)).toBe(true);
    expect(body.data.length).toBeGreaterThanOrEqual(MOCK_USER_COUNT);
  });

  it("users have the correct shape", async () => {
    const res = await supertest(app.getHttpServer()).get("/api/v1/users");
    // BYPASS-JUSTIFICATION: supertest types res.body as any; a typed cast is the only way to assert response fields without introducing untestable runtime type guards in the test.
    // type-coverage:ignore-next-line
    const body = res.body as { ok: true; data: User[] };
    const [user] = body.data;
    expect(typeof user?.id).toBe("string");
    expect(typeof user?.email).toBe("string");
    expect(["admin", "member", "viewer"]).toContain(user?.role);
  });
});
