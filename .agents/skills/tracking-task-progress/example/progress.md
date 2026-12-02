# Progress: rotate the webhook signing key (#812 (webhook signatures use a key from 2021))

> **Phase:** sandbox rollout. Task 2 (dual-key verify) is live on sandbox; task 3 (key switch) is next.
> **Last verified:** 4 March, all 3 test webhooks verify with both keys on sandbox.
> **Next:** the user creates the new key in the sandbox vault.
> **Needs the user now:** create the key; the agent has no vault write rights.
> **Updated:** 4 March.

Goal, acceptance criteria and task map: [spec.md](spec.md). Decisions: [decisions.md](decisions.md).

## Next action

1. User: create `webhook-signing-2025` in the sandbox vault. Check: `vault kv get` shows version 1.
2. Agent: switch the sandbox signer to the new key ([task 3 (key switch)](tasks/t3-key-switch.md#plan)). Check: the test receiver verifies a new delivery with the new key only.
3. Agent: run the receiver tests of AC2 (old deliveries still verify). Check: all pass.

## State

- Design: confirmed, per D1 (two keys during the switch).
- Task 1 (key in the vault): sandbox not started (Next action 1); production waits for D3 (production after one week on sandbox).
- Task 2 (dual-key verify): sandbox done, 3 of 3 test webhooks verify ([run](runs/t2-dual-key-verify/README.md)); production not started.
- Task 3 (key switch): plan confirmed; waits for task 1 (key in the vault) on sandbox.

## Known risks

- Accepted by the user:
  - Receivers that pin the old key fail after the switch; 2 known customers are told one week before (2 March).

## Open questions and risks

- Waits for a planned step:
  - Risk: the retry queue may hold deliveries signed with the old key for up to 24 hours. Waits for: the task 3 (key switch) sandbox test.

## Context files

- [spec.md](spec.md): Goal, AC1 to AC3 (signatures with the new key, old deliveries still verify, no downtime), task map.
- [decisions.md](decisions.md): the decisions that govern several tasks.
- [side/receiver-docs-typo.md](side/receiver-docs-typo.md): a docs fix done on request, outside the Goal.
