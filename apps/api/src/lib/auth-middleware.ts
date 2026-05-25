import type { FastifyReply, FastifyRequest } from "fastify";
import type { AppDeps } from "../app.js";

export interface JwtPayload {
  sub: string;
  email: string;
}

/** Verifies JWT and attaches userId to the request. */
export async function requireAuth(
  request: FastifyRequest,
  reply: FastifyReply,
): Promise<void> {
  try {
    const payload = await request.jwtVerify<JwtPayload>();
    request.userId = payload.sub;
  } catch {
    reply.status(401).send({
      code: "unauthorized",
      message: "Authentication required",
      retryable: false,
    });
    return;
  }
}

declare module "fastify" {
  interface FastifyRequest {
    userId?: string;
  }
}

/** Sends a typed API error response. */
export function sendError(
  reply: FastifyReply,
  status: number,
  body: {
    code: string;
    message: string;
    retryable: boolean;
    details?: Record<string, unknown>;
  },
): void {
  reply.status(status).send(body);
}

/** Creates a new UUID v7 identifier. */
export { uuidv7 as newId } from "uuidv7";

/** Hashes refresh tokens for storage. */
export async function hashToken(token: string): Promise<string> {
  const data = new TextEncoder().encode(token);
  const digest = await crypto.subtle.digest("SHA-256", data);
  return Buffer.from(digest).toString("hex");
}

/** Generates a cryptographically secure refresh token. */
export function generateRefreshToken(): string {
  return Buffer.from(crypto.getRandomValues(new Uint8Array(32))).toString(
    "base64url",
  );
}

export type { AppDeps };
