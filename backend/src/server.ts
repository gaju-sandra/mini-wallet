import express from "express";

const app = express();
const port: number = Number(process.env.PORT ?? 4000);

app.use(express.json());

app.get("/", (req, res) => {
  res.json({ message: "Mini wallet API is running" });
});

app.listen(port, () => {
  console.log(`Server running on http://localhost:${port}`);
});