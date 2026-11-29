# WOPR

**War Operation Plan Response · Covert Network Control.** A slow social game
for Urbit, played from a Cold War console. 4 to 20 agents. Trust no one.

## How it plays

- Each **round** lasts 1 day, 3 days or 1 week, chosen by the host.
- Every **ACTIVE** agent votes to burn another agent: dial their agent number
  (their Urbit point number) on the keypad and press ENTER. CLEAR takes the
  vote back; you can change it any time before the round closes.
- When the round closes, the agent with the most votes is **BURNED**. A tie,
  or no votes, burns nobody.
- Burned agents don't leave. They call who will be burned next. Every burned
  agent who calls it right is **reactivated**.
- At two active agents, only the burned vote. The last agent standing wins.
- Votes stay secret, even after the game. Only the burned agent learns who
  signed their burn notice.

Players talk on the console's message board. Deals, lies and betrayal are the
game.

## Using the console

The keys under the screen do everything; the lit key is the one you most
likely want next. Anything a key does can also be typed as `/` and its name
(`/NEW OP`, `/RECAP`, `/HELP` …).

- **Host a game:** press NEW OP. Your room opens and the cursor waits for ship
  names; type one, press ENTER, repeat, then DONE. The list shows who JOINED,
  who is INVITED, who DECLINED, and who has NO WOPR. Press START once four
  agents are in, then choose the round length.
- **Join a game:** an invitation lights the INVITE lamp, sends a Landscape
  notification and puts ACCEPT on the first key. Or press FIND and type a ship
  name to see if that ship has a room open, then JOIN.
- **During a game:** dial, ENTER to lock, CLEAR to change. The host can close a
  round early (RESOLVE) or end the operation (END OP).
- **TRAIN** plays against dummy agents on your own ship, with rounds that
  advance when you press NEXT.

All times are Zulu (UTC); hover over a clock for your own time zone.

## Install

```
|install ~nolset %wopr
```

## Desk

- `app/wopr.hoon` — the agent: rooms, invitations, the message board, the daily
  clock, and per-player views (secrets never leave the host).
- `lib/wopr-game.hoon` — the rules: ballots, resolution, training bots.
- `lib/wopr/index.html` — the whole console, one self-contained page.
- `sur/wopr.hoon`, `sur/wopr-v1.hoon` — types (v1 is kept for upgrading old
  saved state).

The host's ship holds the game and could read the secret votes from its dojo:
WOPR is a game among friends, run by one of them.

## License

MIT. See [LICENSE](LICENSE).
