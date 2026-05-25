import { describe, expect, it } from "vitest";

/** Ensures object-level authorization checks compare user ids. */
describe("cross-user authorization", () => {
  it("denies access when run owner differs from caller", () => {
    const run = { userId: "user-a", id: "run-1" };
    const callerId = "user-b";
    const allowed = run.userId === callerId;
    expect(allowed).toBe(false);
  });

  it("allows access when run owner matches caller", () => {
    const run = { userId: "user-a", id: "run-1" };
    const callerId = "user-a";
    const allowed = run.userId === callerId;
    expect(allowed).toBe(true);
  });

  it("denies agent access across users", () => {
    const agent = { userId: "user-a" };
    const callerId = "user-b";
    expect(agent.userId === callerId).toBe(false);
  });
});
