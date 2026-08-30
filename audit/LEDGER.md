# Kizzy — Adversarial Audit Ledger
Chain: Monad mainnet (chainId 143). Pinned block: 100463230 (2026-08-30T11:55:39Z). Re-read at head 100467254 (no drift).
Target framing: DefiLlama slug "kizzy", Prediction Market, TVL ~$72k USDC on Monad.
Anchor of record: DefiLlama-Adapters registries/sumTokens.js -> kizzy -> monad owner 0x33Fa76352f1cDCaf030bD663b6582CF8167A4893, token USDC.

## R1 — Inventory (component : nature : how reached : holds : code-on-disk)
KIZZY-OWNED (definitive / tightly linked), all EOAs (code size 0):
- 0x33Fa76352f1cDCaf030bD663b6582CF8167A4893  Kizzy USDC treasury/"vault" EOA. $72,424 USDC + 1355 MON. From DefiLlama sumTokens config. HOLDS VALUE. EOA (no code).
- 0x17d45117a64e0e9d3b0d9930e4fe79ee31629453  Deposit aggregator EOA (repeated large USDC -> treasury). $4.99. EOA.
- 0xecf7a211fe1164519855179f96fdd45daf4e4067  Payout/settlement EOA (bidirectional w/ treasury). $229. EOA.
- 0x380850effbaef0be65e10e964c23f320e4917334  Operational EOA. $53. EOA.
- 0x6e3feda426db6ca4b80f5b18cc153239b3f7c41e  MON disperse tool (withdraw()/owner()). 9149 MON. Funded treasury once + many EOAs. contract (evidence: bytecode).
EXTERNAL SHARED INFRA the Kizzy value TOUCHES (composed-of dependencies, not Kizzy code):
- 0x754704Bc059F8C67012fEd69BC8A327a5aafb603  USDC (FiatTokenProxy), 6 dec, ~$234.8M supply. verified.
- 0x000000000022d473030f116ddee9f6b43ac78ba3  Permit2 (canonical, all-chains). treasury granted infinite USDC allowance.
- 0x0d97dc33264bfc1c226207428a79b26757fb9dc3  Uniswap UniversalRouter (verified). only contract the treasury calls (0x3593564c execute).
- 0x659bd0bc4167ba25c62e05656f78043e7ed4a9da  UniswapV3Pool WMON/USDC 0.3%. verified name. treasury swap venue.
- 0x204FAca1764B154221e35c0d20aBb3c525710498  UniswapV3Factory (verified).
- 0x3bd359C1119dA7Da1D913D1C4D2B7c461115433A  WMON (Wrapped MON).
- 0x3Ef3D8bA38EBe18DB133cEc108f4D14CE00Dd9Ae  Merkl Distributor (Angle canonical, ERC1967Proxy same addr on ETH mainnet). $13,783. shared reward infra. src on disk src/distributor/.
- 0x8BB4C975Ff3c250e0CeEA271728547f3802B36Fd / 0x1d643967...  Merkl DistributionCreator (Angle canonical). shared.
OUT-OF-SCOPE other protocols surfaced in the wallet web (NOT Kizzy — logged to prevent mis-attribution):
- 0x23b148d8f389c5821739381f1ff87bb7e1162566  "aHYPER Looping Vault" (aHYPERLOOP) = Accountable Capital (projects/accountable/index.js). $20,388. src on disk src/vault/.
- 0x25aB3Efd... -> impl 0x512fc515 (unverified) = Meson cross-chain swap/HTLC bridge (getShortCoinType/bondSwap/lock/release). $21.
- 0x78999cc9.../0x75753e49.../0x7db28175...  "VaultV2" instances (Accountable-family). ~$0.
- 0x1195cf65...  Layer3 CUBE (NFT). unrelated.
- 0x88748318-owned 30 UUPS payment proxies (withdraw/feeRecipient/MAX_FEE_BPS), aggregate ~$1,015. owner=deployer EOA. peripheral payment/fee service; not tied to Kizzy treasury.

## R2 — Exits (paths value leaves / claims issued)
KIZZY-AUTHORED ON-CHAIN EXITS: **NONE** — Kizzy has no custom value-holding/logic contract. Enumerated the treasury's entire 800-tx history: only Permit2 approve, USDC approve, UniversalRouter execute (swaps).
Value can leave Kizzy addresses only by:
- E1 EOA transfer signed by Kizzy's off-chain key (deposit sweep, withdrawal, payout). Guard = private key + off-chain backend. OFF-CHAIN → out of scope (§8).
- E2 Treasury swap on Uniswap (self-initiated by Kizzy key). Not an external-attacker exit; external MEV = out of scope (§8).
- E3 Permit2 transfer of the infinite-approved USDC — requires the treasury's own signed permit. OFF-CHAIN key → out of scope.
No mint/credit/wrap/share issuance on-chain (KESO is an off-chain ledger balance per docs).

## R3 — Seams
- S1 off-chain backend  ->  on-chain EOA action (which deposits credit KESO, which withdrawals are signed). THE critical seam. OFF-CHAIN, unauditable from chain.
- S2 treasury  ->  Uniswap pool (price/exec). external, canonical.
- S3 Kizzy budget -> Merkl campaigns. external, canonical audited infra.

## R4 — Numbers
No on-chain value computation in Kizzy code. Share/odds/KESO accounting is off-chain. Verdict per cell: N/A on-chain.

## R5 — Guards (with dollar price to defeat)
- G1 Private keys of Kizzy EOAs (treasury/aggregator/payout). Protects $72k+. Price to defeat = key compromise. OFF-CHAIN, unpriceable on-chain, OUT OF SCOPE.
- G2 Off-chain backend authorization (deposit/withdraw/settlement). Protects user balances/KESO. OFF-CHAIN, OUT OF SCOPE.
- G3 Permit2 infinite USDC approval: on-chain, but transfer requires treasury's own signature → not defeatable by an external caller. Canonical Permit2.
No on-chain guard exists whose defeat price can be undercut by an unpermissioned attacker.

## R6 — Invariants
- I1 (master conservation) KESO issued <= USDC backing: enforced OFF-CHAIN only; not represented or checkable on-chain. On-chain there is no share/backing relation.
- I2 treasury USDC balance == sum of key-signed net flows: trivially true; governed by keys.

## R7 — Failure sites
None on-chain (no Kizzy contract with state writes near failure points).

## R8 — Anomalies (resolved)
- A1 DefiLlama projects/kizzy/index.js 404 everywhere yet jsDelivr flat-list showed it -> RESOLVED: file removed; Kizzy is config-driven in registries/sumTokens.js (owner EOA). cited: evidence/defillama_sumTokens.js.
- A2 web-search "kizzy" surfaced 0x1195/0x25aB/0x3ef3 etc -> RESOLVED: Layer3/Meson/Merkl/Accountable, not Kizzy. cited on-chain names.
- A3 treasury "vault" is an EOA that only swaps -> RESOLVED: custodial treasury/market-making wallet; consistent with off-chain-settlement app model (docs).
- A4 0x88748318 payment proxies touched by a Kizzy EOA -> RESOLVED: peripheral ~$1k fee service, owner-gated withdraw, not treasury-linked.

## R9 — Open questions (genuine external blockers)
- Q1 The off-chain backend/custody logic that actually governs the $72k (which withdrawals it signs, KESO<->USDC accounting, key custody). NOT on chain; cannot be audited from chain state. This is where the dominant risk lives. Settling action would require the off-chain system (not in scope; app frontend is Cloudflare-gated).
- Q2 Whether the Merkl campaign funder 0x345e93 is Kizzy-operated. Immaterial to verdict: Merkl is Angle's canonical audited shared infra regardless.
