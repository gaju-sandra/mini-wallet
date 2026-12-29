import { readFileSync } from "node:fs";
import type { Account, Transfer } from "../services/wallet.ts";

// Reads a CSV file, skips the header, and returns each row as a list of values
function readRows(path: string): string[][] {
  const lines = readFileSync(path, "utf8").trim().split(/\r?\n/);
  return lines.slice(1).map((line) => line.split(",").map((value) => value.trim()));
}

export function loadAccounts(path: string): Map<string, Account> {
  const accounts = new Map<string, Account>();
  for (const [id = "", name = "", balance] of readRows(path)) {
    accounts.set(id, { id, name, balance: Number(balance) });
  }
  return accounts;
}

export function loadTransfers(path: string): Transfer[] {
  return readRows(path).map(([id = "", from = "", to = "", amount]) => ({
    id,
    from,
    to,
    amount: Number(amount),
  }));
}