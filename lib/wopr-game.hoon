::  WOPR -- deterministic simultaneous voting. No geography or resources.
::  Full deadlines. Until the deadline a ballot may be changed or withdrawn;
::  the last one standing counts. Ties/no votes: no death.
::  All correct starting angels resurrect before checking for the final two.
::  At two mortals only angels vote; no resurrection during the finale.
::  Lock: in a game of 7+ seats, a round that starts with 4 or fewer alive
::  resurrects nobody; the angels' predictions only break a tie in the vote.
::  No resurrection below the line means the count never climbs back over it.
::  Ballots stay private forever. Only the victim learns their attackers.
/-  *wopr
|%
++  min-seats  4
++  max-seats  20
++  num  numb:enjs:format
++  valid-clock
  |=  clock=@dr
  ^-  ?
  |(=(clock ~d1) =(clock ~d3) =(clock ~d7))
++  seat-list
  |=  g=game
  ^-  (list @ud)
  (sort ~(tap in ~(key by seats.g)) lth)
++  alive
  |=  [g=game w=@ud]
  ^-  ?
  =/  s  (~(get by seats.g) w)
  ?~(s %.n alive.u.s)
++  living
  |=  g=game
  ^-  (list @ud)
  (skim (seat-list g) |=(w=@ud (alive g w)))
++  finale
  |=  g=game
  ^-  ?
  =(2 (lent (living g)))
::  games this big lock at lock-at alive
++  lock-seats  7
++  lock-at  4
++  big
  |=  g=game
  ^-  ?
  (gte ~(wyt by seats.g) lock-seats)
::  no more resurrection: the round started at or below the line
++  locked
  |=  g=game
  ^-  ?
  &((big g) (lte (lent (living g)) lock-at))
::  a tie broken by the angels' calls among the tied: a clear leader or nobody
++  tiebreak
  |=  [calls=(map @ud @ud) tied=(list @ud)]
  ^-  (unit @ud)
  =/  tally=(map @ud @ud)
    %+  roll  ~(val by calls)
    |=  [target=@ud out=(map @ud @ud)]
    ?.  (lien tied |=(w=@ud =(w target)))  out
    (~(put by out) target +((~(gut by out) target 0)))
  =/  high=@ud  (roll ~(val by tally) max)
  =/  lead=(list @ud)
    (murn ~(tap by tally) |=([w=@ud n=@ud] ?.(=(n high) ~ `w)))
  ?:  ?=([@ ~] lead)  `i.lead
  ~
++  over
  |=  g=game
  ^-  ?
  ?=(^ end.g)
++  seat-of
  |=  [g=game who=@p]
  ^-  (unit @ud)
  =/  l  ~(tap by seats.g)
  |-  ^-  (unit @ud)
  ?~  l  ~
  ?:  =(ship.q.i.l who)  `p.i.l
  $(l t.l)
++  eligible
  |=  [g=game w=@ud]
  ^-  ?
  ?&  !(over g)
      (~(has by seats.g) w)
      ?:((finale g) !(alive g w) %.y)
  ==
::  the seat .who files for, if it may file in this conjunction now
++  filer
  |=  [g=game who=@p id=@ud round=@ud now=@da]
  ^-  (each @ud @t)
  ?:  (over g)  [%| 'this operation has ended']
  ?.  &(=(id id.g) =(round round.g))
    [%| 'that vote was for an earlier round']
  ?~  due.g  [%| 'this round is closed']
  ?:  (gte now u.due.g)  [%| 'the deadline has passed']
  =/  w  (seat-of g who)
  ?~  w  [%| 'you are observing this operation']
  ?.  (eligible g u.w)  [%| 'final round: the burned decide']
  [%& u.w]
::  file a ballot, or replace the one on file
++  file
  |=  [g=game who=@p id=@ud round=@ud target=@ud now=@da]
  ^-  (each game @t)
  =/  f  (filer g who id round now)
  ?:  ?=(%| -.f)  [%| p.f]
  ?.  (alive g target)  [%| 'choose an active agent']
  ?:  =(target p.f)  [%| 'you cannot target yourself']
  [%& g(orders (~(put by orders.g) p.f target))]
::  take a ballot back: until the deadline, nothing is final
++  withdraw
  |=  [g=game who=@p id=@ud round=@ud now=@da]
  ^-  (each game @t)
  =/  f  (filer g who id round now)
  ?:  ?=(%| -.f)  [%| p.f]
  [%& g(orders (~(del by orders.g) p.f))]
++  setup
  |=  [id=@ud people=(list [ship=@p name=@t]) clock=@dr now=@da]
  ^-  game
  ?>  &((valid-clock clock) (gte (lent people) min-seats) (lte (lent people) max-seats))
  =/  seats=(map @ud seat)
    =/  n=@ud  1
    =|  out=(map @ud seat)
    |-  ^-  (map @ud seat)
    ?~  people  out
    $(people t.people, n +(n), out (~(put by out) n [ship.i.people name.i.people %.y ~ ~]))
  [id 1 clock now `(add now clock) seats ~ ~ ~ ~]
++  practice-setup
  |=  [id=@ud who=@p name=@t bots=@ud now=@da]
  ^-  game
  ?>  &((gte bots 3) (lte bots 19))
  ::  Internal numeric identities are never contacted. The practice view
  ::  removes bot ship names; only the console owner is a real participant.
  =/  ships=(list @ud)  (scag bots (skip (gulf 0 255) |=(n=@ud =(n who))))
  =/  names=(list @t)
    ~['ALPHA' 'BETA' 'GAMMA' 'DELTA' 'EPSILON' 'ZETA' 'ETA' 'THETA' 'IOTA' 'KAPPA' 'LAMBDA' 'MU' 'NU' 'XI' 'OMICRON' 'PI' 'RHO' 'SIGMA' 'TAU']
  =/  people=(list [ship=@p name=@t])
    :-  [who name]
    =|  out=(list [ship=@p name=@t])
    |-  ^-  (list [ship=@p name=@t])
    ?~  ships  (flop out)
    ?>  ?=(^ names)
    $(ships t.ships, names t.names, out [[`@p`i.ships (cat 3 'DUMMY ' i.names)] out])
  (setup id people ~d1 now)
++  practice-orders
  |=  [g=game eny=@]
  ^-  game
  ::  Bots make their decisions without looking at the human ballot.
  =/  rng  ~(. og eny)
  =/  ws=(list @ud)  (skip (seat-list g) |=(w=@ud =(w 1)))
  |-  ^-  game
  ?~  ws  g
  =/  w=@ud  i.ws
  ?.  (eligible g w)  $(ws t.ws)
  =/  targets=(list @ud)  (skip (living g) |=(n=@ud =(n w)))
  ?~  targets  $(ws t.ws)
  =^  n  rng  (rads:rng (lent targets))
  $(ws t.ws, g g(orders (~(put by orders.g) w (snag n `(list @ud)`targets))))
++  resolve
  |=  [g=game now=@da]
  ^-  game
  ?:  (over g)  g
  =/  final=?  (finale g)
  =/  lock=?  (locked g)
  =/  ballots=(map @ud @ud)
    %-  malt
    %+  skim  ~(tap by orders.g)
    |=  [w=@ud target=@ud]
    &((eligible g w) (alive g target) ?:(final %.y (alive g w)))
  =/  predictions=(map @ud @ud)
    ?:  final  ~
    %-  malt
    (skip ~(tap by orders.g) |=([w=@ud target=@ud] (alive g w)))
  =/  tally=(map @ud @ud)
    %+  roll  ~(val by ballots)
    |=  [target=@ud out=(map @ud @ud)]
    (~(put by out) target +((~(gut by out) target 0)))
  =/  high=@ud  (roll ~(val by tally) max)
  =/  top=(list @ud)
    (murn ~(tap by tally) |=([w=@ud n=@ud] ?.(=(n high) ~ `w)))
  =/  killed=(unit @ud)
    ?:  ?=([@ ~] top)  `i.top
    ?.  &(lock !final ?=([@ @ *] top))  ~
    (tiebreak predictions top)
  =/  back=(list @ud)
    ?:  lock  ~
    ?~  killed  ~
    (murn ~(tap by predictions) |=([w=@ud target=@ud] ?.(=(target u.killed) ~ `w)))
  =/  seats=(map @ud seat)
    %-  ~(urn by seats.g)
    |=  [w=@ud s=seat]
    ?:  =(`w killed)  s(alive %.n, fell [round.g fell.s])
    ?:  ?=(^ (find ~[w] back))  s(alive %.y, back [round.g back.s])
    s
  =/  log=conjunction
    [round.g final now killed back ballots predictions (gth (lent top) 1)]
  =.  g  g(seats seats, orders ~, logs [log logs.g])
  ?:  &(final ?=(^ killed))
    =/  survivors  (living g)
    ?>  ?=([@ ~] survivors)
    g(end `[%win i.survivors], ended `now, due ~)
  g(round +(round.g), due `(add now clock.g))
++  view
  |=  [g=game viewer=(unit @ud)]
  ^-  json
  =/  me=@ud  (fall viewer 0)
  =/  seats=json
    :-  %a
    %+  turn  (seat-list g)
    |=  w=@ud
    ^-  json
    =/  s=seat  (~(got by seats.g) w)
    %-  pairs:enjs:format
    :~  ['n' (num w)]
        ['ship' s+(scot %p ship.s)]
        ['point' s+(scot %ud ship.s)]
        ['name' s+name.s]
        ['alive' b+alive.s]
        ['sealed' b+(~(has by orders.g) w)]
        ['fell' a+(turn fell.s num)]
        ['back' a+(turn back.s num)]
    ==
  ::  walk the alive count back from now: was each conjunction locked,
  ::  did it start the lock, and how many were left alive after it
  =/  marked=(list [l=conjunction was=? now=? left=@ud])
    =<  p
    %^  spin  logs.g  (lent (living g))
    |=  [l=conjunction m=@ud]
    =/  up=@ud  (add m ?~(killed.l 0 1))
    =/  n=@ud  ?:((gth (lent back.l) up) 0 (sub up (lent back.l)))
    =/  was=?  &((big g) (lte n lock-at))
    :_  n
    [l was &((big g) !was !final.l (lte m lock-at)) m]
  =/  logs=json
    :-  %a
    %+  turn  marked
    |=  [l=conjunction was=? now=? left=@ud]
    ^-  json
    =/  attackers=(unit (list @ud))
      ?.  &(!=(0 me) =(`me killed.l))  ~
      `(murn ~(tap by ballots.l) |=([w=@ud target=@ud] ?.(=(target me) ~ `w)))
    =/  vote  (~(get by ballots.l) me)
    =/  guess  (~(get by predictions.l) me)
    %-  pairs:enjs:format
    :~  ['round' (num round.l)]
        ['final' b+final.l]
        ['at' (time:enjs:format at.l)]
        ['killed' ?~(killed.l ~ (num u.killed.l))]
        ['back' a+(turn back.l num)]
        ['tied' b+tied.l]
        ['locked' b+was]
        ['lock' b+now]
        ['left' (num left)]
        ['attackers' ?~(attackers ~ a+(turn u.attackers num))]
        ['vote' ?~(vote ~ (num u.vote))]
        ['guess' ?~(guess ~ (num u.guess))]
    ==
  =/  mine  (~(get by orders.g) me)
  %-  pairs:enjs:format
  :~  ['id' (num id.g)]
      ['round' (num round.g)]
      ['clock' (num (div clock.g ~s1))]
      ['started' (time:enjs:format started.g)]
      ['due' ?~(due.g ~ (time:enjs:format u.due.g))]
      ['phase' s+?:((finale g) 'final' 'conjunction')]
      ['you' ?~(viewer ~ (num u.viewer))]
      ['eligible' b+(eligible g me)]
      ['locked' b+(locked g)]
      ['lockAt' ?:((big g) (num lock-at) ~)]
      ['seats' seats]
      ['mine' ?~(mine ~ (num u.mine))]
      ['logs' logs]
      :-  'end'
      ?~  end.g  ~
      %-  pairs:enjs:format
      :~  ['how' s+`@t`-.u.end.g]
          ['who' ?:(?=(%win -.u.end.g) (num who.u.end.g) ~)]
      ==
      ['ended' ?~(ended.g ~ (time:enjs:format u.ended.g))]
  ==
--
