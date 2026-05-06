import "reflect-metadata";
import type { HealthStatus } from "@myprojectclone-typescript/shared";
import type { NestFastifyApplication } from "@nestjs/platform-fastify";
import supertest from "supertest";
import { afterAll, beforeAll, describe, expect, it } from "vitest";
import { HTTP_STATUS } from "../constants/http";
import { createNestTestApp } from "../test-utils";
import { HealthModule } from "./health.module";

const fixedRow = {
  id: 1,
  status: "ok",
  message:
    "myprojectclone-typescript is running. This message was inserted by the database fixture.",
  version: "1.0.0",
};

const mockPrisma = {
  healthMessage: {
    findFirst: () => Promise.resolve(fixedRow),
  },
};

const nullPrisma = {
  healthMessage: {
    findFirst: () => Promise.resolve(null),
  },
};

describe("HealthController", () => {
  let app: NestFastifyApplication;
  let nullApp: NestFastifyApplication;

  beforeAll(async () => {
    app = await createNestTestApp(HealthModule, mockPrisma);
    nullApp = await createNestTestApp(HealthModule, nullPrisma);
  });

  afterAll(async () => {
    await app.close();
    await nullApp.close();
  });

  it("HealthModule is defined", () => {
    expect(HealthModule).toBeDefined();
  });

  it("GET /api/v1/health → 200 with ok:true and health data", async () => {
    const res = await supertest(app.getHttpServer()).get("/api/v1/health");
    // BYPASS-JUSTIFICATION: supertest types res.body as any; a typed cast is the only way to assert response fields without introducing untestable runtime type guards in the test.
    // type-coverage:ignore-next-line
    const body = res.body as { ok: true; data: HealthStatus };
    expect(res.status).toBe(HTTP_STATUS.OK);
    expect(body.ok).toBe(true);
    expect(body.data.status).toBe("ok");
  });

  it("message matches the seeded fixture text", async () => {
    const res = await supertest(app.getHttpServer()).get("/api/v1/health");
    // BYPASS-JUSTIFICATION: supertest types res.body as any; a typed cast is the only way to assert response fields without introducing untestable runtime type guards in the test.
    // type-coverage:ignore-next-line
    const body = res.body as { ok: true; data: HealthStatus };
    expect(body.data.message).toContain("database fixture");
  });

  it("GET /api/v1/health → 500 with ok:false when health record is absent", async () => {
    const res = await supertest(nullApp.getHttpServer()).get("/api/v1/health");
    // BYPASS-JUSTIFICATION: supertest types res.body as any; a typed cast is the only way to assert response fields without introducing untestable runtime type guards in the test.
    // type-coverage:ignore-next-line
    const body = res.body as { ok: false; error: string };
    expect(res.status).toBe(HTTP_STATUS.INTERNAL_SERVER_ERROR);
    expect(body.ok).toBe(false);
    expect(body.error).toBe("Health record not found");
  });
});
