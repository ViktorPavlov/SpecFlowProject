# Bet Acceptance Service — BDD Testing Exercise

## Context

You're joining a team that owns a bet acceptance service. It consumes bet placements
from Kafka, validates them, and publishes the outcome — while also exposing a small
REST API and persisting every decision to Postgres. Before a release, we want a BDD
test suite that checks it against the spec.

The service is provided to you as a ready-to-run Docker image. You won't be reading or
modifying its source — your job is to test it as a black box, the way you would a
service owned by another team.

## Prerequisites

- Docker Desktop (or an equivalent Docker engine with Compose v2)
- .NET 10 SDK

## Setup

From the root of this repository:

```bash
docker load -i sut-image.tar.gz
docker compose up -d
./scripts/wait-for-stack.sh
```

`wait-for-stack.sh` blocks until Kafka, Postgres and the API are all ready, then prints
the connection details. For reference, once the stack is up:

| Component       | Address                                                      |
|-----------------|---------------------------------------------------------------|
| REST API        | `http://localhost:8080`                                       |
| Kafka bootstrap | `localhost:29092`                                              |
| Postgres        | `localhost:5432`, db `betacceptance`, user/password `bet`/`bet` |

Kafka topics (`bets.placed`, `bets.accepted`, `bets.rejected`, `bets.dlq`, 3 partitions
each) are created automatically when the stack starts.

To tear everything down: `docker compose down -v`.

## Your task

1. Read `SPEC.md` — it's the authoritative description of what the service should do.
2. Write Gherkin scenarios that check the running service against the spec.
3. Implement the step definitions in C# using **Reqnroll** (the actively-maintained,
   drop-in successor to SpecFlow — if you've used SpecFlow before, your Gherkin and
   attribute knowledge carries over unchanged). Interact with the service through
   Kafka, the REST API, and the database where that's the most natural way to verify
   an outcome.
4. Your tests must run with `dotnet test` against the running stack — no mocking of
   Kafka, the API, or the database.
5. Report any defects you find in `BUGS.md`, using the template already in that file:
   steps to reproduce, expected vs. actual behaviour, severity, and evidence. The
   service may contain defects — if you don't find any, say so explicitly rather than
   leaving the file empty.
6. Add a short `NOTES.md` covering: your overall approach, what you didn't cover (and
   why), and what you'd do next with more time.

A skeleton test project is already set up for you in `tests/BetAcceptance.Tests/` —
it has the right package references, configuration, and one working smoke test, so you
don't lose time on scaffolding. Everything else (Kafka producer/consumer helpers, API
client, step definitions, feature files) is yours to build.

## Timebox

**4–6 hours.** We'd rather see a smaller set of well-designed, reliable scenarios with
clear reasoning than a rushed attempt at full coverage. If you run out of time, say so
in `NOTES.md` and describe what you'd tackle next.

## What we look at

- How you design and structure your tests
- Reliability — a flaky suite is a liability, not an asset
- Readability of your Gherkin and step definitions
- The defects you find and how clearly you report them
- How you explain the choices and trade-offs you made

## Submission

Either:

- a link to a private git repository with access granted to us, or
- a zip of your work **excluding** `bin/` and `obj/`.

Include your completed `BUGS.md` and `NOTES.md`.
