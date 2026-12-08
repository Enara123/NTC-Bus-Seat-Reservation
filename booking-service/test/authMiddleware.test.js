import { test, beforeEach } from "node:test";
import assert from "node:assert/strict";
import jwt from "jsonwebtoken";

process.env.JWT_SECRET = "test-secret";
process.env.TRUSTED_SERVICE_NAME = "booking-service";

const { default: authMiddleware } = await import("../middleware/authMiddleware.js");

const sign = (payload, opts = { expiresIn: "5m" }) =>
  jwt.sign(payload, process.env.JWT_SECRET, opts);

let res;
let nextCalled;
const next = () => {
  nextCalled = true;
};

beforeEach(() => {
  nextCalled = false;
  res = {
    statusCode: 200,
    body: undefined,
    status(code) {
      this.statusCode = code;
      return this;
    },
    json(body) {
      this.body = body;
      return this;
    },
  };
});

const request = (token, { method = "GET", path = "/booking" } = {}) => ({
  method,
  path,
  headers: token ? { authorization: `Bearer ${token}` } : {},
});

test("rejects a request without a bearer token", () => {
  authMiddleware(request(null), res, next);
  assert.equal(res.statusCode, 401);
  assert.equal(nextCalled, false);
});

test("rejects a token signed with the wrong secret", () => {
  const token = jwt.sign({ userId: 1 }, "wrong-secret");
  authMiddleware(request(token), res, next);
  assert.equal(res.statusCode, 401);
  assert.equal(res.body.message, "Invalid token");
});

test("rejects an expired token", () => {
  const token = sign({ userId: 1 }, { expiresIn: -10 });
  authMiddleware(request(token), res, next);
  assert.equal(res.statusCode, 401);
  assert.equal(res.body.message, "Token expired");
});

test("lets a trusted service token through without permission checks", () => {
  const token = sign({ service: "booking-service" });
  authMiddleware(request(token, { method: "DELETE" }), res, next);
  assert.equal(nextCalled, true);
});

test("allows a user whose role grants the access type for the resource", () => {
  const token = sign({
    userId: 1,
    permissions: [{ resource: "booking", accessType: "read,write" }],
  });
  authMiddleware(request(token, { method: "POST" }), res, next);
  assert.equal(nextCalled, true);
  assert.equal(res.statusCode, 200);
});

test("forbids a user without the needed access type", () => {
  const token = sign({
    userId: 1,
    permissions: [{ resource: "booking", accessType: "read" }],
  });
  authMiddleware(request(token, { method: "DELETE" }), res, next);
  assert.equal(res.statusCode, 403);
  assert.equal(nextCalled, false);
});

test("forbids a user whose permissions are for another resource", () => {
  const token = sign({
    userId: 1,
    permissions: [{ resource: "schedule", accessType: "read,write,update,delete" }],
  });
  authMiddleware(request(token), res, next);
  assert.equal(res.statusCode, 403);
});

test("returns 403, not a server error, when the token has no permissions", () => {
  const token = sign({ userId: 1 });
  authMiddleware(request(token), res, next);
  assert.equal(res.statusCode, 403);
});

test("returns 400 for an unsupported HTTP method", () => {
  const token = sign({ userId: 1, permissions: [] });
  authMiddleware(request(token, { method: "PATCH" }), res, next);
  assert.equal(res.statusCode, 400);
});
