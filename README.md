# 🍺 Questboard

**A tavern notice board for crowdfunded on-chain quests, built as a single Gno realm.**

Pin a quest with a GNOT reward. Anyone who wants the same thing can chip in and grow the pot. Adventurers post a link to their work, the patron awards one entry, and the realm pays the whole pot to the winner. If the quest is cancelled before anyone enters, or it goes stale without an award, every backer gets back exactly what they put in.

The whole app runs inside gnoweb. There is no separate frontend: every page is the realm's `Render` output, and every button opens a prefilled transaction (Adena or `gnokey`).

| | |
|---|---|
| Realm | `gno.land/r/g1cutwg8cgpttefz37d7ylkd6grxux6j6c7fk2mt/questboard` |
| Network | Gno.land testnet **Onyx** (`onyx-1`) |
| Live board | https://onyx.testnets.gno.land/r/g1cutwg8cgpttefz37d7ylkd6grxux6j6c7fk2mt/questboard |
| Source on chain | https://onyx.testnets.gno.land/r/g1cutwg8cgpttefz37d7ylkd6grxux6j6c7fk2mt/questboard$source |
| Built for | [Gnome Tavern hackathon](https://dorahacks.io/hackathon/gnome-tavern/detail) |
| Demo video | [questboard-demo.mp4](https://github.com/vietphan98/questboard/releases/download/v1.0.0/questboard-demo.mp4) (also on the [v1.0.0 release](https://github.com/vietphan98/questboard/releases/tag/v1.0.0)) |
| Deploy tx | [GnoScan (Onyx, height 1693770)](https://gnoscan.io/transactions/details?txhash=a8d93f4374542697fa57e3c8aeabd48a83926b44845b207e4290502252cc757f&chainId=onyx-1) |

![Questboard home on the Onyx testnet](docs/screenshots/01-home.png)

## Why

Small tasks around an ecosystem (a translation, a tutorial, a bug hunt, a mascot) rarely justify a grant, but several people often want the same thing done. Questboard turns that into a shared bounty:

- **Crowdfunded rewards.** One person posts, anyone can add to the pot.
- **Trust-minimised escrow.** The coins never leave the realm until an award or a refund, and the rules fit in a few hundred lines of Gno anyone can read.
- **Fair refunds.** Backers are tracked one by one, so a cancel or an expiry pays each of them back their exact contribution.
- **A reason to come back.** Winners earn XP and climb from Tavern Regular to Legend; backers earn renown when quests they funded get done.

## Demo

An 80-second walkthrough of the live realm on Onyx: the board, a quest page, a real `Fund` transaction, an awarded quest, a profile and the hall of heroes.

- Video: [questboard-demo.mp4](https://github.com/vietphan98/questboard/releases/download/v1.0.0/questboard-demo.mp4)
- Release: [v1.0.0 — Gnome Tavern submission](https://github.com/vietphan98/questboard/releases/tag/v1.0.0)

## How it works

1. **Post.** `PostQuest(title, details, days)` with at least 0.1 GNOT attached. The quest is open for 1 to 90 days.
2. **Back.** `Fund(id)` with at least 0.01 GNOT adds to the reward while the quest is open.
3. **Enter.** `Submit(id, proof, note)` with an http(s) link before the deadline. Submitting again replaces your entry. The patron cannot enter their own quest.
4. **Award.** The patron calls `Award(id, adventurer)` any time before the deadline or during a 3-day judging window after it. The whole pot goes to the winner.
5. **Refund.** With no entries, the patron can `Cancel(id)` at any time. If a quest passes its deadline with no entries, or the judging window ends without an award, anyone can call `Refund(id)`.

```
Open
 ├─ Award ───────────────▶ Awarded
 ├─ Cancel (no entries) ─▶ Cancelled
 └─ deadline ─▶ Judging (3 days)
                 ├─ Award ─────▶ Awarded
                 └─ no award ──▶ Refundable ─ Refund ─▶ Refunded
```

### XP and ranks

A win is worth 50 XP plus 1 XP per 0.02 GNOT of reward.

| Rank | XP |
|---|---:|
| 🍺 Tavern Regular | 0 |
| 🗡️ Apprentice | 50 |
| 🛡️ Journeyman | 200 |
| ⚔️ Veteran | 500 |
| 🐉 Hero | 1000 |
| 👑 Legend | 2500 |

Backers earn 1 renown per 0.1 GNOT they put into quests that end with an award, and get titles from Supporter to Guild Founder.

## Pages

| Path | What it shows |
|---|---|
| `:` | Stats, open quests, quests waiting for a refund, recent winners, top 5 heroes |
| `:quest/{id}` | Task, status, a Submit form, Fund/Cancel/Refund buttons, entries with Award buttons, backers |
| `:u/{address}` | Rank, XP, earnings, quests won and posted |
| `:leaderboard` | Full hall of heroes and the rank table |
| `:archive` | Every awarded, cancelled or refunded quest |
| `:help` | The rules above |

| Open quest with the Submit form | Awarded quest |
|---|---|
| ![](docs/screenshots/02-quest-open.png) | ![](docs/screenshots/03-quest-awarded.png) |

| Adventurer profile | One-click Fund action |
|---|---|
| ![](docs/screenshots/04-profile.png) | ![](docs/screenshots/07-fund-action.png) |

## Use it on the testnet

From the browser: open the live board, connect Adena on the Onyx testnet, and use the links and forms on each page. Get free test GNOT at https://faucet.gno.land.

From the command line:

```sh
REALM=gno.land/r/g1cutwg8cgpttefz37d7ylkd6grxux6j6c7fk2mt/questboard
NET="-chainid onyx-1 -remote https://rpc.onyx.testnets.gno.land:443"

gnokey maketx call -pkgpath $REALM -func PostQuest \
  -args "Write a gnodev tutorial" -args "Five minutes, from install to first call" -args 7 \
  -send 1000000ugnot -gas-fee 1000000ugnot -gas-wanted 30000000 $NET mykey

gnokey maketx call -pkgpath $REALM -func Fund -args 1 \
  -send 500000ugnot -gas-fee 1000000ugnot -gas-wanted 30000000 $NET mykey

gnokey maketx call -pkgpath $REALM -func Submit \
  -args 1 -args "https://github.com/me/tutorial" -args "Done!" \
  -gas-fee 1000000ugnot -gas-wanted 30000000 $NET mykey

gnokey maketx call -pkgpath $REALM -func Award -args 1 -args g1... \
  -gas-fee 1000000ugnot -gas-wanted 30000000 $NET mykey

gnokey query vm/qrender -data "$REALM:quest/1" -remote https://rpc.onyx.testnets.gno.land:443
```

## Use it from another realm

Read-only helpers return plain values, so other realms can build on the board (for example, to gate a role on a minimum rank):

```go
import "gno.land/r/g1cutwg8cgpttefz37d7ylkd6grxux6j6c7fk2mt/questboard"

xp, rank, won, earned, renown := questboard.ProfileSummary(addr)
title, patron, pot, phase, deadline, entries := questboard.QuestSummary(1)
count := questboard.QuestCount()
escrowed, paidOut, refunded := questboard.Totals()
```

Every state change also emits an event (`QuestPosted`, `QuestFunded`, `QuestEntry`, `QuestAwarded`, `QuestCancelled`, `QuestRefunded`) for indexers.

## Run it locally

Requires the Gno toolchain (`curl -fsSL https://raw.githubusercontent.com/gnolang/gno/master/misc/install.sh | sh`).

```sh
cd r/questboard
gno test -v .
gnodev .
```

Open http://localhost:8888. `scripts/seed-demo.sh` fills the local board with sample quests using keys named `qb-mira`, `qb-bram`, `qb-tilda`, `qb-orin` from your local keybase (gnodev funds them automatically).

## Design notes

- **Escrow safety.** Payable functions only accept a direct user call (`cur.Previous().IsUserCall()`), so an intermediate realm cannot reuse the transaction's coin envelope. Only `ugnot` is accepted.
- **Caller identity** comes from `cur.Previous().Address()`, never from the transaction origin.
- **Accounting.** Each quest keeps its own pot and backer list; global totals for escrowed, paid and refunded GNOT are shown on the home page and covered by tests.
- **Bounded state.** Titles, details, proofs and notes have length limits; each quest accepts at most 50 entries and 200 backers.
- **Safe rendering.** All user text goes through `p/nt/markdown/sanitize`, and proof links must be http(s).
- **Tests.** `questboard_test.gno` covers posting and validation, funding, entries, awards and payouts, the judging window, cancel and refund balances, ranks, and every rendered page.

## Project layout

```
r/questboard/
  quest.gno            types, state, phases, ranks
  board.gno            public API: PostQuest, Fund, Submit, Award, Cancel, Refund, read helpers
  render.gno           gnoweb pages (mux router, txlink buttons, gno-form)
  errors.gno           error values
  questboard_test.gno  tests
scripts/
  seed-demo.sh         fill a board with sample quests
  deploy-testnet.sh    addpkg to Onyx
```

## License

MIT
