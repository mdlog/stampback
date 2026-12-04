# onyx-1 receipts

Signers: deployer `g107eem5jpqrklstpwgdhn5mh0acp67zd49h3vfx`, reader `g1fh5th59uug9exvnkt55754w8e8ushckaxgewz0`, intruder `g12mw6eqp268ez744vvj4cx4dp7pevflsnnvlgyk` (all funded only by the onyx-1 agent faucet, 50 GNOT each).

GnoScan has no built-in onyx-1 network, so the links open it in custom-network mode pointed at the onyx-1 RPC and indexer. Each hash can also be checked with the indexer query at the end.

| # | transaction | signer | block | result | what it shows | hash (base64 / hex) |
|---:|---|---|---:|---|---|---|
| 1 | deploy realm `stampback/v1` | deployer | 1617815 | ok | 99,084,533 gas; package enabled by gpao ~30 s later | [`8m3Ubi5RGbcjuYdD4iusTz0wG+6cQU+d9SrLSjJPd6E=`](https://gnoscan.io/transactions/details?txhash=8m3Ubi5RGbcjuYdD4iusTz0wG%2B6cQU%2Bd9SrLSjJPd6E%3D&type=custom&rpcUrl=https%3A%2F%2Frpc.onyx.testnets.gno.land&indexerUrl=https%3A%2F%2Findexer.onyx.testnets.gno.land) / `f26dd46e2e5119b723b98743e22bac4f3d301bee9c414f9df52acb4a324f77a1` |
| 2 | deploy example realm `stampback/shop` | deployer | 1617829 | ok | 6,422,548 gas | [`BBp382n8ogS1Xm0bzLaTNCyYD5hX+7kkmdUvap/doBM=`](https://gnoscan.io/transactions/details?txhash=BBp382n8ogS1Xm0bzLaTNCyYD5hX%2B7kkmdUvap%2FdoBM%3D&type=custom&rpcUrl=https%3A%2F%2Frpc.onyx.testnets.gno.land&indexerUrl=https%3A%2F%2Findexer.onyx.testnets.gno.land) / `041a77f369fca204b55e6d1bccb693342c980f9857fbb92499d52f6a9fdda013` |
| 3 | `Post` to reader, 72 h | deployer | 1617839 | ok | +1,200 bytes, 120,000 ugnot deposit (first postcard in an empty tree) | [`p9YnMx3aq48x719QdDN+HCNf5rg8x47n7B2leMjkVDQ=`](https://gnoscan.io/transactions/details?txhash=p9YnMx3aq48x719QdDN%2BHCNf5rg8x47n7B2leMjkVDQ%3D&type=custom&rpcUrl=https%3A%2F%2Frpc.onyx.testnets.gno.land&indexerUrl=https%3A%2F%2Findexer.onyx.testnets.gno.land) / `a7d627331ddaab8f31ef5f5074337e1c235fe6b83cc78ee7ec1da578c8e45434` |
| 4 | `PickUp(1)` by the intruder | intruder | 1617840 | **refused** | `stampback: PickUp: no postcard #1 is waiting for you`; sent with `-simulate skip` so the chain records it | [`7q/uROXYVRtEuW+9S2HbuiXmfl+1KyF+kpIIgulePc4=`](https://gnoscan.io/transactions/details?txhash=7q%2FuROXYVRtEuW%2B9S2HbuiXmfl%2B1KyF%2BkpIIgulePc4%3D&type=custom&rpcUrl=https%3A%2F%2Frpc.onyx.testnets.gno.land&indexerUrl=https%3A%2F%2Findexer.onyx.testnets.gno.land) / `eeafee44e5d8551b44b96fbd4b61dbba25e67e5fb52b217e92920882e95e3dce` |
| 5 | `PickUp(1)` by the addressee | reader | 1617841 | ok | −1,169 bytes, **116,900 ugnot refunded to reader; total tx cost −110,240 ugnot** | [`QBeA7jzKY1rUrL1/tpifrM/cI+b6XXIJcA/L1Pcn7MU=`](https://gnoscan.io/transactions/details?txhash=QBeA7jzKY1rUrL1%2FtpifrM%2FcI%2Bb6XXIJcA%2FL1Pcn7MU%3D&type=custom&rpcUrl=https%3A%2F%2Frpc.onyx.testnets.gno.land&indexerUrl=https%3A%2F%2Findexer.onyx.testnets.gno.land) / `401780ee3cca635ad4acbd7fb6989faccfdc23e6fa5d7209700fcbd4f727ecc5` |
| 6 | `Post` to reader, 1 h (to reclaim) | deployer | 1617842 | ok | +1,179 bytes | [`a7JTEUX4GW/YpWc8oMF71NKGeww5UO1OLRze/sHHTSM=`](https://gnoscan.io/transactions/details?txhash=a7JTEUX4GW%2FYpWc8oMF71NKGeww5UO1OLRze%2FsHHTSM%3D&type=custom&rpcUrl=https%3A%2F%2Frpc.onyx.testnets.gno.land&indexerUrl=https%3A%2F%2Findexer.onyx.testnets.gno.land) / `6bb2531145f8196fd8a5673ca0c17bd4d2867b0c3950ed4e2d1cdefec1c74d23` |
| 7 | `shop.Order` → `Notify` to reader | reader | 1617843 | ok | +2,229 bytes in stampback, +10 in shop; postcard #3 names the shop realm as sender | [`Nocl1d1TN392zCEZXc0dtNvzgyDqeXxTUUqSclp1XIM=`](https://gnoscan.io/transactions/details?txhash=Nocl1d1TN392zCEZXc0dtNvzgyDqeXxTUUqSclp1XIM%3D&type=custom&rpcUrl=https%3A%2F%2Frpc.onyx.testnets.gno.land&indexerUrl=https%3A%2F%2Findexer.onyx.testnets.gno.land) / `368725d5dd53377f76cc21195dcd1db4dbf38320ea797c53514a92725a755c83` |

Check any of them against the public indexer:

```sh
curl -s https://indexer.onyx.testnets.gno.land/graphql/query -H 'Content-Type: application/json' \
  -d '{"query":"{ getTransactions(where: {hash: {eq: \"7q/uROXYVRtEuW+9S2HbuiXmfl+1KyF+kpIIgulePc4=\"}}) { block_height success gas_used response { log } messages { value { ... on MsgCall { caller func args } } } } }"}'
```

Full gnokey output: `01-deploy-realm.txt`, `02-deploy-shop.txt`, `03-stage.txt`. Live page checks: `04-gnoweb-checks.txt`.
