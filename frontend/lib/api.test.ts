import { describe, expect, it, spyOn } from "bun:test";
import type { ApiResult, HealthStatus, User } from "@myproject/shared";
import { IsoTimestampSchema, SemanticVersionSchema } from "@myproject/shared";
import { getHealth, getUsers } from "./api";

const mockUser: User = {
  id: "usr_1",
  email: "alice@example.com",
  name: "Alice",
  role: "admin",
  createdAt: "2024-01-01T00:00:00.000Z",
};

const healthFixture = {
  version: "1.0.0",
  timestamp: "2024-01-01T00:00:00.000Z",
};

const mockHealth: HealthStatus = {
  status: "ok",
  message: "database fixture",
  version: SemanticVersionSchema.parse(healthFixture.version),
  timestamp: IsoTimestampSchema.parse(healthFixture.timestamp),
};

function makeFetchMock(body: unknown) {
  // type-coverage:ignore-next-line
  const impl = (async () => new Response(JSON.stringify(body))) as unknown as typeof fetch;
  return spyOn(globalThis, "fetch").mockImplementation(impl);
}

describe("getUsers()", () => {
  it("returns users array on success response", async () => {
    const payload: ApiResult<User[]> = { ok: true, data: [mockUser] };
    const spy = makeFetchMock(payload);
    try {
      expect(await getUsers()).toEqual([mockUser]);
    } finally {
      spy.mockRestore();
    }
  });

  it("throws the error message on failure response", async () => {
    const payload: ApiResult<User[]> = { ok: false, error: "unauthorized" };
    const spy = makeFetchMock(payload);
    try {
      await expect(getUsers()).rejects.toThrow("unauthorized");
    } finally {
      spy.mockRestore();
    }
  });
});

describe("getHealth()", () => {
  it("returns health status on success response", async () => {
    const payload: ApiResult<HealthStatus> = { ok: true, data: mockHealth };
    const spy = makeFetchMock(payload);
    try {
      expect(await getHealth()).toEqual(mockHealth);
    } finally {
      spy.mockRestore();
    }
  });

  it("throws the error message on failure response", async () => {
    const payload: ApiResult<HealthStatus> = { ok: false, error: "service down" };
    const spy = makeFetchMock(payload);
    try {
      await expect(getHealth()).rejects.toThrow("service down");
    } finally {
      spy.mockRestore();
    }
  });
});
