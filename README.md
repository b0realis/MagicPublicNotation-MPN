# Magic Public Notation (MPN)

**A record of what happened, not a recipe for making it happen again.**

MPN is a proposed open, text-based format for the **public history of a
two-player Magic: The Gathering game**: everything both players and any
onlooker at the table could see, and never a hidden card. A game recorded by
one program can be read, replayed as a sequence of public states and shown
as a readable move list by another, the way chess games travel as PGN.

**Its aim:** from a record alone, with no rules engine, a reader rebuilds
everything a neutral observer could see at any point of the game — lives and
counters, every public card with its zone, status and attachment, the stack,
the combat, the turn and step — and can follow a card from the stack into
play and on to its graveyard.

**Status: MPN 0.3, a draft** (22 December 2026), format identifier `MPN/0.3`.
Readers of 0.3 also read `MPN/0.2` and `MPN/0.1` records
([what changed](CHANGELOG.md)).
It is a community proposal, independent of any one program, and not an
official Magic standard. Developers of other Magic programs (clients,
simulators, tournament tools, archives) are invited to read it, implement it
and shape it.

## What is here

| | |
|---|---|
| [`mpn-specification.md`](mpn-specification.md) | **The specification**: encoding and grammar, headers, identity and visibility, the public state, the event vocabulary, ordering and reconstruction, writing and reading, limits and trust, compatibility, and the conformance checklist. |
| [`mpn-move-list.md`](mpn-move-list.md) | **The move list**: how a record is told for people, one action a line under its step, a card of several of one name told by its handle, defined byte for byte. |
| [`mpn-implementation-guide.md`](mpn-implementation-guide.md) | **The implementation guide**: what to build in another Magic program (a writer, a reader, the move list), how the work is accepted, and the pitfalls. |
| [`mpn-examples/`](mpn-examples/) | Ten complete records (`MPN/0.1`, `0.2` and `0.3`) and eight expected move lists, and in [`invalid/`](mpn-examples/invalid/) broken records a reader must refuse: the acceptance tests. |
| [`reference/`](reference/) | The reference reader, strict validator and move-list renderer (GDScript, Godot 4) and a script that runs the acceptance tests. |
| [`implementations/`](implementations/) | Programs that read or write MPN, and their notes. |
| [`CHANGELOG.md`](CHANGELOG.md) | What changed, version by version. |

## A taste

A record begins with its headers, then one numbered record a line:

```text
[Notation "MPN/0.3"]
[Visibility "public"]
[Coverage "public-observations"]
[Started "2026-12-22T08:43:35Z"]
```

and its move list tells the game like this (shortened, from
[`treefolk-and-raiders.txt`](mpn-examples/treefolk-and-raiders.txt)):

```text
[B "Black Wizard"]
[G "Green Wizard"]
[Date "2026-12-22"]
[Result "0-1"]

Turn 8 · Green Wizard
  main 1   Forest
           Ironroot Treefolk [o24]
Turn 9 · Black Wizard
  main 1   Scathe Zombies
Turn 10 · Green Wizard
  main 1   Forest
           Ironroot Treefolk [o29]
           Llanowar Elves [o31]
  attack   ⚔ Ironroot Treefolk [o24] → B 17
Turn 11 · Black Wizard
  main 1   Lightning Bolt → Ironroot Treefolk [o29]
           Disintegrate X=2 → Ironroot Treefolk [o29] ✕
  attack   ⚔ Scathe Zombies → G 18
Turn 14 · Green Wizard
  main 1   Stream of Life X=7 → G
           G +7 → 25
  attack   ⚔ Ironroot Treefolk → B 10
Turn 18 · Green Wizard
  upkeep   [B] pays 2 → B 5
           [B] uses Greed
           [B] draws 1
  attack   ⚔ Llanowar Elves, Ironroot Treefolk, Llanowar Elves → B 0#
  block    [B] Erg Raiders blocks Ironroot Treefolk
           Giant Growth → Llanowar Elves [o4]
```

Every move list opens with a table of the symbols it uses: `⚔` attacks,
`†` died, `✕` exiled, `→` a target or the life left after damage, `#` the
life that ended the game, `[B]` an action by the player whose turn it is
not. With two Ironroot Treefolk in play, `[o29]` says which one both spells
were aimed at: a card carries its handle only when its name alone would not
say which card is meant, and each line stands under the step it happened in.

## Implementing MPN

1. Read the [implementation guide](mpn-implementation-guide.md), then the
   [specification](mpn-specification.md) and the
   [move list](mpn-move-list.md).
2. Write your own reader, writer and move list in your program's language.
3. Check them against [`mpn-examples/`](mpn-examples/): your move list must
   turn each example record into its `.txt` byte for byte, your reader must
   accept every example (the older `MPN/0.1` and `MPN/0.2` ones too) and refuse every record in
   [`mpn-examples/invalid/`](mpn-examples/invalid/), and your records must
   never carry a hidden card.
4. Tell us: open an issue so your program can be listed under
   [`implementations/`](implementations/).

## Implementations

| Program | Writes | Reads | Move list | Notes |
|---|---|---|---|---|
| [ShandalarGodot](https://github.com/b0realis/ShandalarGodot) | yes | yes | yes | The first implementation; a remake of MicroProse's 1997 Magic: The Gathering. [Its notes](implementations/shandalar-godot.md). |

## Taking part

MPN is meant to be developed together by the programs that use it.

- **Questions, reports from an implementation, proposals**: open an
  [issue](https://github.com/b0realis/MagicPublicNotation-MPN/issues). For a
  change to the format, say what a record could not express (or what a
  reader misreads) and show an example.
- **Changes to the documents** come as pull requests, after the issue that
  discusses them.
- A change that would make an existing reader misread a record needs a new
  format identifier: a new event, field or zone, or a new meaning for an old
  one. Only headers, which every reader may ignore, can be added within a
  version. A reader of a new version reads the older ones too (see
  [§11](mpn-specification.md#11-compatibility-and-extensions)).

## Licence

The specification, the guides and the other documents are licensed under
[Creative Commons Attribution 4.0](LICENSE) (CC BY 4.0): use, adapt and
publish them, crediting this project. The reference code and the example
records are licensed under the [MIT licence](LICENSE-CODE), so any program,
open or closed, may build on them.

Magic: The Gathering is a trademark of Wizards of the Coast. MPN is an
independent community project, not affiliated with or endorsed by Wizards of
the Coast.
