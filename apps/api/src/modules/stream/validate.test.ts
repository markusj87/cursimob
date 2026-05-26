import { describe, expect, it } from "vitest";
import {
  authorizeStreamRun,
  filterReplayEvents,
  parseStreamRequest,
} from "./validate.js";

describe("parseStreamRequest", () => {
  it("parses valid run id and afterSeq", () => {
    expect(
      parseStreamRequest(
        { id: "550e8400-e29b-41d4-a716-446655440000" },
        { afterSeq: "12" },
      ),
    ).toEqual({
      runId: "550e8400-e29b-41d4-a716-446655440000",
      afterSeq: 12,
    });
  });

  it("rejects invalid run id", () => {
    expect(parseStreamRequest({ id: "not-a-uuid" }, {})).toBe(
      "validation_error",
    );
  });
});

describe("authorizeStreamRun", () => {
  it("returns forbidden when run is missing", () => {
    expect(authorizeStreamRun("user-1", null)).toBe("forbidden");
  });

  it("returns forbidden for another user", () => {
    expect(
      authorizeStreamRun("user-1", { userId: "user-2" }),
    ).toBe("forbidden");
  });

  it("allows owner access", () => {
    expect(
      authorizeStreamRun("user-1", { userId: "user-1" }),
    ).toBeNull();
  });
});

describe("filterReplayEvents", () => {
  it("returns only events after the client cursor", () => {
    expect(
      filterReplayEvents(
        [
          { seq: 1, payload: "a" },
          { seq: 2, payload: "b" },
          { seq: 3, payload: "c" },
        ],
        1,
      ),
    ).toEqual([
      { seq: 2, payload: "b" },
      { seq: 3, payload: "c" },
    ]);
  });
});
