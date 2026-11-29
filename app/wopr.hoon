::  WOPR -- one console, one ballot. The host holds canonical secret state.
::  Ship-specific views are the sole outward game representation. The host
::  operator can inspect secrets in the dojo; this is a game among friends.
/-  *wopr, w1=wopr-v1
/+  default-agent, dbug, server, wg=wopr-game
|%
+$  state-1
  $:  %1
      room=room:w1
      follows=(set @p)
      mirror=(map @p json)
      me=@t
  ==
::  the room before the message board (0.2, 0.3)
+$  room-3
  $:  open=?
      roster=(list @p)
      names=(map @p @t)
      game=(unit game)
      count=@ud
  ==
+$  state-2
  $:  %2
      room=room-3
      follows=(set @p)
      mirror=(map @p json)
      me=@t
      legacy=(unit vase)                 ::  original v1 snapshot, retained
  ==
+$  state-3
  $:  %3
      room=room-3
      follows=(set @p)
      mirror=(map @p json)
      me=@t
      legacy=(unit vase)
      practice=(unit game)               ::  private, manual test circuit
  ==
::  the room before invitations were tracked (0.4 test builds)
+$  room-4
  $:  open=?
      roster=(list @p)
      names=(map @p @t)
      game=(unit game)
      count=@ud
      chat=(list post)
  ==
+$  state-4
  $:  %4
      room=room-4
      follows=(set @p)
      mirror=(map @p json)
      me=@t
      legacy=(unit vase)
      practice=(unit game)
      invites=(map @p [at=@da name=@t])  ::  rooms that invited us
  ==
+$  state-5
  $:  %5
      =room
      follows=(set @p)
      mirror=(map @p json)
      me=@t
      legacy=(unit vase)
      practice=(unit game)
      invites=(map @p [at=@da name=@t])
  ==
+$  card  card:agent:gall
++  grow-room
  |=  r=room-3
  ^-  room
  [open.r roster.r names.r game.r count.r ~ ~]
++  grow-room-4
  |=  r=room-4
  ^-  room
  [open.r roster.r names.r game.r count.r chat.r ~]
++  upgrade
  |=  old=vase
  ^-  state-5
  =/  current  (mole |.(!<(state-5 old)))
  ?^  current  u.current
  =/  four  (mole |.(!<(state-4 old)))
  ?^  four
    =*  o  u.four
    [%5 (grow-room-4 room.o) follows.o mirror.o me.o legacy.o practice.o invites.o]
  =/  three  (mole |.(!<(state-3 old)))
  ?^  three
    =*  o  u.three
    [%5 (grow-room room.o) follows.o mirror.o me.o legacy.o practice.o ~]
  =/  prev  (mole |.(!<(state-2 old)))
  ?^  prev
    =*  o  u.prev
    [%5 (grow-room room.o) follows.o mirror.o me.o legacy.o ~ ~]
  ::  Only the known v1 schema upgrades. Unknown state crashes safely.
  =/  v1  !<(state-1 old)
  :*  %5
      [%.y (scag max-seats:wg next.room.v1) names.room.v1 ~ count.room.v1 ~ ~]
      follows.v1  ~  me.v1  `old  ~  ~
  ==
::
::  Landscape notifications: a poke to our own %hark. These molds are
::  copies of the parts of hark's action-1 we send; tested to nest.
+$  hark-rope  [gop=(unit [ship term]) can=(unit [term [ship term]]) des=desk ted=path]
+$  hark-content  $@(@t $%([%ship p=ship] [%emph p=cord]))
+$  hark-yarn
  $:  %new-yarn
      all=?
      desk=?
      rop=hark-rope
      con=(list hark-content)
      wer=path
      but=(unit [title=cord handler=path])
  ==
++  hark-invite
  |=  [=bowl:gall host=@p name=@t]
  ^-  card
  =/  text=@t
    ?:  =('' name)  ' invited you into a WOPR network. Open WOPR to join.'
    (rap 3 ~[' (' name ') invited you into a WOPR network. Open WOPR to join.'])
  =/  yarn=hark-yarn
    [%new-yarn & & [~ ~ q.byk.bowl /invite/(scot %p host)] ~[[%ship host] text] /apps/wopr ~]
  [%pass /hark %agent [our.bowl %hark] %poke %hark-action-1 !>(yarn)]
::
++  max-chat  100                        ::  board lines kept
++  max-say  600                         ::  bytes; the page keeps lines shorter
++  max-invites  50
++  player
  |=  [r=room who=@p]
  ^-  ?
  ?|  ?=(^ (find ~[who] roster.r))
      ?~(game.r | ?=(^ (seat-of:wg u.game.r who)))
  ==
++  say
  |=  [r=room who=@p text=@t now=@da]
  ^-  (each room @t)
  ?.  (player r who)  [%| 'only players can post to this board']
  ?:  =('' text)  [%| 'nothing to send']
  ?:  (gth (met 3 text) max-say)  [%| 'that message is too long']
  ?:  (lien (rip 3 text) |=(c=@ (lth c 32)))  [%| 'a message is one line of text']
  [%& r(chat (scag max-chat `(list post)`[[who now text] chat.r]))]
++  invites-json
  |=  i=(map @p [at=@da name=@t])
  ^-  json
  :-  %a
  %+  turn  ~(tap by i)
  |=  [h=@p at=@da name=@t]
  %-  pairs:enjs:format
  :~  ['host' s+(scot %p h)]
      ['at' (time:enjs:format at)]
      ['name' s+name]
  ==
::  Noltbook requires media:true to grant allow-same-origin to the frame.
::  No camera or microphone APIs are used.
++  manifest
  ^-  @t
  '{"noltbookVersion":"365K","version":"0.4.0","title":"WOPR","summary":"Covert network control. Vote to burn; burned agents call the next burn. Play with ships or train against dummy agents.","permissions":["media"],"launch":{"href":"/apps/wopr","target":"embedded","width":1260,"height":900,"media":true},"artifact":{"label":"WOPR","href":"/apps/wopr","width":1000,"height":800,"media":true},"actions":[{"id":"open","kind":"open","label":"Open WOPR","description":"Open a war room or train against dummy agents.","href":"/apps/wopr","target":"embedded","width":1260,"height":900,"media":true}]}'
++  practice-view
  |=  g=game
  ^-  json
  =/  j  (view:wg g `1)
  ?>  ?=(%o -.j)
  =/  seats
    :-  %a
    %+  turn  (seat-list:wg g)
    |=  w=@ud
    ^-  json
    =/  s=seat  (~(got by seats.g) w)
    %-  pairs:enjs:format
    :~  ['n' (numb:enjs:format w)]
        ['ship' ?:(=(w 1) s+(scot %p ship.s) ~)]
        ['point' s+(scot %ud ship.s)]
        ['name' s+name.s]
        ['bot' b+!=(w 1)]
        ['alive' b+alive.s]
        ['sealed' b+(~(has by orders.g) w)]
        ['fell' a+(turn fell.s numb:enjs:format)]
        ['back' a+(turn back.s numb:enjs:format)]
    ==
  =.  p.j  (~(put by p.j) 'seats' seats)
  =.  p.j  (~(put by p.j) 'test' b+%.y)
  =.  p.j  (~(put by p.j) 'due' ~)
  j
++  practice-fact
  |=  g=(unit game)
  ^-  card
  (ui (frond:enjs:format 'practice' ?~(g ~ (practice-view u.g))))
++  main
  |=  who=@p
  ^-  @t
  (crip (slag 1 (scow %p who)))
++  live
  |=  r=room
  ^-  (unit game)
  ?~  game.r  ~
  ?:  (over:wg u.game.r)  ~
  game.r
++  room-json
  |=  [our=@p r=room viewer=@p]
  ^-  json
  %-  pairs:enjs:format
  :~  ['host' s+(scot %p our)]
      ['gid' s+(main our)]
      ['open' b+open.r]
      ['roster' a+(turn roster.r |=(p=@p `json`s+(scot %p p)))]
      :-  'points'
      %-  pairs:enjs:format
      (turn roster.r |=(p=@p [(scot %p p) `json`s+(scot %ud p)]))
      :-  'names'
      %-  pairs:enjs:format
      (turn ~(tap by names.r) |=([p=@p t=@t] [(scot %p p) `json`s+t]))
      ['count' (numb:enjs:format count.r)]
      :-  'game'
      ?~  game.r  ~
      (view:wg u.game.r (seat-of:wg u.game.r viewer))
      ::  the board goes only to players, oldest line first
      :-  'chat'
      ?.  (player r viewer)  ~
      :-  %a
      %+  turn  (flop chat.r)
      |=  p=post
      %-  pairs:enjs:format
      :~  ['who' s+(scot %p who.p)]
          ['at' (time:enjs:format at.p)]
          ['text' s+text.p]
      ==
      ::  who has been asked, and how they answered
      :-  'invited'
      :-  %a
      %+  turn  ~(tap by invited.r)
      |=  [p=@p s=?(%sent %declined %absent)]
      (pairs:enjs:format ~[['ship' s+(scot %p p)] ['status' s+`@t`s]])
  ==
++  ui
  |=  jon=json
  ^-  card
  [%give %fact ~[/ui] %json !>(jon)]
++  note
  |=  [host=@p text=@t]
  ^-  card
  (ui (frond:enjs:format 'note' (pairs:enjs:format ~[['host' s+(scot %p host)] ['text' s+text]])))
++  invites-fact
  |=  i=(map @p [at=@da name=@t])
  ^-  card
  (ui (frond:enjs:format 'invites' (invites-json i)))
++  viewers
  |=  =bowl:gall
  ^-  (list @p)
  %~  tap  in
  %-  ~(gas in *(set @p))
  %+  murn  ~(val by sup.bowl)
  |=  [who=@p =path]
  ^-  (unit @p)
  ?.  ?=([%view @ ~] path)  ~
  (slaw %p i.t.path)
++  publish
  |=  [=bowl:gall r=room]
  ^-  (list card)
  :-  (ui (frond:enjs:format 'room' (room-json our.bowl r our.bowl)))
  %+  turn  (viewers bowl)
  |=  who=@p
  ^-  card
  [%give %fact ~[/view/(scot %p who)] %json !>((room-json our.bowl r who))]
++  tick-card
  |=  g=game
  ^-  (list card)
  ?~  due.g  ~
  ~[[%pass /tick/(scot %ud id.g)/(scot %ud round.g) %arvo %b %wait u.due.g]]
++  send
  |=  [who=@p =msg]
  ^-  card
  [%pass [%msg -.msg ~] %agent [who %wopr] %poke %wopr-msg !>(msg)]
++  follow-wire
  |=  host=@p
  ^-  wire
  /follow/(scot %p host)
++  follow
  |=  [=bowl:gall host=@p]
  ^-  (list card)
  ?:  =(host our.bowl)  ~
  ?:  (~(has by wex.bowl) [(follow-wire host) host %wopr])  ~
  ~[[%pass (follow-wire host) %agent [host %wopr] %watch /view/(scot %p our.bowl)]]
++  join-room
  |=  [r=room who=@p]
  ^-  (each room @t)
  ?.  open.r  [%| 'this room is not accepting players']
  ?^  (live r)  [%| 'no new agents until this operation ends']
  ?^  (find ~[who] roster.r)  [%& r]
  ?:  (gte (lent roster.r) max-seats:wg)  [%| 'the room has 20 players']
  [%& r(roster (snoc roster.r who))]
++  leave-room
  |=  [r=room who=@p]
  ^-  room
  ?^  (live r)  r
  r(roster (skip roster.r |=(p=@p =(p who))))
++  file-ballot
  |=  [r=room who=@p id=@ud round=@ud target=@ud now=@da]
  ^-  (each room @t)
  =/  g  (live r)
  ?~  g  [%| 'no operation is running here']
  =/  res  (file:wg u.g who id round target now)
  ?:  ?=(%| -.res)  [%| p.res]
  [%& r(game `p.res)]
++  withdraw-ballot
  |=  [r=room who=@p id=@ud round=@ud now=@da]
  ^-  (each room @t)
  =/  g  (live r)
  ?~  g  [%| 'no operation is running here']
  =/  res  (withdraw:wg u.g who id round now)
  ?:  ?=(%| -.res)  [%| p.res]
  [%& r(game `p.res)]
::  at most 40 bytes, never cutting a character in two
++  tidy
  |=  t=@t
  ^-  @t
  ?:  (lte (met 3 t) 40)  t
  =/  n=@ud  40
  |-  ^-  @t
  ?:  =(0 n)  ''
  ?:  =(128 (dis 192 (cut 3 [n 1] t)))  $(n (dec n))
  (end [3 n] t)
++  renamed
  |=  [r=room who=@p name=@t]
  ^-  room
  =.  names.r
    ?:  =('' name)  (~(del by names.r) who)
    (~(put by names.r) who name)
  ?~  game.r  r
  =/  g=game  u.game.r
  =/  w  (seat-of:wg g who)
  ?~  w  r
  =/  s=seat  (~(got by seats.g) u.w)
  r(game `g(seats (~(put by seats.g) u.w s(name name))))
--
%-  agent:dbug
=|  state-5
=*  state  -
^-  agent:gall
|_  =bowl:gall
+*  this  .
    def   ~(. (default-agent this %|) bowl)
++  on-init
  ^-  (quip card _this)
  [~[[%pass /eyre-bind %arvo %e %connect [~ /apps/wopr] %wopr]] this(room [%.n ~ ~ ~ 0 ~ ~])]
++  on-save  !>(state)
++  on-load
  |=  old=vase
  ^-  (quip card _this)
  =.  state  (upgrade old)
  =/  g  (live room)
  :_  this
  %+  weld  ~[[%pass /eyre-bind %arvo %e %connect [~ /apps/wopr] %wopr]]
  (weld ?~(g ~ (tick-card u.g)) [(practice-fact practice) (publish bowl room)])
++  on-poke
  |=  [=mark =vase]
  ^-  (quip card _this)
  ?+    mark  (on-poke:def mark vase)
      %wopr-action
    ?>  =(src.bowl our.bowl)
    =/  act  !<(action vase)
    ?-    -.act
        %open
      ?^  (live room)  [~[(note our.bowl 'an operation is already running')] this]
      ::  a new roster starts with a clean board
      =?  chat.room  !open.room  ~
      =?  invited.room  !open.room  ~
      =?  roster.room  !open.room  ~
      =.  room  room(open %.y)
      =/  res  (join-room room our.bowl)
      ?:  ?=(%| -.res)  [~[(note our.bowl p.res)] this]
      [(publish bowl p.res) this(room p.res)]
        %close
      ?^  (live room)  [~[(note our.bowl 'abort the running operation before closing the room')] this]
      =.  room  room(open %.n, roster ~, invited ~)
      [(publish bowl room) this]
        %follow
      ?:  =(host.act our.bowl)
        [~[(ui (frond:enjs:format 'room' (room-json our.bowl room our.bowl)))] this]
      =/  m  (~(get by mirror) host.act)
      :_  this(follows (~(put in follows) host.act))
      (weld (follow bowl host.act) ?~(m ~ ~[(ui (frond:enjs:format 'room' u.m))]))
        %forget
      ?:  =(host.act our.bowl)  `this
      :_  this(follows (~(del in follows) host.act), mirror (~(del by mirror) host.act))
      :~  [%pass (follow-wire host.act) %agent [host.act %wopr] %leave ~]
          (ui (frond:enjs:format 'gone' s+(scot %p host.act)))
      ==
        %join
      ::  joining answers any invitation from that room
      =/  had=?  (~(has by invites) host.act)
      =.  invites  (~(del by invites) host.act)
      =/  told=(list card)  ?.(had ~ ~[(invites-fact invites)])
      ?.  =(host.act our.bowl)
        :_  this(follows (~(put in follows) host.act))
        :(weld told (follow bowl host.act) ~[(send host.act [%join me])])
      =/  res  (join-room room our.bowl)
      ?:  ?=(%| -.res)  [~[(note our.bowl p.res)] this]
      [(weld told (publish bowl p.res)) this(room p.res)]
        %leave
      ?.  =(host.act our.bowl)  [~[(send host.act [%leave ~])] this]
      =.  room  (leave-room room our.bowl)
      [(publish bowl room) this]
        %ballot
      ?.  =(host.act our.bowl)
        [~[(send host.act [%ballot id.act round.act target.act])] this]
      =/  res  (file-ballot room our.bowl id.act round.act target.act now.bowl)
      ?:  ?=(%| -.res)  [~[(note our.bowl p.res)] this]
      [(publish bowl p.res) this(room p.res)]
        %withdraw
      ?.  =(host.act our.bowl)
        [~[(send host.act [%withdraw id.act round.act])] this]
      =/  res  (withdraw-ballot room our.bowl id.act round.act now.bowl)
      ?:  ?=(%| -.res)  [~[(note our.bowl p.res)] this]
      [(publish bowl p.res) this(room p.res)]
        %say
      ?.  =(host.act our.bowl)
        [~[(send host.act [%say text.act])] this]
      =/  res  (say room our.bowl text.act now.bowl)
      ?:  ?=(%| -.res)  [~[(note our.bowl p.res)] this]
      [(publish bowl p.res) this(room p.res)]
        %invite
      ::  inviting opens our room, if a game isn't running
      ?:  =(who.act our.bowl)  [~[(note our.bowl 'that is your own ship')] this]
      ?^  (live room)  [~[(note our.bowl 'no new agents until this operation ends')] this]
      ?^  (find ~[who.act] roster.room)  [~[(note our.bowl 'that ship is already in your room')] this]
      =?  chat.room  !open.room  ~
      =?  invited.room  !open.room  ~
      =?  roster.room  !open.room  ~
      =/  res  (join-room room(open %.y) our.bowl)
      ?:  ?=(%| -.res)  [~[(note our.bowl p.res)] this]
      ?:  (gte (lent roster.p.res) max-seats:wg)
        [~[(note our.bowl 'the room has 20 players')] this]
      ::  (no =room annotation here: inside the agent, room is our state)
      =/  r  p.res(invited (~(put by invited.p.res) who.act %sent))
      :_  this(room r)
      :-  [%pass /invite/(scot %p who.act) %agent [who.act %wopr] %poke %wopr-msg !>(`msg`[%invite me])]
      (publish bowl r)
        %dismiss
      ::  declining tells the host
      =.  invites  (~(del by invites) host.act)
      [~[(invites-fact invites) (send host.act [%decline ~])] this]
        %start
      ?^  (live room)  [~[(note our.bowl 'an operation is already running')] this]
      ?.  open.room  [~[(note our.bowl 'open your room first')] this]
      ?.  (valid-clock:wg clock.act)  [~[(note our.bowl 'choose a 1 day, 3 day or 1 week clock')] this]
      ?:  (lth (lent roster.room) min-seats:wg)
        [~[(note our.bowl 'at least 4 ships must join before starting')] this]
      =/  people=(list [@p @t])
        (turn roster.room |=(p=@p [p (~(gut by names.room) p '')]))
      =/  g  (setup:wg +(count.room) people clock.act now.bowl)
      =.  room  room(open %.n, count +(count.room), game `g, invited ~)
      [(weld (tick-card g) (publish bowl room)) this]
        %practice
      ?:  |((lth bots.act 3) (gth bots.act 19))
        [~[(note our.bowl 'choose 3 to 19 bots')] this]
      =/  id=@ud  ?~(practice 1 +(id.u.practice))
      =/  g  (practice-setup:wg id our.bowl me bots.act now.bowl)
      [~[(practice-fact `g)] this(practice `g)]
        %practice-ballot
      ?~  practice  `this
      ::  Practice has no running clock. Keep the normal validator and use
      ::  a time inside the original conjunction's open window.
      =/  g=game  u.practice
      =/  res  (file:wg g our.bowl id.act round.act target.act started.g)
      ?:  ?=(%| -.res)  [~[(note our.bowl p.res)] this]
      [~[(practice-fact `p.res)] this(practice `p.res)]
        %practice-withdraw
      ?~  practice  `this
      =/  g=game  u.practice
      =/  res  (withdraw:wg g our.bowl id.act round.act started.g)
      ?:  ?=(%| -.res)  [~[(note our.bowl p.res)] this]
      [~[(practice-fact `p.res)] this(practice `p.res)]
        %practice-next
      ?~  practice  `this
      =/  g=game  u.practice
      ?.  &(=(id.act id.g) =(round.act round.g))  `this
      =/  ng  (resolve:wg (practice-orders:wg g eny.bowl) now.bowl)
      [~[(practice-fact `ng)] this(practice `ng)]
        %advance
      =/  g  (live room)
      ?~  g  `this
      ?.  &(=(id.act id.u.g) =(round.act round.u.g))  `this
      =/  ng  (resolve:wg u.g now.bowl)
      =.  game.room  `ng
      [(weld (tick-card ng) (publish bowl room)) this]
        %abort
      =/  g  (live room)
      ?~  g  `this
      ?.  =(id.act id.u.g)  `this
      =.  game.room  `u.g(end `[%abort ~], ended `now.bowl, due ~)
      [(publish bowl room) this]
        %drop
      =.  room  (leave-room room who.act)
      [(publish bowl room) this]
        %rename
      =/  name=@t  (tidy name.act)
      =.  me  name
      =.  room  (renamed room our.bowl name)
      :_  this
      (weld (publish bowl room) (turn ~(tap in follows) |=(h=@p (send h [%name name]))))
    ==
      %wopr-msg
    =/  =msg  !<(msg vase)
    =/  who=@p  src.bowl
    ?-    -.msg
        %join
      =/  res  (join-room room who)
      ?:  ?=(%| -.res)  [~[(send who [%refuse p.res])] this]
      =.  room  (renamed p.res who (tidy name.msg))
      =.  invited.room  (~(del by invited.room) who)
      [(publish bowl room) this]
        %leave
      =.  room  (leave-room room who)
      [(publish bowl room) this]
        %ballot
      =/  res  (file-ballot room who id.msg round.msg target.msg now.bowl)
      ?:  ?=(%| -.res)  [~[(send who [%refuse p.res])] this]
      [(publish bowl p.res) this(room p.res)]
        %withdraw
      =/  res  (withdraw-ballot room who id.msg round.msg now.bowl)
      ?:  ?=(%| -.res)  [~[(send who [%refuse p.res])] this]
      [(publish bowl p.res) this(room p.res)]
        %say
      =/  res  (say room who text.msg now.bowl)
      ?:  ?=(%| -.res)  [~[(send who [%refuse p.res])] this]
      [(publish bowl p.res) this(room p.res)]
        %invite
      ::  a room's host asks us to play: keep it, and tell Landscape once
      ?:  =(who our.bowl)  `this
      =/  had=?  (~(has by invites) who)
      ?:  &(!had (gte ~(wyt by invites) max-invites))  `this
      =/  name=@t  (tidy name.msg)
      =.  invites  (~(put by invites) who [now.bowl name])
      :_  this
      ?:  had  ~[(invites-fact invites)]
      ~[(invites-fact invites) (hark-invite bowl who name)]
        %decline
      ?.  (~(has by invited.room) who)  `this
      =.  invited.room  (~(put by invited.room) who %declined)
      [(publish bowl room) this]
        %name
      ?.  |(?=(^ (find ~[who] roster.room)) ?~(game.room %.n ?=(^ (seat-of:wg u.game.room who))))
        `this
      =.  room  (renamed room who (tidy name.msg))
      [(publish bowl room) this]
        %refuse
      ?.  (~(has in follows) who)  `this
      [~[(note who why.msg)] this]
    ==
      %handle-http-request
    =+  !<([eyre-id=@ta =inbound-request:eyre] vase)
    ?.  authenticated.inbound-request
      :_  this
      %+  give-simple-payload:app:server  eyre-id
      (login-redirect:gen:server request.inbound-request)
    =/  url=tape  (trip url.request.inbound-request)
    =/  pax=tape
      =/  q  (find "?" url)
      ?~(q url (scag u.q url))
    ?:  =(pax "/apps/wopr/noltbook.json")
      :_  this
      %+  give-simple-payload:app:server  eyre-id
      :-  [200 ~[['content-type' 'application/json'] ['cache-control' 'no-store']]]
      `(as-octs:mimes:html manifest)
    =/  base=path  ~[(scot %p our.bowl) q.byk.bowl (scot %da now.bowl)]
    =/  body=octs
      (as-octs:mimes:html .^(@ %cx (weld base /lib/wopr/index/html)))
    :_  this
    %+  give-simple-payload:app:server  eyre-id
    :-  [200 ~[['content-type' 'text/html; charset=utf-8'] ['cache-control' 'no-store']]]
    `body
  ==
++  on-watch
  |=  =path
  ^-  (quip card _this)
  ?+    path  (on-watch:def path)
      [%http-response *]  `this
      [%ui ~]
    ?>  =(src.bowl our.bowl)
    :_  this
    :~  %-  ui
        %-  pairs:enjs:format
        :~  ['our' s+(scot %p our.bowl)]
            ['me' s+me]
            ['legacy' b+?=(^ legacy)]
            ['invites' (invites-json invites)]
            ['practice' ?~(practice ~ (practice-view u.practice))]
            ['rooms' a+[(room-json our.bowl room our.bowl) ~(val by mirror)]]
        ==
    ==
      [%view @ ~]
    =/  who=@p  (slav %p i.t.path)
    ?>  =(src.bowl who)
    [~[[%give %fact ~ %json !>((room-json our.bowl room who))]] this]
  ==
++  on-peek
  |=  =path
  ^-  (unit (unit cage))
  ?>  =(src.bowl our.bowl)
  ?+  path  (on-peek:def path)
    [%x %room ~]  ``json+!>((room-json our.bowl room our.bowl))
    [%x %practice ~]  ``json+!>(?~(practice ~ (practice-view u.practice)))
  ==
++  on-agent
  |=  [=wire =sign:agent:gall]
  ^-  (quip card _this)
  ?+    wire  (on-agent:def wire sign)
      [%invite @ ~]
    ::  an invitation that bounced: most likely no WOPR on that ship
    ?.  ?=(%poke-ack -.sign)  `this
    ?~  p.sign  `this
    =/  who=@p  (slav %p i.t.wire)
    ?.  (~(has by invited.room) who)  `this
    =.  invited.room  (~(put by invited.room) who %absent)
    :_  this
    [(note our.bowl (rap 3 ~[(scot %p who) ' did not answer: WOPR may not be installed there'])) (publish bowl room)]
      [%hark ~]
    ::  Landscape may lack %hark; the invite is in our console regardless
    `this
      [%msg @ ~]
    ?.  ?=(%poke-ack -.sign)  `this
    ?~  p.sign  `this
    [~[(note src.bowl 'their ship refused the message; check that WOPR is installed')] this]
      [%follow @ ~]
    =/  host=@p  (slav %p i.t.wire)
    ?.  (~(has in follows) host)  `this
    ?-    -.sign
        %poke-ack  `this
        %watch-ack
      ?~  p.sign  `this
      :_  this(follows (~(del in follows) host), mirror (~(del by mirror) host))
      :~  (note host 'no war room there; check that WOPR is installed')
          (ui (frond:enjs:format 'gone' s+(scot %p host)))
      ==
        %kick
      [~[[%pass wire %agent [host %wopr] %watch /view/(scot %p our.bowl)]] this]
        %fact
      ?.  =(%json p.cage.sign)  `this
      =/  jon  !<(json q.cage.sign)
      ?>  ?=(%o -.jon)
      ?>  =(s+(scot %p host) (~(got by p.jon) 'host'))
      [~[(ui (frond:enjs:format 'room' jon))] this(mirror (~(put by mirror) host jon))]
    ==
  ==
++  on-arvo
  |=  [=wire =sign-arvo]
  ^-  (quip card _this)
  ?+    wire  (on-arvo:def wire sign-arvo)
      [%eyre-bind ~]  `this
      [%tick @ @ ~]
    =/  id=@ud  (slav %ud i.t.wire)
    =/  round=@ud  (slav %ud i.t.t.wire)
    =/  g  (live room)
    ?~  g  `this
    ?.  &(=(id id.u.g) =(round round.u.g))  `this
    ?~  due.u.g  `this
    ?:  (lth now.bowl u.due.u.g)  `this
    =/  ng  (resolve:wg u.g now.bowl)
    =.  game.room  `ng
    [(weld (tick-card ng) (publish bowl room)) this]
  ==
++  on-leave  on-leave:def
++  on-fail   on-fail:def
--
