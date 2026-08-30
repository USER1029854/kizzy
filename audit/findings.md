# Kizzy — Findings

Chain: Monad mainnet (143). Pinned block 100463230; re-read at head 100467254 (no drift).
Scope anchor: DefiLlama registries/sumTokens.js -> kizzy -> USDC held by EOA 0x33Fa76352f1cDCaf030bD663b6582CF8167A4893 ($72,424.30).

## Proven on-chain findings (attacker takes value via a Kizzy-authored on-chain path)
NONE.

Reason: Kizzy has **no custom value-holding or value-logic smart contract** on Monad. Its entire
on-chain footprint is externally-owned accounts (EOAs) that (a) hold USDC, (b) approve/route through
canonical Uniswap Permit2 + UniversalRouter, and (c) swap MON<->USDC on a canonical UniswapV3 pool.
There is no contract for an unpermissioned attacker to call, no on-chain guard to defeat, and no
on-chain mint/redeem/withdraw/settlement logic. The $72,424 sits under an off-chain private key.

## Value at risk (re-read from live balances at head)
- $72,424.30 USDC + ~1,355 MON in treasury EOA 0x33Fa7635 — protected by OFF-CHAIN key. Out of scope (§8: key/infra/backend).
- ~$0.3k USDC across other Kizzy operational EOAs (aggregator/payout) — same, off-chain key.

## Informational / out-of-scope (documented, not a Kizzy on-chain logic bug)
- INFO-1 (custodial custody risk — DOMINANT, out of scope): 100% of tracked value is custodial in EOAs.
  A compromise of the treasury/backend keys, or a faulty off-chain withdrawal-authorization backend,
  drains user funds while every on-chain byte behaves "correctly". This is the real risk and it is
  outside on-chain-logic scope. Severity of the underlying exposure: whole TVL ($72k) + all off-chain
  user balances. Not an on-chain finding.
- INFO-2 (infinite Permit2 approval): treasury granted max-uint256 USDC allowance to canonical Permit2
  (0x000000000022d473030f116ddee9f6b43ac78ba3). Permit2 only moves tokens on the owner's signed permit,
  so it is NOT an external-attacker exit; it does convert the treasury key into the single point of
  failure for the whole $72k (a malicious signed permit / phishing = off-chain). Out of scope.

## Composed-of / external dependencies Kizzy value touches (value-integrity exposure, external code)
- Uniswap V3 (pool 0x659bd0bc WMON/USDC, factory 0x204FAca1, UniversalRouter 0x0d97dc3, Permit2) — treasury swaps.
- Merkl / Angle Distributor 0x3Ef3D8bA... (canonical, audited) — reward payouts, IF Kizzy funds a campaign.
These are heavily-audited shared infra; no unpatched-advisory issue is asserted here. A failure in them
is an external-dependency risk, not a Kizzy-code bug.

## NOT Kizzy (logged to prevent mis-attribution; verified other-protocol)
Accountable Capital "aHYPERLOOP" vault 0x23b148d8 (projects/accountable/index.js); Meson HTLC bridge
0x25aB/0x512fc515; VaultV2 instances; Layer3 CUBE; 0x88748318 ~$1k payment-proxy service.
