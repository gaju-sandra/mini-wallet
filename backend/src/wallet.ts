export type Account = { id: string; name: string; balance: number };
export type Transfer = { id: string; from: string; to: string; amount: number };
export type Result = { ok: true; fee: number } | { ok: false; reason: string };

// 1% above 10,000 RWF, rounded down. 10,000 or less is free.
export function calculateFee(amount: number): number {
  return amount > 10_000 ? Math.floor(amount / 100) : 0;
}

// Checks the rules, then moves the money if every rule passes
export function processTransfer(accounts: Map<string, Account>, transfer: Transfer): Result {
  const { from, to, amount } = transfer;
  const sender = accounts.get(from);
  const receiver = accounts.get(to);

  if (!sender) return { ok: false, reason: `Sender account ${from} does not exist` };
  if (!receiver) return { ok: false, reason: `Receiver account ${to} does not exist` };
  if (!Number.isInteger(amount)) return { ok: false, reason: "Amount must be a whole number" };
  if (amount <= 0) return { ok: false, reason: "Amount must be greater than zero" };
  if (from === to) return { ok: false, reason: "Sender and receiver are the same account" };

  const fee = calculateFee(amount);
  if (sender.balance < amount + fee) {
    return {
      ok: false,
      reason: `Insufficient balance: needs ${amount + fee} RWF, has ${sender.balance} RWF`,
    };
  }

  sender.balance -= amount + fee;
  receiver.balance += amount;
  return { ok: true, fee };
}