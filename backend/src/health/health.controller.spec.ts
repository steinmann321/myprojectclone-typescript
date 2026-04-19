import "reflect-metadata";
import { beforeAll, describe, expect, it } from "bun:test";
import type { ApiResultPayload } from "@myproject/shared";
import { HttpException } from "@nestjs/common";
import { Test } from "@nestjs/testing";
import { HTTP_STATUS } from "../constants/http";
import { PrismaService } from "../prisma/prisma.service";
import { HealthController } from "./health.controller";
// Import to ensure health.module.ts is included in LCOV
import { HealthModule } from "./health.module";
import { HealthService } from "./health.service";

const fixedRow = {
  id: 1,
  status: "ok",
  message: "myproject is running. This message was inserted by the database fixture.",
  version: "1.0.0",
};

const mockPrisma = {
  healthMessage: {
    findFirst: () => Promise.resolve(fixedRow),
  },
};

describe("HealthController", () => {
  let controller: HealthController;

  beforeAll(async () => {
    const module = await Test.createTestingModule({
      controllers: [HealthController],
      providers: [HealthService, { provide: PrismaService, useValue: mockPrisma }],
    }).compile();

    controller = module.get(HealthController);
  });

  it("HealthModule is defined", () => {
    expect(HealthModule).toBeDefined();
  });

  it("returns ok:true with a HealthStatus", async () => {
    const result = await controller.getHealth();
    expect(result.ok).toBe(true);
    if (!result.ok) {
      return;
    }
    expect(typeof result.data.message).toBe("string");
    expect(result.data.message.length).toBeGreaterThan(0);
    expect(result.data.status).toBe("ok");
  });

  it("message matches the seeded fixture text", async () => {
    const result = await controller.getHealth();
    if (!result.ok) {
      throw new Error("Expected ok:true");
    }
    expect(result.data.message).toContain("database fixture");
  });

  it("throws HttpException when health record is absent", async () => {
    const nullPrisma = {
      healthMessage: { findFirst: () => Promise.resolve(null) },
    };
    const module2 = await Test.createTestingModule({
      controllers: [HealthController],
      providers: [HealthService, { provide: PrismaService, useValue: nullPrisma }],
    }).compile();

    const nullController = module2.get(HealthController);
    let threw = false;
    try {
      await nullController.getHealth();
    } catch (err) {
      threw = true;
      expect(err).toBeInstanceOf(HttpException);
      // type-coverage:ignore-next-line
      const httpEx = err as HttpException;
      expect(httpEx.getStatus()).toBe(HTTP_STATUS.INTERNAL_SERVER_ERROR);
      // type-coverage:ignore-next-line
      const body = httpEx.getResponse() as ApiResultPayload<never>;
      expect(body.ok).toBe(false);
      if (!body.ok) {
        expect(body.error).toBe("Health record not found");
      }
    }
    expect(threw).toBe(true);
  });
});
