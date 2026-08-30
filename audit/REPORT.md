# Adversarial Security Audit — Kizzy (Monad)

**Target:** Kizzy — social-media prediction/betting app. DefiLlama slug `kizzy`, "Prediction Market", Monad, TVL ~$72k USDC.
**Substrate:** EVM (Monad mainnet, chainId 143).
**Pinned state:** block 100463230 (2026-08-30T11:55:39Z); every $ figure re-read at head 100467254 — no drift.
**Method:** derived the deployed system from the DefiLlama anchor; enumerated exits and interactions on-chain against live state.

---
## 1. FINDINGS
**No proven on-chain exploit. No UNPROVEN structural on-chain defect.** There is nothing for an
unpermissioned attacker to call: Kizzy has **no custom value-holding or value-logic smart contract** on
Monad.

Everything DefiLlama attributes to "the kizzy USDC vault" is a **plain EOA**
(`0x33Fa76352f1cDCaf030bD663b6582CF8167A4893`, code size 0) holding **$72,424.30 USDC** (exact match to
the tracked TVL) plus ~1,355 MON. Across its entire 800-transaction history it calls only three
contracts — canonical **Permit2**, the Uniswap **UniversalRouter**, and **USDC** — i.e. it is a
custodial treasury/market-making wallet that swaps MON↔USDC on a canonical UniswapV3 WMON/USDC pool.
The non-swap USDC flows are with other **EOAs** (a deposit aggregator `0x17d45117…`, a payout wallet
`0xecf7a211…`). "KESO" is an off-chain ledger balance ("credited … once confirmed by our system", per
docs). There is no on-chain deposit, redeem, withdraw, mint, settlement, or share contract — hence no
authorization guard, price/amount computation, or issuance/backing relation to break on-chain.

Informational (documented, out of on-chain-logic scope):
- **INFO-1 — custodial custody is the whole risk.** 100% of value sits under off-chain private keys +
  an off-chain withdrawal-authorization backend. Key/backend compromise drains everything while every
  on-chain byte behaves correctly. Excluded by scope (§8: keys/infra/backend), but it is the dominant
  exposure and must not be read as "safe."
- **INFO-2 — infinite Permit2 approval.** The treasury granted max-uint256 USDC allowance to canonical
  Permit2. Permit2 moves funds only on the owner's signed permit, so it is not an external-attacker
  exit; it does make the treasury key the single point of failure for the full $72k (malicious signed
  permit = off-chain phishing).

---
## 2. VERDICT
**On-chain (Kizzy-authored code): CLEAN — because the Kizzy-authored on-chain exit set is empty.**
- Exits enumerated (Kizzy-authored, value-parting or issuing): **0**.
- Exits with all three questions (Q1 auth/identity, Q2 amount/backing, Q3 check-holds) answered with a
  citation: **0 / 0** — the denominator is whole and empty, established by enumerating the treasury's
  complete interaction set (evidence/treasury_distinct_call_targets.txt over 800 txs) and confirming
  every fund-flow counterparty is an EOA or canonical external infra.
- An unpermissioned attacker has **no on-chain path** to Kizzy's value.

**This clean on-chain result does NOT mean the system is safe.** It explicitly does **not** cover, and
my result says nothing about: (a) the off-chain custody keys and withdrawal-authorization backend that
actually govern the $72k (Q1 in R9) — the dominant risk; (b) the external audited dependencies Kizzy's
value touches (Uniswap V3 / Permit2 for swaps; Angle/Merkl if Kizzy funds a rewards campaign) — their
own code is out of scope and not asserted buggy here.

---
## 3. ARGUE-THE-OTHER-SIDE (strongest case for on-chain exploitability, then why it fails)
- "There is a hidden Kizzy contract (deposit/settlement/KESO token) not linked to the treasury EOA."
  → Chased: treasury touches only Permit2/Router/USDC; the deposit-aggregator and payout EOAs touch only
  USDC and EOAs (plus two trivial peripheral proxies holding ≤$241); no KESO ERC20 or settlement
  contract surfaced via deployer analysis, fund-flow tracing, DefiLlama config, docs, or the app. Docs
  describe off-chain settlement. No on-chain support. Weakest link (below).
- "The Permit2 approval or the swap pool bleeds the treasury." → Permit2 transfers need the treasury's
  own signature; swaps are self-initiated by the treasury key; external sandwiching is MEV (out of
  scope). Not an external-attacker theft exit.
- "The Merkl distributor over-claim." → 0x3Ef3D8bA… is Angle's canonical, audited, cross-chain shared
  contract (proven: same address is ERC1967Proxy on ETH mainnet), not Kizzy code; no unpatched advisory
  asserted.
None survives into a substantiated on-chain finding.

---
## 4. NULL REPORT — the three places I'd bet a missed issue lives (ranked by cost-if-wrong)
1. **Off-chain withdrawal-authorization backend & key custody (cost: entire $72k + all user balances).**
   The signer/backend deciding which withdrawals are legitimate is invisible from chain. Settling action:
   review the backend authz code, key-management (HSM/MPC/multisig?), and withdrawal-signing flow —
   requires the off-chain system, not on-chain data.
2. **A Kizzy on-chain contract disconnected from the DefiLlama-tracked treasury (cost: whatever it holds).**
   My enumeration is anchored on the treasury EOA + its counterparties; a contract users interact with
   directly and that never touches the treasury would be missed. Settling action: capture one real
   deposit/withdraw transaction from the Kizzy app (frontend is Cloudflare-gated here) and read its
   target on-chain; or obtain Kizzy's address list from the team.
3. **Merkl campaign exposure (cost: the funded reward budget, ~low-tens-of-$k at most).**
   If Kizzy funds Merkl campaigns, its reward budget's integrity depends on Merkl/Angle. Settling action:
   confirm whether a Kizzy-controlled EOA calls DistributionCreator.createCampaign and size the live
   campaign budget; then rely on Merkl's own audits.

---
## 5. Denominators / coverage
- Contracts examined & classified: treasury + fund-flow EOAs (5), external infra (7: USDC, Permit2,
  UniversalRouter, UniV3 pool+factory, WMON, Merkl), other-protocol contracts ruled out (aHYPERLOOP/
  Accountable, Meson bridge, VaultV2×3, Layer3 CUBE, 0x88748318 payment proxies).
- Every Inventory row has a live read or verified/decompiled source on disk (src/vault, src/distributor,
  evidence/*). Set claims (treasury call-targets) reconstructed from tx history, on disk.
- Guards priced: the only guards are off-chain (keys/backend) → unpriceable on-chain, flagged out of scope.
- Conservation invariant (KESO issued ≤ USDC backing): enforced off-chain only; not represented on-chain.

## 6. Off-chain components the system's safety depends on (and what breaks if they decide wrong)
- Custody keys for treasury/aggregator/payout EOAs → sign all fund movements; wrong ⇒ total loss.
- Withdrawal-authorization backend → decides which user withdrawals execute; wrong/compromised ⇒ user funds drained.
- KESO ledger / odds & settlement engine → off-chain accounting of bets and balances; wrong ⇒ mispaid users.
None of these are on-chain; a clean on-chain verdict says nothing about them.
