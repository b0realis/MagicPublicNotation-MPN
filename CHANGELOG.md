# Changelog

MPN versions are drafts while the major number is 0. A record names its
version in its first header, `[Notation "MPN/0.2"]`; the identifier changes
whenever a change would make an existing reader misread a record (a new
event, field or zone, or a new meaning for an old one). Only headers, which
every reader may ignore, can be added within a version. A reader of a new
version reads the older ones too, with their own meanings.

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
