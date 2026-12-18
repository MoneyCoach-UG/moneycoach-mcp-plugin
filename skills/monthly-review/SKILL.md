---
name: monthly-review
description: "Monthly money review from the user's own MoneyCoach data: income, spending, top categories, change from the previous month, budgets, savings goals and net worth. Use when the user asks for a monthly review, \"how did I do last month\", \"month in review\", \"where did my money go\", \"monthly report\", \"how much did I spend last month\", \"which merchants did I spend the most at\", \"top spending categories\", \"what did I earn and spend\", \"am I spending more than last month\", \"did I stay on budget\", \"recap my finances\", or \"how are my budgets and goals\". Read-only. Information, not financial advice."
---

# Monthly money review

Build a short, factual review of one calendar month from the user's MoneyCoach data.

Take every total from `get_cash_flow` and `get_spending_summary`. Do not build totals from the recurring list (`list_subscriptions`). It holds every active recurring entry, including recurring income and transfers, so it is not a record of spending.

## 1. Pick the period

- Default: `last_month`, the last complete month.
- "This month" or "so far": `this_month`. It runs through today, so call it "so far" and give the end date.
- A named month such as "March": `custom` with `from` and `to` as `yyyy-MM-dd` (first and last day). Use today's date to choose the year, and say which year you chose.
- Periods follow calendar days in the device time zone.

## 2. Call the tools

These calls do not depend on each other, so make them together. `<period>` stands for the chosen period; for `custom`, also pass `from` and `to`.

```
get_cash_flow { period: <period> }
get_spending_summary { period: <period>, groupBy: "category", compareToPreviousPeriod: true }
list_budgets {}
list_goals {}
get_net_worth {}
```

Only if the user asks for more detail:

- One category by subcategory: `get_spending_summary { period: <period>, category: "<name>", groupBy: "subcategory" }`
- By account: `get_spending_summary { period: <period>, groupBy: "account" }`
- Single purchases: `search_transactions { category: "<name>", from: "yyyy-MM-dd", to: "yyyy-MM-dd", type: "expense", limit: 20 }`
- By payee or merchant ("which merchants", "top merchants"): `get_spending_summary { period: <period>, groupBy: "payee" }`. This only works if the user shares payee names. Try it for these questions. If the tool refuses, say that merchant names are not shared, that the user can turn on Share Payee & Merchant Names in the MoneyCoach app if they want this view, and show the category view instead. Name no merchant that the tool did not return.

Leave `includeFuture` out.

## 3. Present it

Keep it short. Use this order:

1. **Headline.** Period with dates. Income, expenses and net from `get_cash_flow`, in the app currency. Say "in EUR" (use the real code) once.
2. **Spending by category.** The top 5 to 7 groups with amount and share of `totalAmount`. If `groupsTruncated` is true, say more groups exist. Then the comparison: the previous period's `from` and `to`, its `previousAmount`, and the direction from the sign of `deltaAmount`. `deltaPercent` has no sign, so say "up" or "down" yourself.
3. **Budgets.** One line per budget: name, `spent` of `limit`, `remaining`, `status` (`withinBudget` or `overBudget`), and its own dates (`startDate`, `endDate`). Budgets show their current period, which may not be the month you are reviewing. Say so when the dates differ.
4. **Goals.** One line per goal: name, `completedAmount` of `targetAmount`, `progress` as a percent (0.425 is 42.5%), `remainingAmount`, `statusText`. Skip archived goals.
5. **Net worth.** `amount` and `currencyCode`, `accountCount`, and the date from `generatedAt`. Net worth is as of the data time, not the end of the month. Name each account in `excludedAccounts` and `staleAccounts` (with `rateAsOf`).
6. **Worth a look.** Up to three neutral facts, such as the largest category, the biggest change from the previous month, or a budget over its limit. Do not tell the user what to do.

If `get_cash_flow` and `get_spending_summary` show different expense totals, show both and say MoneyCoach applies its own rules to each (for example, refunds reduce spending). Do not adjust either figure.

## 4. Missing or odd data

- `transactionCount` is 0 or `groups` is empty: say there are no transactions in that period. Suggest the `setup` skill if the user expected data.
- `includesFutureTransactions` is true: say future-dated transactions are counted.
- Budgets or goals are empty: say none are set up in MoneyCoach. Do not invent targets.
- Goal, budget or account currencies differ from the app currency: show them in their own currency and never merge them.

<!-- ground-rules:start -->
## Ground rules (all MoneyCoach skills)

- **Read-only.** The MoneyCoach tools only read data. If the user asks to add, edit, delete, recategorize, transfer, pay or cancel anything, say that MoneyCoach in Claude is read-only and that they can make the change in the MoneyCoach app. Do not call a tool to try it. Never say a change was made. Do not give steps for other services, do not recommend cancelling or keeping anything, and do not say what the user would save. If the user asks to cancel something, say that they cancel with the provider themselves. If the user asks to pay a bill, say that MoneyCoach does not move money and that they pay with their bank or provider, and update the entry in the MoneyCoach app afterwards. Offer to show the entry's facts.
- **Information, not financial advice.** Report what the numbers show. Do not tell the user what to buy, sell, cancel, switch or save. If asked "should I", give the relevant numbers, say that this is information and not financial advice, and say the decision is theirs.
- **Say what you looked at.** Give the period with exact dates (use the `from` and `to` the tool returned), the currency next to every amount, and the time of the data when the tool returns one (`generatedAt`, `asOf`, `rateAsOf`). The data is a copy that the MoneyCoach app uploaded, so it can be behind the app. Never invent a time.
- **One currency per number.** Never add, subtract or compare amounts in different currencies. This holds for spending, bills, account balances, goal amounts and net worth lines. Show one line or total per currency. A total that the tool gives in the app currency (`currencyCode` on the result) is fine: say it is in the app currency.
- **Never count a missing amount as 0.** If a conversion is `stale`, say "converted at the rate from" its date. If it is `unavailable`, or an item is in `excludedAccounts` or `excludedFromTotal`, leave it out of the app-currency total, name it with its own currency, and say it is left out.
- **Say when a list is partial.** If `truncated`, `groupsTruncated` or `hasMore` is true, say the list is partial and what it would take to see the rest. If a result is empty, say nothing was found for that period. Do not fill gaps with guesses.
- **Payee and merchant names can be missing.** MoneyCoach shares payee and merchant names only if the user turns on Share Payee & Merchant Names in the app, and transaction descriptions only if they turn on Share Transaction Descriptions. Both are off by default. When they are off, a name can be only a category, such as "Groceries", or a generic label. Say so, and point to those two switches in the MoneyCoach app. It is the user's choice. Do not guess a merchant. If a tool says merchant names are not shared, pass on its advice in plain words.
- **Errors and empty accounts.** Explain a tool error in plain words and give its recovery suggestion. If the tool says Premium Max is needed, or that there is no MoneyCoach data yet, use the `setup` skill.
- **Keep it private.** Show only the figures the question needs. Do not save the user's financial data to files or memory unless they ask.
- **Tool names.** Tools are named as the MoneyCoach connector lists them. The host can add a prefix such as `mcp__plugin_moneycoach_moneycoach__`.
<!-- ground-rules:end -->
