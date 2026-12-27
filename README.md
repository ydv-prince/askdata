# AskData

## Problem

Business users wait for analysts to answer simple data questions such as "Which product category had the highest return rate last quarter?" Each request takes hours or days, and analysts spend time on repetitive queries.

## Solution

AskData is a backend API that turns plain-English business questions into SQL, checks the SQL for safety, runs it on a read-only database and returns the result with a short explanation.

It must:
- Refuse to run any query that writes, deletes or reads data the user is not allowed to see
- Ask for clarification when a question is ambiguous
- Return the data, the SQL used and a plain-language explanation

## Status

🚧 In progress.

## Dataset

[Looker Ecommerce BigQuery Dataset](https://www.kaggle.com/datasets/mustafakeser4/looker-ecommerce-bigquery-dataset)

Cleaning decisions are documented in [docs/data-cleaning.md](docs/data-cleaning.md).