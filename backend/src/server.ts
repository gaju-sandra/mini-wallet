import express, { type NextFunction, type Request, type Response } from "express";
import { loadAccounts } from "./csv.ts";
import { processTransfer } from "./wallet.ts";

const app = express();
const port: number = Number(process.env.PORT ?? 4000);
const accounts = loadAccounts("data/accounts.csv");

app.use(express.json());

// Runs when the request body cannot be read as JSON
app.use((error: Error, req: Request, res: Response, next: NextFunction) => {
  res.status(400).json({ error: "Request body must be valid JSON" });
});

app.get("/", (req, res) => {
  res.json({ message: "Mini wallet API is running" });
});

// Show one account
app.get("/accounts/:id", (req, res) => {
  const account = accounts.get(req.params.id);
  if (!account) {
    return res.status(404).json({ error: `Account ${req.params.id} does not exist` });
  }
  res.json(account);
});

// Make one transfer
app.post("/transfers", (req, res) => {
  const { from, to, amount } = req.body ?? {};
  if (typeof from !== "string" || typeof to !== "string" || typeof amount !== "number") {
    return res.status(400).json({ error: "from and to must be text, and amount must be a number" });
  }

  const result = processTransfer(accounts, { id: "API", from, to, amount });
  if (!result.ok) {
    return res.status(400).json({ error: result.reason });
  }
  res.status(201).json({ from, to, amount, fee: result.fee });
});

app.listen(port, () => {
  console.log(`Server running on http://localhost:${port}`);
});