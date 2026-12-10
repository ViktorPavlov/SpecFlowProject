# Bet Acceptance Service — Specification

This is the authoritative spec. Your tests should check the running service against
exactly what's written here — not against what you assume the behaviour "should" be.

## 1. Input: `bets.placed`

The service consumes JSON messages from the Kafka topic **`bets.placed`** (3 partitions,
message key = `betId`):

```json
{
  "betId": "3fa85f64-5717-4562-b3fc-2c963f66afa6",
  "userId": "user-42",
  "stake": 25.50,
  "odds": 2.10,
  "placedAt": "2026-12-10T10:00:00Z"
}
```

Every message carries a Kafka header **`correlation-id`**.

All four fields (`betId`, `userId`, `stake`, `odds`, `placedAt`) are required, and `betId`
must be a valid UUID.

## 2. Validation rules

Applied in this order — if more than one rule fails, the reason for the **first** failing
rule is reported:

1. **Stake range.** `stake` must be between **1.00 and 1000.00 inclusive**.
   Otherwise reject with reason **`STAKE_OUT_OF_RANGE`**.
2. **Odds.** `odds` must be **strictly greater than 1.00**. `1.00` itself is invalid.
   Otherwise reject with reason **`INVALID_ODDS`**.
3. **Blocked users.** The user must not be in the blocked-users list. Otherwise reject
   with reason **`USER_BLOCKED`**.

The seeded blocked users are:

- `blocked-user-1`
- `blocked-user-2`

## 3. Output

Exactly one output message is published per valid input message:

- **Accepted** → topic **`bets.accepted`**:

  ```json
  {
    "betId": "3fa85f64-5717-4562-b3fc-2c963f66afa6",
    "userId": "user-42",
    "stake": 25.50,
    "odds": 2.10,
    "potentialPayout": 53.55,
    "acceptedAt": "2026-12-10T10:00:00.412Z"
  }
  ```

  where `potentialPayout = round(stake × odds, 2)`.

- **Rejected** → topic **`bets.rejected`**:

  ```json
  {
    "betId": "3fa85f64-5717-4562-b3fc-2c963f66afa6",
    "userId": "user-42",
    "reason": "STAKE_OUT_OF_RANGE",
    "rejectedAt": "2026-12-10T10:00:00.412Z"
  }
  ```

The output message carries the **same `correlation-id` header** as the corresponding
input message.

## 4. Persistence

Every processed bet — accepted or rejected — is stored in a Postgres table `bets`.

## 5. Idempotency

If a message arrives whose `betId` has already been processed, it must be **ignored**:
no new database record, and no new output message.

## 6. Malformed messages

A message that is not valid JSON, or that is missing one or more required fields, must
be published **unchanged** to **`bets.dlq`**. Processing of subsequent messages must
continue normally.

## 7. REST API

- `GET /bets/{betId}` →
  - `200` with
    ```json
    {
      "betId": "...",
      "userId": "...",
      "stake": 25.50,
      "odds": 2.10,
      "status": "ACCEPTED",
      "reason": null,
      "processedAt": "2026-12-10T10:00:00.412Z"
    }
    ```
    (`status` is `"ACCEPTED"` or `"REJECTED"`; `reason` is populated only when rejected.)
  - **`404`** if `betId` is unknown.
- `GET /health` → `200` once Kafka and the database are both reachable.

## 8. Timing

Processing is **asynchronous**. After a message is placed on `bets.placed`, results
(output message, DB row, API visibility) should appear **within 5 seconds**. Processing
time per message is not fixed — don't assume a constant delay.
