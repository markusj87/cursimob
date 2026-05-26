import { describe, expect, it, vi } from "vitest";
import type { Database } from "../../db/index.js";
import { KeysService } from "./service.js";

describe("KeysService.deleteKey", () => {
  it("deletes the stored key for the user", async () => {
    const deleteWhere = vi.fn().mockResolvedValue(undefined);
    const deleteFn = vi.fn().mockReturnValue({ where: deleteWhere });
    const insertValues = vi.fn().mockResolvedValue(undefined);
    const insert = vi.fn().mockReturnValue({ values: insertValues });
    const db = {
      delete: deleteFn,
      insert,
    } as unknown as Database;
    const service = new KeysService(
      db,
      {} as never,
      {} as never,
    );

    await service.deleteKey({ userId: "user-1" });

    expect(deleteFn).toHaveBeenCalledOnce();
    expect(deleteWhere).toHaveBeenCalledOnce();
    expect(insertValues).toHaveBeenCalledWith(
      expect.objectContaining({
        userId: "user-1",
        action: "key_deleted",
      }),
    );
  });
});
