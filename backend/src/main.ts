import { loadAccounts, loadTransfers } from "./utils/csv.ts";
import { processTransfer } from "./services/wallet.ts";

const accounts = loadAccounts("data/accounts.csv");
const transfers = loadTransfers("data/transfers.csv");

let totalFees = 0;
const rejected: { id: string; reason: string }[] = [];

for (const transfer of transfers) {
  const result = processTransfer(accounts, transfer);
  if (result.ok) {
    totalFees += result.fee;
  } else {
    rejected.push({ id: transfer.id, reason: result.reason });
  }
}

console.log("FINAL BALANCES");
for (const account of accounts.values()) {
  console.log(`${account.id}  ${account.name.padEnd(22)} ${account.balance} RWF`);
}

console.log(`\nTOTAL FEES: ${totalFees} RWF`);

console.log("\nREJECTED TRANSFERS");
for (const { id, reason } of rejected) {
  console.log(`${id}: ${reason}`);
}
