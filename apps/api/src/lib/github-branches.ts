import { execFile } from "node:child_process";
import { promisify } from "node:util";

const execFileAsync = promisify(execFile);

const GITHUB_HOST = "github.com";
const MAX_PAGES = 3;
const PER_PAGE = 100;
const GIT_TIMEOUT_MS = 20_000;

export interface GitHubBranchList {
  items: string[];
  defaultBranch: string | null;
  /** True when branches could not be fetched. */
  manualEntry: boolean;
  suggestedBranches?: string[];
}

interface GitHubRepoResponse {
  default_branch?: string;
}

interface GitHubBranchResponse {
  name: string;
}

/** Parses owner/repo from a GitHub HTTPS URL. */
export function parseGitHubRepoUrl(
  repoUrl: string,
): { owner: string; repo: string } | null {
  let parsed: URL;
  try {
    parsed = new URL(repoUrl);
  } catch {
    return null;
  }
  if (parsed.hostname.replace(/^www\./, "") !== GITHUB_HOST) {
    return null;
  }
  const segments = parsed.pathname.split("/").filter(Boolean);
  if (segments.length < 2) {
    return null;
  }
  const owner = segments[0]!;
  const repo = segments[1]!.replace(/\.git$/, "");
  return { owner, repo };
}

/** Parses `git ls-remote --heads` output into branch names. */
export function parseGitLsRemoteHeads(stdout: string): string[] {
  const names = new Set<string>();
  for (const line of stdout.split("\n")) {
    const match = line.match(/refs\/heads\/(.+)$/);
    if (match?.[1]) {
      names.add(match[1]);
    }
  }
  return [...names];
}

function sortBranches(items: string[], defaultBranch: string | null): string[] {
  return [...items].sort((a, b) => {
    if (defaultBranch) {
      if (a === defaultBranch) return -1;
      if (b === defaultBranch) return 1;
    }
    return a.localeCompare(b);
  });
}

function guessDefaultBranch(items: string[]): string | null {
  if (items.includes("main")) return "main";
  if (items.includes("master")) return "master";
  if (items.includes("develop")) return "develop";
  return items[0] ?? null;
}

async function fetchDefaultBranchFromGitHub(
  owner: string,
  repo: string,
): Promise<string | null> {
  const headers = {
    Accept: "application/vnd.github+json",
    "User-Agent": "cursimob-api",
  };
  try {
    const repoRes = await fetch(
      `https://api.github.com/repos/${owner}/${repo}`,
      { headers },
    );
    if (!repoRes.ok) {
      return null;
    }
    const repoJson = (await repoRes.json()) as GitHubRepoResponse;
    return repoJson.default_branch ?? null;
  } catch {
    return null;
  }
}

async function listBranchesViaGitLsRemote(
  repoUrl: string,
): Promise<string[] | null> {
  const cloneUrl = repoUrl.replace(/\.git$/, "") + ".git";
  try {
    const { stdout } = await execFileAsync(
      "git",
      ["ls-remote", "--heads", cloneUrl],
      { timeout: GIT_TIMEOUT_MS, maxBuffer: 4 * 1024 * 1024 },
    );
    const items = parseGitLsRemoteHeads(stdout);
    return items.length > 0 ? items : null;
  } catch {
    return null;
  }
}

async function listBranchesViaGitHubApi(
  owner: string,
  repo: string,
): Promise<{ items: string[]; defaultBranch: string | null } | null> {
  const base = `https://api.github.com/repos/${owner}/${repo}`;
  const headers = {
    Accept: "application/vnd.github+json",
    "User-Agent": "cursimob-api",
  };

  const defaultBranch = await fetchDefaultBranchFromGitHub(owner, repo);
  const names = new Set<string>();

  try {
    for (let page = 1; page <= MAX_PAGES; page++) {
      const branchRes = await fetch(
        `${base}/branches?per_page=${PER_PAGE}&page=${page}`,
        { headers },
      );
      if (!branchRes.ok) {
        return null;
      }
      const pageItems = (await branchRes.json()) as GitHubBranchResponse[];
      if (pageItems.length === 0) {
        break;
      }
      for (const item of pageItems) {
        names.add(item.name);
      }
      if (pageItems.length < PER_PAGE) {
        break;
      }
    }
  } catch {
    return null;
  }

  if (names.size === 0) {
    return null;
  }

  return {
    items: sortBranches([...names], defaultBranch),
    defaultBranch,
  };
}

/** Lists branch names for a GitHub repository URL. */
export async function listGitHubBranches(
  repoUrl: string,
): Promise<GitHubBranchList> {
  const parsed = parseGitHubRepoUrl(repoUrl);
  if (!parsed) {
    return {
      items: [],
      defaultBranch: null,
      manualEntry: true,
      suggestedBranches: ["main", "master", "develop"],
    };
  }

  const { owner, repo } = parsed;

  const gitItems = await listBranchesViaGitLsRemote(repoUrl);
  if (gitItems) {
    const defaultBranch =
      (await fetchDefaultBranchFromGitHub(owner, repo)) ??
      guessDefaultBranch(gitItems);
    return {
      items: sortBranches(gitItems, defaultBranch),
      defaultBranch,
      manualEntry: false,
    };
  }

  const apiResult = await listBranchesViaGitHubApi(owner, repo);
  if (apiResult) {
    return {
      items: apiResult.items,
      defaultBranch: apiResult.defaultBranch,
      manualEntry: false,
    };
  }

  return {
    items: [],
    defaultBranch: null,
    manualEntry: true,
    suggestedBranches: ["main", "master", "develop"],
  };
}
