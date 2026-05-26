import { describe, expect, it } from "vitest";
import {
  isCursorSdkRunMode,
  isUnsupportedCloudRunMode,
} from "./run-modes.js";

describe("run-modes", () => {
  it("accepts agent and plan for cloud SDK", () => {
    expect(isCursorSdkRunMode("agent")).toBe(true);
    expect(isCursorSdkRunMode("plan")).toBe(true);
  });

  it("rejects ask and debug for cloud SDK", () => {
    expect(isCursorSdkRunMode("ask")).toBe(false);
    expect(isCursorSdkRunMode("debug")).toBe(false);
    expect(isUnsupportedCloudRunMode("ask")).toBe(true);
    expect(isUnsupportedCloudRunMode("debug")).toBe(true);
  });
});
