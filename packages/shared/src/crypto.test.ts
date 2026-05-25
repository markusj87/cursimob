import { describe, expect, it } from "vitest";
import { CryptoService } from "./crypto.js";

describe("CryptoService", () => {
  const svc = CryptoService.fromEnv("dev-master-key-32-bytes-minimum!!");

  it("round-trips encryption", () => {
    const plain = "sk-cursor-test-key-abcdef";
    const enc = svc.encrypt(plain);
    const dec = svc.decrypt(enc);
    expect(dec).toBe(plain);
  });

  it("uses unique nonces", () => {
    const a = svc.encrypt("same-key");
    const b = svc.encrypt("same-key");
    expect(a.nonce).not.toBe(b.nonce);
  });

  it("masks suffix", () => {
    expect(svc.maskSuffix("abcdefghij")).toBe("...ghij");
  });
});
