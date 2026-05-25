import type { ConnectionOptions } from "node:tls";

export type TlsMode = "true" | "false" | "auto";

export interface TlsEnv {
  nodeEnv: string;
  databaseUrl: string;
  databaseSsl: TlsMode;
  databaseSslRejectUnauthorized: boolean;
  databaseSslCa?: string;
  redisUrl: string;
  redisTls: TlsMode;
  redisTlsRejectUnauthorized: boolean;
  redisTlsCa?: string;
}

function readCa(ca: string | undefined): string | undefined {
  if (!ca?.trim()) {
    return undefined;
  }
  return ca;
}

function buildTlsOptions(
  rejectUnauthorized: boolean,
  ca?: string,
): ConnectionOptions {
  const options: ConnectionOptions = { rejectUnauthorized };
  const caMaterial = readCa(ca);
  if (caMaterial) {
    options.ca = caMaterial;
  }
  return options;
}

/** Resolves whether Postgres connections should use TLS. */
export function resolveDatabaseSslEnabled(env: TlsEnv): boolean {
  if (env.databaseSsl === "true") {
    return true;
  }
  if (env.databaseSsl === "false") {
    return false;
  }
  if (
    env.databaseUrl.includes("sslmode=disable") ||
    env.databaseUrl.includes("ssl=false")
  ) {
    return false;
  }
  if (
    env.databaseUrl.includes("sslmode=require") ||
    env.databaseUrl.includes("ssl=true")
  ) {
    return true;
  }
  return env.nodeEnv === "production";
}

/** Resolves whether Redis connections should use TLS. */
export function resolveRedisTlsEnabled(env: TlsEnv): boolean {
  if (env.redisTls === "true") {
    return true;
  }
  if (env.redisTls === "false") {
    return false;
  }
  if (env.redisUrl.startsWith("rediss://")) {
    return true;
  }
  return env.nodeEnv === "production";
}

/** Node-postgres `ssl` option derived from environment. */
export function postgresSslOption(
  env: TlsEnv,
): false | ConnectionOptions {
  if (!resolveDatabaseSslEnabled(env)) {
    return false;
  }
  return buildTlsOptions(
    env.databaseSslRejectUnauthorized,
    env.databaseSslCa,
  );
}

/** ioredis `tls` option derived from environment. */
export function redisTlsOption(env: TlsEnv): ConnectionOptions | undefined {
  if (!resolveRedisTlsEnabled(env)) {
    return undefined;
  }
  return buildTlsOptions(env.redisTlsRejectUnauthorized, env.redisTlsCa);
}
