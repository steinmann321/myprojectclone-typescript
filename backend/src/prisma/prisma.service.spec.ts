import "reflect-metadata";
import { describe, expect, it } from "bun:test";
// Import to ensure prisma.module.ts is included in LCOV
import { PrismaModule } from "./prisma.module";
import { PrismaService } from "./prisma.service";

describe("PrismaModule", () => {
  it("is defined", () => {
    expect(PrismaModule).toBeDefined();
  });
});

describe("PrismaService", () => {
  it("onModuleInit calls $connect", async () => {
    const service = new PrismaService();
    let connectCalled = false;
    service.$connect = () => {
      connectCalled = true;
      return Promise.resolve();
    };
    await service.onModuleInit();
    expect(connectCalled).toBe(true);
  });

  it("onModuleDestroy calls $disconnect", async () => {
    const service = new PrismaService();
    let disconnectCalled = false;
    service.$disconnect = () => {
      disconnectCalled = true;
      return Promise.resolve();
    };
    await service.onModuleDestroy();
    expect(disconnectCalled).toBe(true);
  });
});
