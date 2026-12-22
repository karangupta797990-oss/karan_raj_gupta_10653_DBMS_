# 4.3 Transaction Schedules and Concurrency Control

Account A = 1000. T1 withdraws 100 and T2 withdraws 200. The correct final balance is 700.

## Schedule S1: lost update

| Time | T1 | T2 |
|---|---|---|
| 1 | R(A) = 1000 | |
| 2 | | R(A) = 1000 |
| 3 | W(A) = 900 | |
| 4 | Commit | |
| 5 | | W(A) = 800 |
| 6 | | Commit |

Final balance is 800, so T1's update is lost.

## Precedence graph for S1

Conflicting pairs on A:
- R1(A) before W2(A): T1 → T2
- R2(A) before W1(A): T2 → T1
- W1(A) before W2(A): T1 → T2

```mermaid
flowchart LR
  T1((T1)) --> T2((T2))
  T2 --> T1
```

The graph has a cycle, so S1 is **not conflict serializable**.

## Schedule S2: corrected with exclusive locks

| Time | T1 | T2 |
|---|---|---|
| 1 | X-lock(A), R(A) = 1000 | |
| 2 | | requests X-lock(A), waits |
| 3 | W(A) = 900 | |
| 4 | Commit, unlock(A) | |
| 5 | | gets lock, R(A) = 900 |
| 6 | | W(A) = 700 |
| 7 | | Commit, unlock(A) |

The precedence graph has only T1 → T2. There is no cycle, so S2 is conflict serializable (equivalent to T1 then T2).

## ACID

- **Atomicity:** all steps of a transaction happen, or none do.
- **Consistency:** a transaction moves the database from one valid state to another (balance never negative).
- **Isolation:** concurrent transactions do not interfere.
- **Durability:** committed changes survive a crash.

## Recoverability

- **Recoverable:** if T2 reads data written by T1, T1 commits before T2 commits.
- **Cascadeless:** transactions read only committed data, so one abort does not force others to abort.
- S2 is both, and is also strict. PostgreSQL never permits dirty reads, even at READ UNCOMMITTED.

## Prevention methods

- **Two-phase locking:** a transaction acquires locks in a growing phase and releases them in a shrinking phase. Strict 2PL holds exclusive locks until commit. Locking can cause deadlocks, which the DBMS detects and resolves by aborting one transaction.
- **Timestamp ordering:** each transaction gets a timestamp. An operation that arrives too late relative to a younger transaction's read or write is rejected and its transaction restarts. In S1 with TS(T1) < TS(T2), T1's write at time 3 is rejected because T2 has already read A.

`Unit_4_Q4_3.sql` runs both schedules with two real database sessions and includes COMMIT and ROLLBACK examples.
