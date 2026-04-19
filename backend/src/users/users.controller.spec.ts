import "reflect-metadata";
import { beforeAll, describe, expect, it } from "bun:test";
import { Test } from "@nestjs/testing";
import { MOCK_USER_COUNT } from "../constants/test";
import { PrismaService } from "../prisma/prisma.service";
import { UsersController } from "./users.controller";
// Import to ensure users.module.ts is included in LCOV
import { UsersModule } from "./users.module";
import { UsersService } from "./users.service";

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
  let controller: UsersController;

  beforeAll(async () => {
    const module = await Test.createTestingModule({
      controllers: [UsersController],
      providers: [UsersService, { provide: PrismaService, useValue: mockPrisma }],
    }).compile();

    controller = module.get(UsersController);
  });

  it("UsersModule is defined", () => {
    expect(UsersModule).toBeDefined();
  });

  it("returns ok:true with an array of users", async () => {
    const result = await controller.getUsers();
    expect(result.ok).toBe(true);
    if (!result.ok) {
      return;
    }
    expect(Array.isArray(result.data)).toBe(true);
    expect(result.data.length).toBeGreaterThanOrEqual(MOCK_USER_COUNT);
  });

  it("users have the correct shape", async () => {
    const result = await controller.getUsers();
    if (!result.ok) {
      throw new Error("Expected ok:true");
    }
    const user = result.data[0];
    if (user === undefined) {
      throw new Error("No users in response");
    }
    expect(typeof user.id).toBe("string");
    expect(typeof user.email).toBe("string");
    expect(["admin", "member", "viewer"]).toContain(user.role);
  });
});
