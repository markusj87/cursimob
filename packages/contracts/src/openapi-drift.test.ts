import { readFileSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";
import { parse as parseYaml } from "yaml";
import { afterAll, describe, expect, it } from "vitest";
import { buildApp } from "../../../apps/api/src/app.js";

const HTTP_METHODS = new Set([
  "get",
  "post",
  "put",
  "patch",
  "delete",
  "head",
  "options",
]);

const NON_API_PATHS = new Set(["/healthz", "/readyz", "/metrics"]);

function normalizeFastifyPath(path: string): string {
  const withoutPrefix = path.replace(/^\/v1(?=\/|$)/, "") || "/";
  return withoutPrefix.replace(/:([^/]+)/g, "{$1}");
}

function routeKey(method: string, path: string): string {
  return `${method.toUpperCase()} ${path}`;
}

function treeDepth(line: string): number {
  const branchAt = line.search(/[├└]/);
  if (branchAt < 0) {
    return 0;
  }
  return Math.floor(branchAt / 4);
}

function collectOpenApiRoutes(spec: Record<string, unknown>): Set<string> {
  const routes = new Set<string>();
  const paths = spec.paths as Record<string, Record<string, unknown>>;
  for (const [path, operations] of Object.entries(paths)) {
    for (const [method] of Object.entries(operations)) {
      if (HTTP_METHODS.has(method.toLowerCase())) {
        routes.add(routeKey(method, path));
      }
    }
  }
  return routes;
}

function joinRoutePath(parent: string, segment: string): string {
  if (segment.startsWith("/v1/") || segment === "/v1") {
    return segment;
  }
  if (segment.startsWith("/")) {
    return `${parent}${segment}`;
  }
  return `${parent}/${segment}`;
}

function collectFastifyRoutes(printOutput: string): Set<string> {
  const routes = new Set<string>();
  const pathStack: string[] = [""];
  const depthStack: number[] = [-1];

  for (const line of printOutput.split("\n")) {
    if (
      !line.trim() ||
      line.includes("(empty root node)") ||
      line.includes("* (OPTIONS)")
    ) {
      continue;
    }

    const match = line.match(
      /([/:a-zA-Z0-9_{}-]+(?:\/[:a-zA-Z0-9_{}-]+)*)\s+\(([^)]+)\)/,
    );
    if (!match) {
      continue;
    }

    const depth = treeDepth(line);
    while (depthStack.length > 0 && depthStack[depthStack.length - 1]! >= depth) {
      depthStack.pop();
      pathStack.pop();
    }

    const parent = pathStack[pathStack.length - 1] ?? "";
    const fullPath = joinRoutePath(parent, match[1]!);
    pathStack.push(fullPath);
    depthStack.push(depth);

    if (NON_API_PATHS.has(normalizeFastifyPath(fullPath))) {
      continue;
    }

    for (const method of match[2]!.split(", ")) {
      const upper = method.trim().toUpperCase();
      if (upper === "HEAD" || upper === "OPTIONS") {
        continue;
      }
      routes.add(routeKey(upper, normalizeFastifyPath(fullPath)));
    }
  }

  return routes;
}

describe("openapi drift", () => {
  let app: Awaited<ReturnType<typeof buildApp>> | undefined;

  afterAll(async () => {
    await app?.close();
  });

  it("matches Fastify /v1 routes with OpenAPI paths", async () => {
    app = await buildApp();
    const openapiPath = join(
      dirname(fileURLToPath(import.meta.url)),
      "../openapi.yaml",
    );
    const spec = parseYaml(readFileSync(openapiPath, "utf8")) as Record<
      string,
      unknown
    >;

    const openapiRoutes = collectOpenApiRoutes(spec);
    const fastifyRoutes = collectFastifyRoutes(
      app.printRoutes({ commonPrefix: false }),
    );

    const missingFromOpenapi = [...fastifyRoutes]
      .filter((route) => !openapiRoutes.has(route))
      .sort();
    const missingFromFastify = [...openapiRoutes]
      .filter((route) => !fastifyRoutes.has(route))
      .sort();

    expect(
      missingFromOpenapi,
      `Fastify routes missing from OpenAPI:\n${missingFromOpenapi.join("\n")}`,
    ).toEqual([]);
    expect(
      missingFromFastify,
      `OpenAPI routes missing from Fastify:\n${missingFromFastify.join("\n")}`,
    ).toEqual([]);
  });
});
