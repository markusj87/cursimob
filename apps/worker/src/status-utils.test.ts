import { describe, expect, it } from "vitest";
import { mapSdkTerminalStatus, shouldSkipRunProcessing } from "./status-utils.js";

describe("mapSdkTerminalStatus", () => {
  it("maps finished to done", () => {
    expect(mapSdkTerminalStatus("FINISHED")).toBe("done");
  });

  it("maps error to error", () => {
    expect(mapSdkTerminalStatus("error")).toBe("error");
  });

  it("maps cancelled to cancelled", () => {
    expect(mapSdkTerminalStatus("Cancelled")).toBe("cancelled");
  });

  it("returns null for active runs", () => {
    expect(mapSdkTerminalStatus("running")).toBeNull();
  });
});

describe("shouldSkipRunProcessing", () => {
  it("skips terminal and cancelling statuses", () => {
    expect(shouldSkipRunProcessing("done")).toBe(true);
    expect(shouldSkipRunProcessing("error")).toBe(true);
    expect(shouldSkipRunProcessing("cancelling")).toBe(true);
  });

  it("processes queued and running runs", () => {
    expect(shouldSkipRunProcessing("queued")).toBe(false);
    expect(shouldSkipRunProcessing("running")).toBe(false);
  });
});
