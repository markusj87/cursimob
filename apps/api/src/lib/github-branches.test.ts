import { describe, expect, it } from "vitest";
import {
  parseGitHubRepoUrl,
  parseGitLsRemoteHeads,
} from "./github-branches.js";

describe("parseGitHubRepoUrl", () => {
  it("parses standard GitHub HTTPS URLs", () => {
    expect(
      parseGitHubRepoUrl("https://github.com/markusj87/appbuilder"),
    ).toEqual({ owner: "markusj87", repo: "appbuilder" });
  });

  it("strips .git suffix", () => {
    expect(
      parseGitHubRepoUrl("https://github.com/org/repo.git"),
    ).toEqual({ owner: "org", repo: "repo" });
  });

  it("rejects non-GitHub hosts", () => {
    expect(parseGitHubRepoUrl("https://gitlab.com/org/repo")).toBeNull();
  });
});

describe("parseGitLsRemoteHeads", () => {
  it("extracts branch names from git ls-remote output", () => {
    const stdout = [
      "abc123\trefs/heads/main",
      "def456\trefs/heads/feature/foo",
    ].join("\n");
    expect(parseGitLsRemoteHeads(stdout)).toEqual(["main", "feature/foo"]);
  });
});
