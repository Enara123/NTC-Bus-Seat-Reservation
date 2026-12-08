import { test } from "node:test";
import assert from "node:assert/strict";
import { hashPassword, verifyPassword, toPublicUser } from "../src/utils/password.js";

test("stores a bcrypt hash, not the password itself", async () => {
  const hash = await hashPassword("s3cret-pass");
  assert.notEqual(hash, "s3cret-pass");
  assert.match(hash, /^\$2[aby]\$10\$/);
});

test("hashes the same password differently each time (salted)", async () => {
  const [a, b] = await Promise.all([hashPassword("same"), hashPassword("same")]);
  assert.notEqual(a, b);
});

test("verifies the right password", async () => {
  const hash = await hashPassword("s3cret-pass");
  assert.equal(await verifyPassword("s3cret-pass", hash), true);
});

test("rejects a wrong password", async () => {
  const hash = await hashPassword("s3cret-pass");
  assert.equal(await verifyPassword("wrong-pass", hash), false);
});

test("rejects a missing password or hash", async () => {
  assert.equal(await verifyPassword("", "x"), false);
  assert.equal(await verifyPassword("x", undefined), false);
});

test("never returns the password hash to the client", () => {
  const plain = { userId: 1, username: "kamal", password: "$2a$10$hash" };
  assert.deepEqual(toPublicUser(plain), { userId: 1, username: "kamal" });

  const model = { get: () => ({ userId: 2, username: "nimal", password: "$2a$10$hash" }) };
  assert.deepEqual(toPublicUser(model), { userId: 2, username: "nimal" });
});
