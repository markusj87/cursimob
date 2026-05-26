import { describe, expect, it } from "vitest";
import {
  shouldDeferStartWithoutCursorRunId,
  shouldResumeExistingRun,
  shouldSkipTerminalRun,
} from "./run-processor-guards.js";

describe("run-processor guards", () => {
  it("skips terminal runs before worker processing", () => {
    expect(shouldSkipTerminalRun("done")).toBe(true);
    expect(shouldSkipTerminalRun("error")).toBe(true);
    expect(shouldSkipTerminalRun("cancelling")).toBe(false);
    expect(shouldSkipTerminalRun("queued")).toBe(false);
  });

  it("resumes running runs with a cursorRunId", () => {
    expect(
      shouldResumeExistingRun({ status: "running", cursorRunId: "run-1" }),
    ).toBe(true);
    expect(
      shouldResumeExistingRun({ status: "cancelling", cursorRunId: "run-1" }),
    ).toBe(false);
    expect(
      shouldResumeExistingRun({ status: "running", cursorRunId: null }),
    ).toBe(false);
    expect(
      shouldResumeExistingRun({ status: "queued", cursorRunId: "run-1" }),
    ).toBe(false);
  });

  it("defers startRun when running without a cursorRunId", () => {
    expect(
      shouldDeferStartWithoutCursorRunId({
        status: "running",
        cursorRunId: null,
      }),
    ).toBe(true);
    expect(
      shouldDeferStartWithoutCursorRunId({
        status: "running",
        cursorRunId: "run-1",
      }),
    ).toBe(false);
    expect(
      shouldDeferStartWithoutCursorRunId({
        status: "queued",
        cursorRunId: null,
      }),
    ).toBe(false);
  });
});
