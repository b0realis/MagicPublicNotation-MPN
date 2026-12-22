# Changelog

MPN versions are drafts while the major number is 0. A record names its
version in its first header, `[Notation "MPN/0.3"]`; the identifier changes
whenever a change would make an existing reader misread a record (a new
event, field or zone, or a new meaning for an old one). Only headers, which
every reader may ignore, can be added within a version. A reader of a new
version reads the older ones too, with their own meanings.

## MPN 0.3 — revised 22 December 2026

No record changes meaning, so the identifier stays `MPN/0.3`. The move list
is told differently in three cases; the example records and their move lists
are unchanged:

- **The entry resolving** (move list §3, §6, §7). When a state's stack is the
  stack before it without its top entry, that entry is resolving. A card
  leaving play meanwhile (†, ✕, ↩, ↧, ⇥) and a damage with no source are
  told on that entry's own line — the spell's or the ability's — and no
  longer on whatever line came last (`City of Brass deals 1; † Savannah
  Lions`). Combat keeps its own rules. The rule reads the stack, so `MPN/0.1`
  and `MPN/0.2` records are told the same way.
- **Lives in order** (move list §7). A life told on an earlier line never
  stands above a later line of the same player; it then has a line of its
  own.
- **A player's counters** (move list §8). The kinds one state changes for one
  player are one line, `W experience 1, poison 3`, at most 32 kinds and then
  `… +n`, so a record with thousands of kinds is told in bounded time.

The reference implementation (§13 of the specification): its recorder names a
resolving spell as its damage's `source`, by the handle the spell had on the
stack (before, that `source` was `""`); its reader refuses a seat in
`attached_to` in an `MPN/0.1` or `MPN/0.2` record; its strict validator warns
of a fighter that phases out after its combat was written.

## MPN 0.3 — draft, 22 December 2026

From [issue #1](https://github.com/b0realis/MagicPublicNotation-MPN/issues/1).
The format now states its aim: **from the headers and the records through
serial N alone, with no rules engine, a reader reconstructs everything a
neutral observer could see at that point** (§1). What a 0.2 reader would
misread, and so needs the new identifier:

- **A card can be followed across public zones: `was`** (§4). Each zone
  change still makes a new handle; the new object's row may name the handle
  the same card had before. Only when the move was public from end to end:
  never into or out of a hand or a library, never for a token or a copy,
  never to or from a masked face-down card. A new subsection says what the
  record keeps when a card goes from public to private and back: a fresh
  handle each time, and no link.
- **Ordered zones: `order`** (§5). Within one owner's pile in one zone,
  ascending `order` is bottom to top; unique, gaps allowed, the whole pile or
  none of it. A graveyard above all.
- **Phasing is a status, not a zone** (§5): a phased-out permanent stays a
  `battlefield` row with `phased_out: true` and keeps its handle. The zone
  `phased_out` is gone.
- **The command zone**: the zone `command` (§5).
- **An attachment to a player**: `attached_to` takes `P1` or `P2` as well as
  an object handle (§5).
- **A player's counters**: the required `counters`, an object of counts for
  poison, energy, experience and any other kind (§5). The field `poison` is
  gone.
- **Every life change has its record**: the new event `life` — `player`,
  `change` and a `cause` of `gain`, `loss` or `payment` — for life gained,
  lost or paid other than by `damage` or `mana_burn` (§6).

The move list ([`mpn-move-list.md`](mpn-move-list.md)) tells which card,
when, and every life change:

- **Which card: handles** (§5). A card a line points at carries its handle in
  square brackets, `Ironroot Treefolk [o24]`, exactly when its name alone
  would not say which: another card of that name is in the same zone at that
  moment and the same list does not name them all. `⚔ Goblin ×3` stays when
  all three Goblins attack. The line a card arrived on tells its handle when
  a later line does, so a reader can follow it.
- **Steps** (§9). Each line stands under the step it happened in: `combat`
  (the beginning of combat), `attack`, `block`, `strike` (first-strike
  damage), `damage`, `cmbt end`; `end` and `cleanup` apart. Steps in which
  nothing is told are left out, as before.
- **Lives** (§7). A payment reads `pays 2 → W 18`; a gain or a loss keeps its
  line (`W +4 → 24`); totals still come from the states.
- **Also told** (§8): a permanent phasing out and in, and a player's counters
  after they changed (`B poison 3`); a counterspell's target; an Aura put on
  a player.

Reading older records (§11 of the specification): a 0.3 reader reads
`MPN/0.1` and `MPN/0.2` with their own meanings and brings their states to
0.3's shape as it reads — `zone: "phased_out"` is the battlefield with
`phased_out: true`, `poison: n` is `counters: {"poison": n}` (§9). Each
record is held to its own version: a 0.3 record with `poison`, or a 0.2
record with `was`, is an error.

The reference implementation writes `MPN/0.3`, reads all three versions,
and its strict validator checks every new rule; its tests compare the fold of
whole recorded games, at many serials, with the engine's own public table.
Examples: a recorded `MPN/0.3` duel (`treefolk-and-raiders`: two Ironroot
Treefolk in play and two spells aimed at one of them), four hand-written
records for the command zone, an Aura on a player, a player's counters and
phasing, each with its move list, and six new invalid records. The older
example records are unchanged; their move lists are rendered anew.

## MPN 0.2 — revised 18 December 2026

No record changes meaning, so the identifier stays `MPN/0.2`:

- **A recording cut off by a crash (§10).** How a reader recovers one: never
  silently, only as an explicit step that keeps every whole line up to the
  last one that reads, writes another file and marks where it was cut, with
  a `close` and never an invented `result`.
- **The conformance checklist and the reference's gaps (§12, §13).** The
  reference implementation now has a strict validator beside its reader,
  [`reference/mpn_validator.gd`](reference/mpn_validator.gd): it closes every
  leniency §13 listed (duplicate keys, serials, spacing, timestamps,
  annotation and optional fields, counters, negative marked damage, handle
  lifetimes, repeated `removed` entries and stack handles, a leading
  byte-order mark) and keeps every limit the reader keeps, so a record it
  calls valid is one the reader opens. It reports every problem with its
  line, and warns where the draft says SHOULD.
- **The acceptance test** ([`reference/check_examples.gd`](reference/check_examples.gd))
  also holds every example to the strict validator, and every invalid one
  must fail it.

## MPN 0.2 — revised 17 December 2026

No record changes meaning, so the identifier stays `MPN/0.2`:

- **Combat pairs (§5).** A creature blocking several attackers, or a band
  blocked through one member, appears in one pair per attacker it blocks;
  only objects on the battlefield are listed as attackers or in a pair, and a
  reader SHOULD show only those as fighting (earlier records may still list a
  creature that died in the combat). A writer may tell a band in a `comment`.
- **The games of a match (§3).** How `Match` and `Game` group records, and
  **match bundles**: an ordinary ZIP of the match's records, unchanged, plus
  an optional `match.txt`, with the checks a reader makes before trusting it.
  A record still holds one game.
- **The move list (revised).** A creature that died in combat is marked on
  the attack or block line that names it, a death to first strike reads
  `first strike †`, and an attacker's combat damage to a player is told on
  its attack line. Outside combat nothing changes. Three examples'
  expected move lists were re-rendered; the reference move list was updated.

## MPN 0.2 — draft, 4 December 2026

What a 0.1 reader would misread, and so needs the new identifier:

- **`leave` and `die` name the handle the card had in the zone it left**,
  for every destination. A 0.1 writer could name the handle the card had
  just been given in a public destination (stack to graveyard, battlefield
  to exile).
- **A stack row's `x` and `mode` are written only for a spell or ability that
  has an X, or is modal.** In 0.1 a writer could write `0` for "none".
- **At most 8,192 live public objects at once** (§10), so that a reader can
  bound its memory.

Reading: a 0.2 reader MUST read `MPN/0.1` records with 0.1's meanings and
SHOULD name a version it does not implement when refusing it (§11). Handle
suffixes up to 2^63−1 are stated plainly, so that readers accept all 19
digits.

Clarified for every version: cards that become public together (a revealed
hand) are listed in a public order, never in the order they reached the
hand; a library's top card shown face up gets a new handle after a shuffle;
a Shahrazad sub-battle is not recorded, but may be marked with `comment`
events (§1); `RulesOptions`, not `RulesProfile`, says which rules were played
(§3); the conformance checklist gains rows for older versions, the live
object limit and revealed hands.

The move list ([`mpn-move-list.md`](mpn-move-list.md)) reads 0.1 and 0.2
alike, and now defines byte for byte: names clipped to 64 characters and
lists to 32 entries (`… +N`), the whole list to 4,000,000 characters, line
breaks and direction controls cleaned, at least one space after the phase,
a sourceless `cast` or `activate` told as `?`, whole numbers, `½-½` for a
draw, the order of life lines, where a card that left play went, and the
`⇥` fallback for zones without a mark. Real games render as before: the two
0.1 examples are unchanged byte for byte.

Examples: a recorded 0.2 game with its move list
([`goblins-and-treefolk`](mpn-examples/goblins-and-treefolk.mpn)) and seven
broken records under [`mpn-examples/invalid/`](mpn-examples/invalid/).
The reference reader reads both versions and the acceptance script checks
the broken records too.

## MPN 0.1 — draft, 21 October 2026

- The record format: headers, the public state and its patches, public
  handles, the event vocabulary, ordering and reconstruction, limits and
  the conformance checklist ([`mpn-specification.md`](mpn-specification.md)).

### Additions within 0.1

- **24 October 2026** — the move list, a readable rendering of a record,
  defined byte for byte ([`mpn-move-list.md`](mpn-move-list.md)); its two
  worked examples with their expected text; and the implementation guide
  ([`mpn-implementation-guide.md`](mpn-implementation-guide.md)). Writers
  name a card that left play out of sight in its `leave` and `die` events by
  the handle it had (§4's historical handles); earlier records omit
  `object` there.
- **7 November 2026** — MPN moves to its own repository, so that other Magic
  programs can take part in its development.
