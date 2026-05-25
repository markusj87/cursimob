import jwt from "jsonwebtoken";
import type { JwtPayload } from "./auth-middleware.js";

/** Verifies an access JWT with a single shared configuration. */
export function verifyAccessToken(
  token: string,
  secret: string,
): JwtPayload {
  return jwt.verify(token, secret, {
    algorithms: ["HS256"],
  }) as JwtPayload;
}

/** Extracts bearer token from Authorization header or Sec-WebSocket-Protocol. */
export function extractBearerToken(
  authorization: string | undefined,
  protocolHeader: string | undefined,
): string | null {
  if (authorization?.startsWith("Bearer ")) {
    return authorization.slice("Bearer ".length).trim();
  }
  if (protocolHeader) {
    for (const part of protocolHeader.split(",")) {
      const trimmed = part.trim();
      if (trimmed.startsWith("bearer.")) {
        return trimmed.slice("bearer.".length);
      }
    }
  }
  return null;
}
