import { describe, expect, it } from "vitest";
import {
  postgresSslOption,
  redisTlsOption,
  resolveDatabaseSslEnabled,
  resolveRedisTlsEnabled,
  type TlsEnv,
} from "./tls.js";

const baseEnv: TlsEnv = {
  nodeEnv: "development",
  databaseUrl: "postgresql://cursimob:cursimob@localhost:5432/cursimob",
  databaseSsl: "auto",
  databaseSslRejectUnauthorized: true,
  redisUrl: "redis://localhost:6379",
  redisTls: "auto",
  redisTlsRejectUnauthorized: true,
};

describe("resolveDatabaseSslEnabled", () => {
  it("defaults off in development", () => {
    expect(resolveDatabaseSslEnabled(baseEnv)).toBe(false);
  });

  it("defaults on in production", () => {
    expect(
      resolveDatabaseSslEnabled({ ...baseEnv, nodeEnv: "production" }),
    ).toBe(true);
  });

  it("respects explicit false in production", () => {
    expect(
      resolveDatabaseSslEnabled({
        ...baseEnv,
        nodeEnv: "production",
        databaseSsl: "false",
      }),
    ).toBe(false);
  });
});

describe("resolveRedisTlsEnabled", () => {
  it("detects rediss URLs", () => {
    expect(
      resolveRedisTlsEnabled({
        ...baseEnv,
        redisUrl: "rediss://cache.example.com:6379",
      }),
    ).toBe(true);
  });
});

describe("tls options", () => {
  it("returns false ssl when disabled", () => {
    expect(postgresSslOption(baseEnv)).toBe(false);
    expect(redisTlsOption(baseEnv)).toBeUndefined();
  });

  it("returns tls options when enabled", () => {
    const env = { ...baseEnv, nodeEnv: "production" };
    expect(postgresSslOption(env)).toEqual({ rejectUnauthorized: true });
    expect(redisTlsOption(env)).toEqual({ rejectUnauthorized: true });
  });
});
