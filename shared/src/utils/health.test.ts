import { describe, expect, it } from "vitest";
import { HEALTH_STATUS_OK, HEALTH_STATUSES } from "../constants/health";
import { isHealthDegraded, isHealthOk } from "./index";

const NON_OK_STATUSES = HEALTH_STATUSES.filter((s) => s !== HEALTH_STATUS_OK);

describe("isHealthOk", () => {
  it("returns true when status is ok", () => {
    expect(isHealthOk(HEALTH_STATUS_OK)).toBe(true);
  });

  it("returns false when status is not ok", () => {
    for (const status of NON_OK_STATUSES) {
      expect(isHealthOk(status)).toBe(false);
    }
  });
});

describe("isHealthDegraded", () => {
  it("returns true when status is not ok", () => {
    for (const status of NON_OK_STATUSES) {
      expect(isHealthDegraded(status)).toBe(true);
    }
  });

  it("returns false when status is ok", () => {
    expect(isHealthDegraded(HEALTH_STATUS_OK)).toBe(false);
  });
});
