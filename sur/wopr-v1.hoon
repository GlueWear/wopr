::  sur/wopr -- WOPR: 4 to 20 nations, one shot a day.
::
::  Seats are numbered from 1.  A seat without a ship is a computer player.
::  A seat with no cities left is an angel: it still shoots, but cannot win
::  until a living nation gives it a city back.
::
|%
+$  order
  $:  shot=(unit @ud)                    ::  the seat to shoot today
      gifts=(list [to=@ud n=@ud])        ::  cities handed over today
  ==
+$  seat
  $:  ship=(unit @p)                     ::  ~ for a computer player
      name=@t
      cities=@ud                         ::  0: an angel
      landed=@ud                         ::  hits landed this game
      missed=@ud                         ::  days in a row without orders
      fell=(list @ud)                    ::  days it lost its last city
  ==
+$  hit   [by=@ud at=@ud took=?]         ::  took: captured; otherwise burned
+$  gift  [by=@ud to=@ud n=@ud]
+$  daylog
  $:  day=@ud
      shots=(list [by=@ud at=@ud])       ::  every shot fired, landed or not
      hits=(list hit)                    ::  shots that cost a city
      gifts=(list gift)
      after=(list @ud)                   ::  cities per seat, in seat order
      fell=(list @ud)                    ::  became angels
      back=(list @ud)                    ::  angels given life again
  ==
+$  ending
  $%  [%win who=@ud]
      [%extinction ~]                    ::  everyone left fell on one day
      [%draw ~]                          ::  quiet for three days, tied at the top
      [%abort ~]                         ::  ended by the host
  ==
+$  game
  $:  id=@ud
      day=@ud
      clock=@dr                          ::  ~s0: the host advances by hand
      started=@da
      due=(unit @da)
      start=@ud                          ::  cities each nation began with
      seats=(map @ud seat)
      orders=(map @ud order)             ::  filed today, by seat
      logs=(list daylog)                 ::  newest first
      quiet=@ud                          ::  days in a row no city moved
      end=(unit ending)
      ended=(unit @da)
  ==
+$  room
  $:  next=(list @p)                     ::  signed up for the next game
      names=(map @p @t)                  ::  names ships gave themselves
      game=(unit game)                   ::  the current or the last game
      count=@ud                          ::  games started here
  ==
::
::  action: from our own page
::
+$  action
  $%  [%follow host=@p]
      [%forget host=@p]
      [%sign host=@p]
      [%unsign host=@p]
      [%orders host=@p id=@ud day=@ud =order]
      [%start bots=@ud clock=@dr]
      [%advance ~]
      [%abort ~]
      [%drop who=@p]
      [%rename name=@t]
  ==
::
::  msg: ship to ship
::
+$  msg
  $%  [%sign name=@t]
      [%unsign ~]
      [%orders id=@ud day=@ud =order]
      [%name name=@t]
      [%refuse why=@t]
  ==
--
