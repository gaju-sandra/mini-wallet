import { test } from "node:test";
import assert from "node:assert/strict";
import { calculateFee, processTransfer, type Account } from "../src/services/wallet.ts";

// Fresh accounts for each test: A has 50,000 RWF and B has 0
function makeAccounts(): Map<string, Account> {
  return new Map([
    ["A", { id: "A", name: "Alice", balance: 50_000 }],
    ["B", { id: "B", name: "Bob", balance: 0 }],
  ]);
}

test("fee is free up to 10,000, then 1% rounded down", () => {
  assert.equal(calculateFee(10_000), 0);
  assert.equal(calculateFee(10_001), 100);
  assert.equal(calculateFee(20_099), 200);
});

test("a valid transfer moves the money and charges only the sender", () => {
  const accounts = makeAccounts();
  const result = processTransfer(accounts, { id: "T1", from: "A", to: "B", amount: 20_000 });
  assert.deepEqual(result, { ok: true, fee: 200 });
  assert.equal(accounts.get("A")?.balance, 29_800);
  assert.equal(accounts.get("B")?.balance, 20_000);
});

test("bad transfers are rejected and balances do not change", () => {
  const cases = [
    { from: "X", to: "B", amount: 100, reason: /Sender account X does not exist/ },
    { from: "A", to: "X", amount: 100, reason: /Receiver account X does not exist/ },
    { from: "A", to: "B", amount: 0, reason: /greater than zero/ },
    { from: "A", to: "B", amount: -5, reason: /greater than zero/ },
    { from: "A", to: "A", amount: 100, reason: /same account/ },
    { from: "A", to: "B", amount: 50_000, reason: /Insufficient balance/ }, // no room for the fee
  ];
  for (const { reason, ...transfer } of cases) {
    const accounts = makeAccounts();
    const result = processTransfer(accounts, { id: "T1", ...transfer });
    assert.ok(!result.ok);
    assert.match(result.reason, reason);
    assert.deepEqual(accounts, makeAccounts());
  }
});