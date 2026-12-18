---
name: bills-forecast
description: "Forecast the bills and recurring payments due soon from the user's MoneyCoach data, by date and by currency. Use when the user asks \"what bills are due this week\", \"what's due in the next two weeks\", \"what do I have to pay this month\", \"upcoming payments\", \"bills coming up\", \"how much do I need for bills\", \"forecast my bills\", \"what's coming out of my account next week\", or \"what is due before payday\". Also use it when the user asks to pay, schedule or mark a bill as paid, to explain that MoneyCoach in Claude is read-only. Read-only: it cannot pay, schedule or change a bill. Information, not financial advice."
---

# Bills forecast

Show what is due in a window of days, date by date, with one total per currency.

## 1. Pick the window

`withinDays` is a whole number from 1 to 90. Today counts, so 14 covers 15 days. The default is 14.

| The user says | `withinDays` |
|---|---|
| today, tomorrow | 1 or 2 |
| this week, next 7 days | 7 |
| two weeks, next 14 days, or no window given | 14 |
| this month, next 30 days | 30 |
| rest of the month | days from today to the end of the month, at most 90 |
| a quarter, 90 days | 90 |

If the user asks for more than 90 days, use 90 and say that is the longest window.

## 2. Call the tool

```
get_upcoming_bills { withinDays: <n> }
```

## 3. Present it

1. **Window.** The `from` and `to` dates the tool returned.
2. **By date.** Group by week if there are many. For each occurrence: `dueDate`, `name`, `amount` with `currencyCode`, `accountName`. Mark `isProjected` ones as "projected from the repeat schedule". A weekly bill appears once per week.
3. **Totals.** One line per entry in `totalsByCurrency`: amount, `currencyCode`, and `count`. Never add lines in different currencies together.
4. **Scope.** Say this shows recurring expenses only. Income and transfers are left out. A bill from a bank-connected account appears once, on its next due date.
5. If the user compares with the MoneyCoach app: the app's Upcoming Bills screen shows one next date per bill, while this list shows every due date in the window.

## 4. If the user asks "will I have enough" or "can I cover it"

Call `list_accounts {}`. Compare per currency, and only where the bill's `currencyCode` equals the account's `currencyCode`. For each account that has bills in the window, show: balance, bills due, and the difference, all in that account's currency. Skip accounts where `isArchived` is true. Say that balances come from the last upload and may be behind. Do not say whether the user can afford anything, and do not suggest moves between accounts. A negative balance (for example a credit card) is shown as it is returned.

## 5. Partial, empty or missing data

- `truncated` is true: say the list is cut off (the tool returns at most 200 due dates), that the totals still cover all of them, and that a shorter window shows the rest.
- `occurrences` is empty: say nothing is due in the window. MoneyCoach only knows recurring expenses that are saved in the app. Suggest the `setup` skill only if the user expected data.
- An occurrence with no amount: list it without an amount and say so. Do not count it as 0.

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
