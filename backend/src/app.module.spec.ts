import "reflect-metadata";
import { describe, expect, it } from "bun:test";
// Import to ensure app.module.ts is included in LCOV
import { AppModule } from "./app.module";

describe("AppModule", () => {
  it("is defined", () => {
    expect(AppModule).toBeDefined();
  });
});
