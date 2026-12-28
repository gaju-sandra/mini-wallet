# Mini Wallet

A small program that processes a batch of transfers between accounts, applies the bank's rules, and prints the result. It also has a REST API and a mobile app.

- **Part A:** TypeScript program in `backend`
- **Part B:** REST API in `backend`
- **Extra:** Flutter mobile app in `frontend`

## Run Part A

You need [Node.js](https://nodejs.org) version 24 or newer.

```
git clone https://github.com/gaju-sandra/mini-wallet.git
cd mini-wallet/backend
npm install
npm start
```

`npm start` prints the final balances, the total fees and the rejected transfers. `npm test` runs the automated tests.

## Run the API

In the `backend` folder:

```
npm run dev
```

The API starts on http://localhost:4000.

| Method | URL | What it does |
|---|---|---|
| GET | `/accounts` | Shows all accounts |
| GET | `/accounts/{id}` | Shows one account |
| GET | `/transfers` | Shows the transfers made through the API |
| POST | `/transfers` | Makes one transfer |

Example body for `POST /transfers`:

```json
{ "from": "1000123401", "to": "1000123402", "amount": 20000 }
```

A successful transfer returns `201` with the fee. A rejected transfer returns `400` with the reason.

## Run the mobile app

You need [Flutter](https://flutter.dev) and an Android phone or emulator. Keep the API running, then open a second terminal in the `frontend` folder:

```
adb reverse tcp:4000 tcp:4000
flutter run
```

`adb reverse` lets the phone reach the API on the computer. `flutter test` runs the app's tests.

## Run with Docker

In the `backend` folder:

```
docker build -t mini-wallet .
docker run --rm mini-wallet npm start
docker run --rm -p 4000:4000 mini-wallet
```

The second command prints the Part A report. The third one starts the API on http://localhost:4000.

GitHub Actions checks the types, runs the backend tests and builds the Docker image on every push.

## Rules

- A transfer is rejected if an account does not exist, the amount is zero or negative, the sender and receiver are the same, or the sender cannot pay the amount plus the fee.
- Transfers above 10,000 RWF have a 1% fee, rounded down and paid by the sender. Transfers of 10,000 RWF or less are free.

## Assumptions

- Amounts are whole francs, so an amount with decimals is rejected.
- If a transfer breaks more than one rule, only the first reason is shown.
- Names in the CSV files do not contain commas.
- Collected fees are added to a total and are not paid into an account.
- Balances are kept in memory. The API starts from `accounts.csv` and returns to those balances when it restarts.
- There is no login, so the app shows all accounts, like a screen for bank staff.

## What I would improve with more time

- Save accounts and transfers in a PostgreSQL database, using database transactions.
- Add login, so customers only see and use their own account.
- Add automated tests for the API and the CSV reader.
- Report broken CSV rows clearly.
