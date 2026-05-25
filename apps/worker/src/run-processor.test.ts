import { describe, expect, it } from "vitest";
import {
  shouldResumeExistingRun,
  shouldSkipTerminalRun,
} from "./run-processor.js";

describe("run-processor guards", () => {
  it("skips terminal runs before worker processing", () => {
    expect(shouldSkipTerminalRun("done")).toBe(true);
    expect(shouldSkipTerminalRun("error")).toBe(true);
    expect(shouldSkipTerminalRun("cancelling")).toBe(false);
    expect(shouldSkipTerminalRun("queued")).toBe(false);
  });

  it("resumes only running runs with a cursorRunId", () => {
    expect(
      shouldResumeExistingRun({ status: "running", cursorRunId: "run-1" }),
    ).toBe(true);
    expect(
      shouldResumeExistingRun({ status: "running", cursorRunId: null }),
    ).toBe(false);
    expect(
      shouldResumeExistingRun({ status: "queued", cursorRunId: "run-1" }),
    ).toBe(false);
  });
});
