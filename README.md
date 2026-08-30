# Kizzy — Adversarial Security Audit (Monad)

Independent, defensive-security audit of **Kizzy** (DefiLlama slug `kizzy`, "Prediction Market",
Monad, TVL ~$72k USDC), following the "find how a stranger takes value they aren't entitled to,
and prove it — or prove honestly you couldn't" methodology.

## Bottom line
**No on-chain exploit exists in Kizzy-authored code, because Kizzy has no custom value-holding /
value-logic smart contract on Monad.** The DefiLlama-tracked "USDC vault" is a **plain EOA**
(`0x33Fa76352f1cDCaf030bD663b6582CF8167A4893`, $72,424 USDC) that only swaps MON↔USDC on canonical
Uniswap. Kizzy is a **fully custodial** app: deposits/withdrawals/settlement ("KESO") are governed
off-chain. The dominant risk — off-chain custody keys and the withdrawal-authorization backend — is
**out of scope** for on-chain-logic auditing (§8) and is explicitly *not* cleared by this result.

See **[audit/REPORT.md](audit/REPORT.md)** for the full verdict, the argue-the-other-side pass, and the
Null Report; **[audit/findings.md](audit/findings.md)** for findings; **[audit/LEDGER.md](audit/LEDGER.md)**
for the 9-register working ledger.

## Reproduce
- Pinned: Monad mainnet (chainId 143), block 100463230; figures re-read at head 100467254 (no drift).
- Tooling: foundry `cast` + Etherscan V2 multichain API (`chainid=143`) + `rpc.monad.xyz`.
- `audit/commands.sh` — key re-runnable commands (API key redacted; set your own).
- `audit/check_evidence.sh` — verifies every manifest-referenced evidence path exists & is non-empty.
- `audit/manifest.json` — maps each load-bearing claim to on-disk evidence.

## Contents
```
audit/REPORT.md            Full report (findings, verdict, argue-the-other-side, Null Report)
audit/findings.md          Findings (proof-state tagged) + $ at risk
audit/LEDGER.md            9 registers (inventory, exits, seams, numbers, guards, invariants, ...)
audit/manifest.json        Claim -> evidence map
audit/commands.sh          Re-runnable command log (keys redacted)
audit/check_evidence.sh    Evidence path/tag checker
audit/evidence/            Live-state reads, tx/flow scans, DefiLlama config excerpt, decompiled selectors
audit/src/                 Extracted verified source of the NON-Kizzy contracts found in the wallet web
                           (Accountable "aHYPERLOOP" vault; Angle/Merkl Distributor) — evidence they are
                           other protocols, not Kizzy.
```
