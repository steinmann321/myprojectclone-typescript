import "reflect-metadata";
import { beforeAll, describe, expect, it } from "bun:test";
import { Test } from "@nestjs/testing";
import { PrismaService } from "../prisma/prisma.service";
// Import to ensure seed.module.ts is included in LCOV
import { SeedModule } from "./seed.module";
import { SeedService } from "./seed.service";

const EXPECTED_UPSERT_COUNT = 3;

const upsertCalls: unknown[] = [];

const mockPrisma = {
  healthMessage: {
    upsert: (args: unknown) => {
      upsertCalls.push(args);
      return Promise.resolve({});
    },
  },
  user: {
    upsert: (args: unknown) => {
      upsertCalls.push(args);
      return Promise.resolve({});
    },
  },
};

describe("SeedModule", () => {
  it("is defined", () => {
    expect(SeedModule).toBeDefined();
  });
});

describe("SeedService", () => {
  let service: SeedService;

  beforeAll(async () => {
    const module = await Test.createTestingModule({
      providers: [SeedService, { provide: PrismaService, useValue: mockPrisma }],
    }).compile();
    service = module.get(SeedService);
  });

  it("runSeed upserts all three fixtures", async () => {
    upsertCalls.length = 0;
    await service.runSeed();
    expect(upsertCalls.length).toBe(EXPECTED_UPSERT_COUNT);
  });

  it("onApplicationBootstrap delegates to runSeed", async () => {
    upsertCalls.length = 0;
    await service.onApplicationBootstrap();
    expect(upsertCalls.length).toBe(EXPECTED_UPSERT_COUNT);
  });
});
