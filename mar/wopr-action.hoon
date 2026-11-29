/-  wopr
|_  act=action:wopr
++  grab
  |%
  ++  noun  action:wopr
  ++  json
    |=  jon=^json
    ^-  action:wopr
    =,  dejs:format
    %.  jon
    %-  of
    :~  [%open ul]
        [%close ul]
        [%follow (ot ~[host+(se %p)])]
        [%forget (ot ~[host+(se %p)])]
        [%join (ot ~[host+(se %p)])]
        [%leave (ot ~[host+(se %p)])]
        [%ballot (ot ~[host+(se %p) id+ni round+ni target+ni])]
        [%withdraw (ot ~[host+(se %p) id+ni round+ni])]
        [%say (ot ~[host+(se %p) text+so])]
        [%invite (ot ~[who+(se %p)])]
        [%dismiss (ot ~[host+(se %p)])]
        [%start (ot ~[clock+(cu |=(n=@ud `@dr`(mul ~s1 n)) ni)])]
        [%practice (ot ~[bots+ni])]
        [%practice-ballot (ot ~[id+ni round+ni target+ni])]
        [%practice-withdraw (ot ~[id+ni round+ni])]
        [%practice-next (ot ~[id+ni round+ni])]
        [%advance (ot ~[id+ni round+ni])]
        [%abort (ot ~[id+ni])]
        [%drop (ot ~[who+(se %p)])]
        [%rename (ot ~[name+so])]
    ==
  --
++  grow
  |%
  ++  noun  act
  --
++  grad  %noun
--
