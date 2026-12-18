---
name: subscription-check
description: "Review the user's subscriptions and recurring costs saved in MoneyCoach: what they pay for, how often, what is due next, and the cost per month and per year in each currency. Use when the user asks \"what subscriptions do I have\", \"what am I subscribed to\", \"how much do I spend on subscriptions\", \"list my recurring payments\", \"what renews this month\", \"audit my subscriptions\", \"did my subscription price go up\", or \"what are my recurring bills\". Also use it when the user asks to cancel, delete or change a subscription, to explain that MoneyCoach in Claude is read-only. Read-only: it cannot cancel or change anything. Information, not financial advice."
---

# Subscription check

List the recurring costs the user has saved in MoneyCoach and show what they add up to.

## 1. Call the tool

```
list_subscriptions {}
```

The result has `items` and a `summary`. Know what it holds:

- `items` is every active recurring entry. It is **not** limited to expenses. A recurring salary, other income or a transfer can be in it. Items have no field that says expense or income, and no id.
- `summary.upcoming30DaysTotal` adds the entries due in the next 30 days, income and transfers included. **Never present it as what the user pays for subscriptions.** Do not quote it as a cost at all.
- MoneyCoach does not label which entry is a subscription and which is a bill. Do not guess. Group by `categoryName` and let the user say what counts as a subscription.
- A `name` can be only a category such as "Groceries", or "Recurring Cost", when the user does not share payee names or transaction descriptions. Say so, and point to Share Payee & Merchant Names and Share Transaction Descriptions in the MoneyCoach app. It is the user's choice.

## 2. Sort the items

Work from the items, one by one:

1. **Leave out** entries that look like income or transfers: a name or category such as Salary, Wages, Income, Pension, Refund, Dividend, Transfer, "To savings" or "From checking".
2. **Ask** about entries where it is not clear (a generic name such as "Recurring Cost", or a category that could be either). List them in a short "Unclear" group and ask the user one question about them. Do not put them in a total.
3. **Keep** the rest as costs.
4. Say which entries you left out and why, by name, with amount and currency. For example: "I left out Salary (3,200 EUR a month) because it looks like income."

## 3. Work out the cost

For each cost, show `name`, `amount` with `currencyCode`, `interval`, the date part of `nextDueDate`, and `accountName`.

Monthly and yearly equivalents are your own estimates, so say "about". Use the repeat length in `interval`:

- `Day`: amount x 365 / 12. `Week`: x 52 / 12. `2 Weeks`: x 26 / 12. `3 Weeks`: x 52 / 36. `4 Weeks`: x 13 / 12.
- `Month`: as is. `2 Months`: / 2. `3 Months`: / 3. `4 Months`: / 4. `6 Months`: / 6. `9 Months`: / 9. `Year`: / 12.
- `Unknown` or any other value: show it as returned and leave it out of the equivalents. Say so.
- Yearly is monthly x 12.

Add up per currency only. Never combine currencies. Show one subtotal per currency.

If the user asks what is due soon ("what renews this month", "what do I pay in the next 30 days"), call `get_upcoming_bills { withinDays: 30 }` instead of using the summary. It returns expenses only, one row per due date, with one total per currency. Its window is 1 to 90 days. If the user wants only subscriptions, keep the rows whose category is the subscription category they chose, and add up per currency.

## 4. Present it

1. One line: how many recurring costs you kept, and how many entries you left out or are unclear.
2. A table grouped by category, largest estimated yearly cost first: name, amount and currency, interval, next due date, estimated yearly cost.
3. A subtotal line per currency (estimated monthly and yearly).
4. The left-out entries, and the unclear ones with your question.
5. Facts worth a look, stated neutrally: costs due in the next 7 days; two costs with the same or a very similar name; costs with no `nextDueDate`; costs whose `endDate` is set. Do not tell the user to cancel or keep anything.

## 5. If the user asks about a price change

Call `search_transactions { text: "<item name>", type: "expense", from: "yyyy-MM-dd", to: "yyyy-MM-dd", limit: 12 }` for the last 6 to 12 months, and list the amounts by date. Text search matches payee names only when the user shares them. If nothing comes back, say the sharing setting may hide the match. Do not say the charges do not exist.

## 6. Missing or odd data

- `items` is empty: say no recurring entries are saved in MoneyCoach. A subscription that is not saved as recurring in MoneyCoach does not appear here.
- A cost whose currency has no exchange rate: show it in its own currency, leave it out of app-currency totals, and say so. `summary.excludedFromTotal` names such entries.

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
