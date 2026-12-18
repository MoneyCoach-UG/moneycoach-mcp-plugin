# MoneyCoach - Personal Finance

Ask Claude about your own money, using your MoneyCoach data. MoneyCoach is a personal finance and budgeting app for iPhone, iPad, Mac and Apple Watch. This plugin connects Claude to MoneyCoach and adds four ready-made jobs that you can repeat every month.

It is read-only. Claude can look at your accounts, budgets, bills and spending. It can't add, change or delete anything, and it can't move money. MoneyCoach gives information, not financial advice.

## What you can do

| Job | Ask Claude | Shortcut |
|---|---|---|
| Set up and check the connection | "Set up MoneyCoach", "MoneyCoach shows no data" | `/moneycoach:setup` |
| Monthly money review | "How did I do last month?", "Where did my money go?", "Did I stay on budget?" | `/moneycoach:monthly-review` |
| Subscription check | "What subscriptions do I pay for?", "What does that cost per year?" | `/moneycoach:subscription-check` |
| Bills forecast | "What bills are due in the next two weeks?", "What's due this week?" | `/moneycoach:bills-forecast` |

You can also ask anything else the MoneyCoach connector supports: your net worth, account balances, budgets, savings goals, cash flow, and single transactions. Claude uses these 12 read-only tools: `list_accounts`, `get_account_details`, `list_budgets`, `get_budget_details`, `list_goals`, `get_goal_details`, `list_subscriptions`, `search_transactions`, `get_net_worth`, `get_spending_summary`, `get_cash_flow` and `get_upcoming_bills`.

## What you need

1. The MoneyCoach app on iPhone, iPad or Mac.
2. A MoneyCoach account.
3. Premium Max on that account.
4. MCP & AI turned on in the app (Settings > MCP & AI), and the first upload finished. Claude sees a copy of your data that the app uploads, so it sees nothing until that upload is done.

## Install and connect

1. Add the MoneyCoach plugin from the Claude plugin directory. In Claude Code you can also run:

   ```
   /plugin install moneycoach --marketplace MoneyCoach-UG/moneycoach-mcp-plugin
   ```

2. Connect MoneyCoach when Claude asks. In Claude Code, run `/mcp`, choose the `moneycoach` server, and sign in. On claude.ai and in Cowork, open the plugin's page, find MoneyCoach under Connectors, and select Connect.
3. Sign in with your MoneyCoach account on the page that opens, and approve read access. The plugin stores no password, key or token.
4. Ask "Set up MoneyCoach" and Claude checks that it can see your accounts.

If you already added MoneyCoach from the Connectors directory, keep using it. It is the same server, so you do not get two sets of tools.

## What Claude shows, and what it will not do

- Every answer names the period (with dates) and the currency of each amount.
- Claude never adds amounts in different currencies together. You get one line or total per currency.
- If an account has no exchange rate yet, or a rate is old, Claude says so and leaves it out of the app-currency total. It does not count it as zero.
- If a list is cut off, Claude says so.
- The recurring list in MoneyCoach holds every active recurring entry, including income and transfers. The subscription check leaves those out, says which, and asks you when it is unclear. For payments due soon it uses the bills forecast, which lists expenses only.
- Payee and merchant names, and transaction descriptions, are off by default. Without them, an item's name can be only its category, such as "Groceries", and Claude says so. You choose whether to turn on Share Payee & Merchant Names and Share Transaction Descriptions in the MoneyCoach app.
- The data can be behind the app, because it is the copy the app uploaded last.
- If you ask Claude to add, change, delete, pay or cancel something, it tells you that it is read-only. Make the change in the MoneyCoach app.

## Your data

- The plugin has no code, no keys and no secrets. It holds instructions for Claude and one connector address: `https://mcp.moneycoach.ai/mcp`.
- When you ask a question, Claude calls the MoneyCoach connector, which returns the part of your data that the question needs. The plugin itself stores nothing and sends nothing anywhere else.
- Your cloud copy is stored in Germany. You can delete it and disconnect all assistants at any time with "Delete Shared Data and Disconnect" in the MoneyCoach app (Settings > MCP & AI), or remove the connector in Claude.
- Privacy policy: https://moneycoach.ai/privacy-policy

## Help

- Guide: https://moneycoach.ai/guides/how-to-connect-moneycoach-to-claude
- Support: https://moneycoach.ai/support
- Terms: https://moneycoach.ai/terms-of-use
