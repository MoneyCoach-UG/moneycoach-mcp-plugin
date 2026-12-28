# MoneyCoach for Hermes Agent

Ask Hermes about your own money, using your MoneyCoach data: spending, bills due soon, budgets, savings goals, cash flow, account balances and net worth. MoneyCoach is a personal finance app for iPhone, iPad, Mac and Apple Watch.

The connection is read-only. Hermes can't add, change or delete anything in MoneyCoach, and it can't move money. MoneyCoach gives information, not financial advice.

## What you need

1. The MoneyCoach app on iPhone, iPad or Mac, and a MoneyCoach account.
2. Premium Max on that account (a paid subscription).
3. MCP & AI turned on in the app (Settings > MCP & AI), and the first upload finished. MCP & AI is not available for a shared Family ledger.

## Install and connect

```
hermes plugins install moneycoach
hermes plugins enable moneycoach
hermes mcp login moneycoach
```

The last command opens the MoneyCoach sign-in page in your browser. Sign in, approve read access, then start a new Hermes session. The first sign-in needs a person at a browser, so do it before you use MoneyCoach in a scheduled job.

Then ask, for example:

- "How much did I spend last month, by category?"
- "What bills are due in the next two weeks?"
- "Am I over budget this month?"
- "What is my net worth?"

Guide: https://moneycoach.ai/guides/how-to-connect-moneycoach-to-hermes-agent

## What is in the package

- `plugin.json` and `mcp.json`: one hosted MCP server, `https://mcp.moneycoach.ai/mcp`.
- `skills/moneycoach-finance`: which tool answers which question, and the rules for reading the numbers.

There is no executable code, no key and no secret.

## Your data

- **Network:** tool calls go to `mcp.moneycoach.ai`, run by MoneyCoach. The results (accounts, balances, transactions, budgets, goals and bills) go into the model's context, so your model provider sees them too.
- **Cloud copy:** MoneyCoach answers from a copy of your data that the app uploads after you turn on MCP & AI. It is stored in Germany. "Delete Shared Data and Disconnect" in the app (Settings > MCP & AI) erases it and disconnects all assistants. It is also erased after 90 days without activity. Encrypted backups are deleted within 15 days. Answers that Hermes already received stay in Hermes and with your model provider.
- **Names:** payee and merchant names, and transaction descriptions, are off by default. You turn them on in the app.
- **Sign-in:** OAuth in the browser with read access only. Hermes stores the token. The package never sees your password.
- **Hosted tools:** the server provides the tools, so MoneyCoach can change them without a new version of this package. All 12 tools are read-only today.
- **Logs:** MoneyCoach keeps access and security logs: which assistant accessed what kind of data and when, never the data itself.
- The package has no telemetry and starts no background process.

Privacy policy: https://moneycoach.ai/privacy-policy

## Help

Support: https://moneycoach.ai/support · Terms: https://moneycoach.ai/terms-of-use
