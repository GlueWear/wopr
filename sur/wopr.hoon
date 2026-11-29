::  WOPR 0.4 -- mortals cast kill votes; angels predict to resurrect.
::  A vote can be changed or withdrawn until the conjunction's deadline.
|%
+$  seat
  $:  ship=@p
      name=@t
      alive=?
      fell=(list @ud)
      back=(list @ud)
  ==
+$  conjunction
  $:  round=@ud
      final=?
      at=@da
      killed=(unit @ud)
      back=(list @ud)
      ballots=(map @ud @ud)
      predictions=(map @ud @ud)
      tied=?
  ==
+$  ending
  $%  [%win who=@ud]
      [%abort ~]
  ==
+$  game
  $:  id=@ud
      round=@ud
      clock=@dr
      started=@da
      due=(unit @da)
      seats=(map @ud seat)
      orders=(map @ud @ud)
      logs=(list conjunction)
      end=(unit ending)
      ended=(unit @da)
  ==
::  a line on the players' message board
+$  post  [who=@p at=@da text=@t]
+$  room
  $:  open=?
      roster=(list @p)
      names=(map @p @t)
      game=(unit game)
      count=@ud
      chat=(list post)                   ::  newest first; players only
      invited=(map @p ?(%sent %declined %absent))  ::  answers so far
  ==
+$  action
  $%  [%open ~]
      [%close ~]
      [%follow host=@p]
      [%forget host=@p]
      [%join host=@p]
      [%leave host=@p]
      [%ballot host=@p id=@ud round=@ud target=@ud]
      [%withdraw host=@p id=@ud round=@ud]
      [%say host=@p text=@t]
      [%invite who=@p]
      [%dismiss host=@p]
      [%start clock=@dr]
      [%practice bots=@ud]
      [%practice-ballot id=@ud round=@ud target=@ud]
      [%practice-withdraw id=@ud round=@ud]
      [%practice-next id=@ud round=@ud]
      [%advance id=@ud round=@ud]
      [%abort id=@ud]
      [%drop who=@p]
      [%rename name=@t]
  ==
::  Ships still on 0.3 refuse the new kinds (%withdraw, %say, %invite, %decline);
::  the old kinds are unchanged, so mixed rooms keep working.
+$  msg
  $%  [%join name=@t]
      [%leave ~]
      [%ballot id=@ud round=@ud target=@ud]
      [%withdraw id=@ud round=@ud]
      [%say text=@t]
      [%invite name=@t]
      [%decline ~]
      [%name name=@t]
      [%refuse why=@t]
  ==
--
