#!/bin/bash
# Kizzy audit — re-runnable command log (key steps). Requires cast (foundry) + jq + curl.
export KEY="<ETHERSCAN_API_KEY>"
export API="https://api.etherscan.io/v2/api?chainid=143"   # Etherscan V2 multichain -> Monad
export RPC="https://rpc.monad.xyz"
USDC=0x754704Bc059F8C67012fEd69BC8A327a5aafb603
VAULT=0x33Fa76352f1cDCaf030bD663b6582CF8167A4893
esc(){ curl -sS "${API}&module=$1&action=$2&$3&apikey=${KEY}"; }
# 1. anchor: DefiLlama kizzy config (owner EOA)
grep -n -A6 '"kizzy"' evidence/defillama_sumTokens.js
# 2. vault is an EOA holding the TVL
cast code $VAULT --rpc-url $RPC | wc -c   # -> 3 (=="0x") => EOA
cast call $USDC 'balanceOf(address)(uint256)' $VAULT --rpc-url $RPC   # -> 72424296170
# 3. treasury only ever calls Permit2/Router/USDC (scan 800 txs)
for pg in 1 2 3 4; do esc account txlist "address=$VAULT&startblock=0&endblock=latest&page=$pg&offset=200&sort=asc" | jq -r '.result[].to'; done | sort -u
# 4. non-swap USDC counterparties are EOAs (aggregator/payout)
esc account tokentx "contractaddress=$USDC&address=$VAULT&page=1&offset=1000&sort=desc" | jq -r '.result[]|select(.from!="0x659bd0bc4167ba25c62e05656f78043e7ed4a9da" and .to!="0x659bd0bc4167ba25c62e05656f78043e7ed4a9da")|.from+" "+.to'
cast code 0x17d45117a64e0e9d3b0d9930e4fe79ee31629453 --rpc-url $RPC   # -> 0x (EOA)
cast code 0xecf7a211fe1164519855179f96fdd45daf4e4067 --rpc-url $RPC   # -> 0x (EOA)
# 5. Merkl distributor is Angle canonical (same addr ERC1967Proxy on ETH mainnet)
curl -sS "https://api.etherscan.io/v2/api?chainid=1&module=contract&action=getsourcecode&address=0x3Ef3D8bA38EBe18DB133cEc108f4D14CE00Dd9Ae&apikey=${KEY}" | jq -r '.result[0].ContractName'
# 6. approvals (value at risk) — Permit2 infinite, canonical
cast call $USDC 'allowance(address,address)(uint256)' $VAULT 0x000000000022d473030f116ddee9f6b43ac78ba3 --rpc-url $RPC
