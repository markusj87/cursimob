import { createCipheriv, createDecipheriv, randomBytes } from "node:crypto";

const ALGORITHM = "aes-256-gcm";
const KEY_BYTES = 32;

/** Envelope encryption for Cursor API keys at rest. */
export class CryptoService {
  constructor(private readonly masterKey: Buffer) {
    if (masterKey.length !== KEY_BYTES) {
      throw new Error("KEY_ENCRYPTION_KEY must be 32 bytes");
    }
  }

  static fromEnv(keyMaterial: string): CryptoService {
    const buf = Buffer.alloc(KEY_BYTES);
    const source = Buffer.from(keyMaterial, "utf8");
    source.copy(buf, 0, 0, Math.min(source.length, KEY_BYTES));
    return new CryptoService(buf);
  }

  /** Encrypts plaintext with a per-record data key wrapped by the master key. */
  encrypt(plaintext: string): {
    ciphertext: string;
    nonce: string;
    authTag: string;
    wrappedDataKey: string;
  } {
    const dataKey = randomBytes(KEY_BYTES);
    const nonce = randomBytes(12);
    const cipher = createCipheriv(ALGORITHM, dataKey, nonce);
    const encrypted = Buffer.concat([
      cipher.update(plaintext, "utf8"),
      cipher.final(),
    ]);
    const authTag = cipher.getAuthTag();
    const wrapped = this.wrapKey(dataKey);
    return {
      ciphertext: encrypted.toString("base64"),
      nonce: nonce.toString("base64"),
      authTag: authTag.toString("base64"),
      wrappedDataKey: wrapped.toString("base64"),
    };
  }

  /** Decrypts a stored key record. */
  decrypt(record: {
    ciphertext: string;
    nonce: string;
    authTag: string;
    wrappedDataKey: string;
  }): string {
    const dataKey = this.unwrapKey(Buffer.from(record.wrappedDataKey, "base64"));
    const decipher = createDecipheriv(
      ALGORITHM,
      dataKey,
      Buffer.from(record.nonce, "base64"),
    );
    decipher.setAuthTag(Buffer.from(record.authTag, "base64"));
    return Buffer.concat([
      decipher.update(Buffer.from(record.ciphertext, "base64")),
      decipher.final(),
    ]).toString("utf8");
  }

  maskSuffix(key: string): string {
    return key.length <= 4 ? "****" : `...${key.slice(-4)}`;
  }

  private wrapKey(dataKey: Buffer): Buffer {
    const nonce = randomBytes(12);
    const cipher = createCipheriv(ALGORITHM, this.masterKey, nonce);
    const wrapped = Buffer.concat([cipher.update(dataKey), cipher.final()]);
    const tag = cipher.getAuthTag();
    return Buffer.concat([nonce, tag, wrapped]);
  }

  private unwrapKey(blob: Buffer): Buffer {
    const nonce = blob.subarray(0, 12);
    const tag = blob.subarray(12, 28);
    const wrapped = blob.subarray(28);
    const decipher = createDecipheriv(ALGORITHM, this.masterKey, nonce);
    decipher.setAuthTag(tag);
    return Buffer.concat([decipher.update(wrapped), decipher.final()]);
  }
}
