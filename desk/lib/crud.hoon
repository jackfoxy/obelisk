/-  ast=obelisk-ast, *obelisk, *server-state-2
/+  *utils, *selections, *predicate, *scalars, mip, fmt=format
::
::  hidden: user-defined views, as [database namespace name], read as absent,
::  so that the query of a view reads the table it shadows
|_  [state=server =bowl:gall hidden=(set [@tas @tas @tas])]
::
++  license
  ::  MIT+n license
  ^-  @  %-  crip
  "Original Copyright 2024 Jack Fox".
  " ".
  "Permission is hereby granted, free of charge, to any person obtaining a ".
  "copy of this software and associated documentation files ".
  "(the \"Software\"), to deal in the Software without restriction, ".
  "including without limitation the rights to use, copy, modify, merge, ".
  "publish, distribute, sublicense, and/or sell copies of the Software, ".
  "and to permit persons to whom the Software is furnished to do so, ".
  "subject to the following conditions: ".
  " ".
  "The above original copyright notice, this permission notice and the words".
  " ".
  "\"I AM - CHRIST LIVES - SATAN BE GONE\"".
  "  ".
  "shall be included in all copies or substantial portions of the Software, ".
  "as well as the story".
  " ".
  "\"Jesus was crucified for exposing the corruption of the ruling class and ".
  "their rulers, the bankers\"".
  ",".
  " all unaltered.".
  " ".
  "THE SOFTWARE IS PROVIDED \"AS IS\", WITHOUT WARRANTY OF ANY KIND, ".
  "EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF ".
  "MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. ".
  "IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM,".
  " DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR ".
  "OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE ".
  "USE OR OTHER DEALINGS IN THE SOFTWARE."

::
++  truncate-tbl
  ::  Unlike the other data manipulation functions (INSERT, UPSERT, DELETE,
  ::  UPDATE),
  ::  TRUNCATE TABLE can future date its action. This however effectively locks
  ::  the database for data updates until that time.
  |=  $:  d=truncate-table:ast
          next-schemas=(map @tas @da)
          next-data=(map @tas @da)
          ==
  ^-  [cmd-result:ast (map @tas @da) (map @tas @da) server]
  =/  work-state  %:  mk-work-state  bowl
                                     state
                                     qualified-table.d
                                     next-schemas
                                     next-data
                                     as-of.d
                                     "TRUNCATE"
                                     ==
  =/  db=database        -.work-state
  =/  sys-time=@da       +<.work-state
  =/  nxt-schema=schema  +>-.work-state
  =/  nxt-data=data      +>+.work-state
  ::
  =/  tbl=table
    ~|  "TRUNCATE TABLE: {<name.qualified-table.d>} ".
        "does not exists in {<namespace.qualified-table.d>}"
    %-  ~(got by tables:nxt-schema)
        [namespace.qualified-table.d name.qualified-table.d]
  ::
  =/  parent-file=file
    ~|  "TRUNCATE TABLE: {<namespace.qualified-table.d>}".
        ".{<name.qualified-table.d>} does not exist"
    %-  ~(got by files.nxt-data)
    [namespace.qualified-table.d name.qualified-table.d]
  ?.  (gth rowcount.parent-file 0)  :: don't bother if table is empty
    :^  :-  %results
            :~  :-  %action
                    %-  crip
                        %+  weld  "TRUNCATE TABLE "
                            (trip (qualified-table-to-cord qualified-table.d))
                [%message 'no data in table to truncate']
                ==
        next-schemas
        next-data
        state

  ::
  =/  tbl-key=[@tas @tas]  [namespace.qualified-table.d name.qualified-table.d]
  =/  deleted-parent-rows=(list indexed-row)  indexed-rows.parent-file
  =/  dummy
        %:  assert-delete-restrict
              "TRUNCATE TABLE"
              content.db
              sys-time
              tbl-key
              parent-file
              foreign-constraints.parent-file
              deleted-parent-rows
              ==
  =/  cascaded=[data file]
        %:  apply-truncate-cascades
              tables.nxt-schema
              content.db
              sys-time
              sys-time
              tbl-key
              parent-file
              foreign-constraints.parent-file
              nxt-data
              ==
  =.  nxt-data  -.cascaded
  =.  parent-file  +.cascaded
  =/  defaulted=[data file]
        %:  apply-delete-set-defaults
              "TRUNCATE TABLE"
              tables.nxt-schema
              content.db
              sys-time
              sys-time
              tbl-key
              parent-file
              foreign-constraints.parent-file
              deleted-parent-rows
              nxt-data
              ==
  =.  nxt-data  -.defaulted
  =.  parent-file  +.defaulted
  ::
  =/  tbl-fks=(list outbound-fk-entry)
        (collect-outbound-fks outbound-fk-index.tbl)
  =/  cleared=[data file]
        %:  clear-outbound-constrained-values
              content.db
              sys-time
              tbl-key
              parent-file
              tbl-fks
              nxt-data
              sys-time
              ==
  =.  nxt-data     -.cleared
  =.  parent-file  +.cleared
  =.  parent-file  (clear-all-incoming-constrained-values parent-file sys-time)
  ::
  =/  dropped-rows  rowcount.parent-file
  =.  pri-idx.parent-file         ~
  =.  indexed-rows.parent-file    ~
  =.  rowcount.parent-file        0
  =.  tmsp.parent-file            sys-time
  =/  files  %+  ~(put by files.nxt-data)
                 [namespace.qualified-table.d name.qualified-table.d]
             parent-file
  =.  files.nxt-data       files
  =.  ship.nxt-data        src.bowl
  =.  provenance.nxt-data  sap.bowl
  =.  tmsp.nxt-data        sys-time
  ::
  =.  content.db     (put:data-key content.db sys-time nxt-data)
  =.  view-cache.db  (upd-view-caches state db sys-time ~ %truncate-table)
  =.  state          (update-sys state sys-time)
  ::
  :^  :-  %results
          :~  :-  %action
                  %-  crip
                      %+  weld  "TRUNCATE TABLE "
                          (trip (qualified-table-to-cord qualified-table.d))
              [%server-time now.bowl]
              [%data-time sys-time]
              [%vector-count dropped-rows]
              ==
      next-schemas
      (~(put by next-data) database.qualified-table.d sys-time)
      (~(put by state) name.db db)
::
++  do-crud-txn
  ::  Materialize the user-defined views the crud-txn reads, run it, then
  ::  drop the transient caches of the views that are not cacheable.
  |=  $:  =crud-txn:ast
          query-has-run=?
          next-data=(map @tas @da)
          next-schemas=(map @tas @da)
      ==
  ^-  [? [(map @tas @da) server (list result:ast)]]
  =/  pre=[(list [@tas ns-rel-key]) server]  (materialize-views crud-txn)
  =.  state  +.pre
  =/  r=[? [(map @tas @da) server (list result:ast)]]
    (run-crud-txn crud-txn query-has-run next-data next-schemas)
  [-.r +<.r (drop-view-caches +>-.r -.pre) +>+.r]
::
++  run-crud-txn
  ::  Run one crud-txn: a direct read of a simple table query, else the
  ::  statement of its body.  A state change after a query in the script
  ::  crashes.  The flag is %.y when the crud-txn is a query.
  |=  $:  =crud-txn:ast
          query-has-run=?
          next-data=(map @tas @da)
          next-schemas=(map @tas @da)
      ==
  ^-  [? [(map @tas @da) server (list result:ast)]]
  =/  fast-query  (simple-table-query crud-txn)
  =/  fast-results
    ?~  fast-query  ~
    (simple-table-query-results -.u.fast-query +.u.fast-query)
  ?^  fast-results
    [%.y next-data state u.fast-results]
  =/  named-ctes   (named-queries ctes.crud-txn *named-ctes)
  ?-  -.body.crud-txn
    %insert
      ?:  query-has-run  ~|("INSERT: state change after query in script" !!)
      :-  %.n
          %:  do-insert-upsert  %insert
                                +.body.crud-txn
                                ctes.crud-txn
                                named-ctes
                                next-data
                                next-schemas
                                ==
    %upsert
      ?:  query-has-run  ~|("UPSERT: state change after query in script" !!)
      :-  %.n
          %:  do-insert-upsert  %upsert
                                +.body.crud-txn
                                ctes.crud-txn
                                named-ctes
                                next-data
                                next-schemas
                                ==
    %query
      =/  q=query:ast  +.body.crud-txn
      =/  plan  (order-by-plan q)
      :-  %.y
          ::::~&  "{<relation:(need from.q)>}"   :: from objects
          ::::~>  %bout.[0 %select]
          =/  jr  (do-query -.plan named-ctes %.n)
          =/  ordered
            %^  order-select-results  +.plan
                                      top.select.q
                                      (select-results named-ctes jr)
          :+  next-data  server.jr
          %^  result-warnings  (crud-txn-has-rand scalars.q ctes.crud-txn)
                               -.ordered
                               +.ordered
    %set-query
      =/  sq=set-query:ast  +.body.crud-txn
      :-  %.y
          =/  jr  (do-set-query sq named-ctes)
          =/  ordered
            %^  order-select-results  (set-query-sort-specs sq)
                                      ~
                                      (select-results named-ctes jr)
          :+  next-data  server.jr
          %^  result-warnings  ?|  (set-query-has-rand sq)
                                   (ctes-have-rand ctes.crud-txn)
                               ==
                               -.ordered
                               +.ordered
    %merge
      ?:  query-has-run  ~|("MERGE: state change after query in script" !!)
      ~|("merge not implemented" !!)
    %delete
      ?:  query-has-run  ~|("DELETE: state change after query in script" !!)
      :-  %.n
          (do-delete +.body.crud-txn named-ctes next-data next-schemas)
    %update
      ?:  query-has-run  ~|("UPDATE: state change after query in script" !!)
      :-  %.n
          (do-update +.body.crud-txn named-ctes next-data next-schemas)
  ==
::
::
::  +|  user-defined views
::
++  materialize-views
  ::  Populate the cache of each user-defined view the crud-txn reads, at the
  ::  time it is read.  A view that is not cacheable gets an entry at that
  ::  time, listed for removal once the crud-txn completes.
  |=  =crud-txn:ast
  ^-  [(list [@tas ns-rel-key]) server]
  =/  refs=(list [qualified-table:ast (unit as-of:ast)])
    (crud-txn-relations crud-txn)
  =/  transients=(list [@tas ns-rel-key])  ~
  |-
  ?~  refs  [transients state]
  =/  r=[(list [@tas ns-rel-key]) server]
    (materialize-view -.i.refs (set-tmsp +.i.refs now.bowl))
  %=  $
    refs        t.refs
    transients  (weld -.r transients)
    state       +.r
  ==
::
++  materialize-view
  ::  Populate the cache of the user-defined view qt reads at time.  A view
  ::  that is not cacheable is evaluated at time and its cache key listed for
  ::  removal; a cacheable view fills its cache entry in effect at time.
  ::  Remote, sys, hidden, and absent relations are left alone.
  |=  [qt=qualified-table:ast time=@da]
  ^-  [(list [@tas ns-rel-key]) server]
  ?^  ship.qt  [~ state]
  ?:  =(%sys namespace.qt)  [~ state]
  ?:  (~(has in hidden) [database.qt namespace.qt name.qt])  [~ state]
  =/  db=(unit database)  (~(get by state) database.qt)
  ?~  db  [~ state]
  =/  schema=(unit schema)  (schema-at-time sys.u.db time)
  ?~  schema  [~ state]
  =/  vw=(unit view)
    (get-view [namespace.qt name.qt time] views.u.schema)
  ?~  vw  [~ state]
  ?.  cacheable.u.vw
    =/  key=ns-rel-key  [namespace.qt name.qt time]
    =/  r=[server (list column:ast) (list (map @tas @))]
      (view-result database.qt namespace.qt name.qt crud-txn.u.vw time)
    :-  ~[[database.qt key]]
    (put-view-content -.r database.qt key +>.r)
  =/  entry=(unit [ns-rel-key cache])
    =/  found
      %^  tab:view-cache-key  view-cache.u.db
                              `[namespace.qt name.qt (add time 1)]
                              1
    ?~  found  ~
    =/  k=ns-rel-key  -.i.found
    ?.  &(=(namespace.qt ns.k) =(name.qt rel.k))  ~
    `i.found
  ?~  entry
    ~|  "view {<namespace.qt>}.{<name.qt>} has no cache at {<time>}"
        !!
  ?^  content.+.u.entry  [~ state]
  =/  r=[server (list column:ast) (list (map @tas @))]
    %:  view-result  database.qt
                     namespace.qt
                     name.qt
                     crud-txn.u.vw
                     time.-.u.entry
                     ==
  [~ (put-view-content -.r database.qt -.u.entry +>.r)]
::
++  put-view-content
  ::  Store the rows of a view as its cache at key in database db-name
  |=  [srv=server db-name=@tas key=ns-rel-key rows=(list (map @tas @))]
  ^-  server
  =/  db=database  (~(got by srv) db-name)
  =/  =cache  [%cache time.key `[(lent rows) rows]]
  =.  view-cache.db  (put:view-cache-key view-cache.db key cache)
  (~(put by srv) db-name db)
::
++  drop-view-caches
  ::  Remove the view cache entries of keys, each [database ns-rel-key]
  |=  [srv=server keys=(list [@tas ns-rel-key])]
  ^-  server
  |-
  ?~  keys  srv
  =/  db=(unit database)  (~(get by srv) -.i.keys)
  ?~  db  $(keys t.keys)
  =/  next=database
    u.db(view-cache +:(del:view-cache-key view-cache.u.db +.i.keys))
  $(keys t.keys, srv (~(put by srv) -.i.keys next))
::
++  view-result
  ::  The columns and rows of the query of a view, evaluated at time with
  ::  the view hidden from its own query.
  |=  [db=@tas ns=@tas rel=@tas =crud-txn:ast time=@da]
  ^-  [server (list column:ast) (list (map @tas @))]
  =.  now.bowl  time
  =.  hidden    (~(put in hidden) [db ns rel])
  =/  pre=[(list [@tas ns-rel-key]) server]  (materialize-views crud-txn)
  =.  state  +.pre
  =/  named-ctes  (named-queries ctes.crud-txn *named-ctes)
  =/  r=[server (list result:ast)]
    ?+  -.body.crud-txn
          ~|("view {<ns>}.{<rel>}: view query must be a query" !!)
      %query
        =/  q=query:ast  +.body.crud-txn
        =/  plan  (order-by-plan q)
        =/  jr  (do-query -.plan named-ctes %.n)
        =/  ordered
          %^  order-select-results  +.plan
                                    top.select.q
                                    (select-results named-ctes jr)
        [server.jr +.ordered]
      %set-query
        =/  sq=set-query:ast  +.body.crud-txn
        =/  jr  (do-set-query sq named-ctes)
        =/  ordered
          %^  order-select-results  (set-query-sort-specs sq)
                                    ~
                                    (select-results named-ctes jr)
        [server.jr +.ordered]
    ==
  =/  results=(list result:ast)  +.r
  =/  relations=(list relation:ast)
    %-  zing
    %+  turn  results
    |=  res=result:ast
    ^-  (list relation:ast)
    ?.(?=(%relations -.res) ~ +.res)
  =/  columns=(list column:ast)  (view-columns ns rel relations)
  =/  vectors=(list vector:ast)
    %-  zing
    %+  turn  +:(format-vectors:fmt [%results results])
    |=  res=result:ast
    ^-  (list vector:ast)
    ?.(?=(%result-set -.res) ~ +.res)
  =/  rows=(list (map @tas @))
    %+  turn  vectors
    |=  v=vector:ast
    ^-  (map @tas @)
    =/  cells=(list vector-cell:ast)  +.v
    (malt (turn cells |=(c=vector-cell:ast [p.c q.q.c])))
  [(drop-view-caches -.r -.pre) columns rows]
::
++  view-columns
  ::  The columns of the result relations of the query of a view, of all
  ::  its row types, in order of first appearance.  Each row type has
  ::  unique column names.
  |=  [ns=@tas rel=@tas relations=(list relation:ast)]
  ^-  (list column:ast)
  =/  per-relation=(list (list (list format-column)))
    %+  turn  relations
    |=  r=relation:ast
    ^-  (list (list format-column))
    %+  turn  columns.r
    |=(f=(lest format-column) `(list format-column)`f)
  =/  formats=(list (list format-column))  (zing per-relation)
  =/  out=(list column:ast)  ~
  |-
  ?~  formats  (addr-columns (flop out))
  =/  names=(list @tas)
    %+  turn  i.formats
    |=(c=format-column ?-(-.c %column name.c, %qualified-column name.c))
  ?.  =((lent names) ~(wyt in (silt names)))
    ~|  "view {<ns>}.{<rel>}: duplicate column names {<names>}"
        !!
  =/  added=(list column:ast)
    %+  murn  i.formats
    |=  c=format-column
    ^-  (unit column:ast)
    ?:  ?=(%qualified-column -.c)
      ~|  "view {<ns>}.{<rel>}: column {<name.c>} has no type"
          !!
    ?:  (lien out |=(o=column:ast =(name.o name.c)))  ~
    `c
  $(formats t.formats, out (weld (flop added) out))
::
++  crud-txn-has-scalar
  ::  Whether a scalar of a query of the crud-txn, or within one, is a
  ::  function of tags
  |=  [tags=(set @tas) =crud-txn:ast]
  ^-  ?
  %+  lien  (crud-txn-queries crud-txn)
  |=  q=query:ast
  %+  lien  scalars.q
  |=  s=scalar:ast
  (node-has-tag tags `scalar-node:ast`f.s)
::
++  node-has-tag
  ::  %.y when a scalar node, or a node within it, is tagged by tags
  |=  [tags=(set @tas) sn=scalar-node:ast]
  ^-  ?
  ?:  (~(has in tags) -.sn)  %.y
  %+  lien  (scalar-node-children sn)
  |=(n=scalar-node:ast ^$(sn n))
::
++  simple-table-query
  ::  Recognize a direct projection of every column from one physical table.
  |=  =crud-txn:ast
  ^-  (unit [qualified-table:ast (unit as-of:ast)])
  ?^  ctes.crud-txn  ~
  ?.  ?=([%query *] body.crud-txn)  ~
  =/  q=query:ast  +.body.crud-txn
  ?~  from.q  ~
  =/  f=from:ast  (normalize-from u.from.q)
  ?.  ?=(qualified-table:ast relation-id.f)  ~
  =/  qt=qualified-table:ast  relation-id.f
  ?^  ship.qt  ~
  ?.  ?&  =(~ joins.f)
           =(~ scalars.q)
           =(~ predicate.q)
           =(~ group-by.q)
           =(~ having.q)
           =(~ order-by.q)
           =(~ top.select.q)
           =(~[[%all %all]] columns.select.q)
       ==
    ~
  `[qt as-of.f]
::
++  simple-table-query-results
  ::  Read an eligible query result directly from canonical table state.
  |=  [qt=qualified-table:ast as-of=(unit as-of:ast)]
  ^-  (unit (list result:ast))
  =/  db  (~(get by state) database.qt)
  ?~  db  ~
  =/  sys-time  (set-tmsp as-of now.bowl)
  =/  schema
    ~|  "SELECT: database {<database.qt>} doesn't exist at time {<sys-time>}"
        (get-schema [sys.u.db sys-time])
  =/  tbl-key  [namespace.qt name.qt]
  ::  a user-defined view shadows the table
  =/  vw=(unit view)  (get-view [namespace.qt name.qt sys-time] views.schema)
  ?:  ?&  ?=(^ vw)
          !=(%sys namespace.qt)
          !(~(has in hidden) [database.qt namespace.qt name.qt])
      ==
    ~
  =/  tbl  (~(get by tables.schema) tbl-key)
  ?~  tbl  ~
  =/  fil  (get-content content.u.db sys-time tbl-key)
  ?~  columns.u.tbl  ~|("set-table-relation: no columns" !!)
  =/  rows=(list data-row)
    ;;((list data-row) indexed-rows.fil)
  =/  columns  ^-  (lest $%(column:ast qualified-column:ast))
    [i.columns.u.tbl t.columns.u.tbl]
  =/  rel=relation:ast
    :*  %relation
        ~
        ~[columns]
        [~ pri-indx.u.tbl]
        %.n
        pri-idx.fil
        (turn rows |=(row=data-row:ast [0 row]))
        ==
  =/  source  qt(alias ~)
  :-  ~
  :~  [%action 'SELECT']
      [%relations ~[rel]]
      [%server-time now.bowl]
      [%relation-name (qualified-table-to-cord source)]
      [%schema-time tmsp.u.tbl]
      [%data-time tmsp.fil]
      [%vector-count (lent rows)]
      ==
::
++  do-insert-upsert
  ::  INSERT or UPSERT rows of VALUES or of a query source.  Query rows match
  ::  the target columns by position and aura.
  |=  $:  op=?(%insert %upsert)
          ins=insert:ast
          ctes=(list cte:ast)
          =named-ctes
          next-data=(map @tas @da)
          next-schemas=(map @tas @da)
      ==
  ^-  [(map @tas @da) server (list result:ast)]
  =/  verb=tape  ?:  =(%insert op)  "INSERT"  "UPSERT"
  =/  message=@t  ?:  =(%insert op)  'inserted:'  'upserted:'
  =/  txn  %:  common-txn  verb
                           state
                           now.bowl
                           qualified-table.ins
                           as-of.ins
                           next-schemas
                           ==
  =/  cur-schema=schema
        %:  get-next-schema  sys.db.txn
                             next-schemas
                             now.bowl
                             database.qualified-table.ins
                             ==
  =/  effective-time=@da  (set-tmsp as-of.ins now.bowl)
  ::
  =.  tmsp.file.txn            now.bowl
  =.  ship.nxt-data.txn        src.bowl
  =.  provenance.nxt-data.txn  sap.bowl
  =.  tmsp.nxt-data.txn        now.bowl
  ::
  =/  cols=(list column:ast)
        ?~  columns.ins
          columns.table.txn
        ?.  .=  ~(wyt by column-lookup.table.txn)
                ~(wyt in (silt (need columns.ins)))
          ?:  =(%insert op)
            ~|("INSERT: incorrect columns specified: {<columns.ins>}" !!)
          ~|("UPSERT: incorrect columns specified: {<columns.ins>}" !!)
        %+  turn
            `(list @t)`(need columns.ins)
            |=(a=@t (to-column op a column-lookup.table.txn))
  ::
  =/  source  values.ins
  =/  random=?
    ?-  -.source
      %data       %.n
      %query      (crud-txn-has-rand scalars.+.source ctes)
      %set-query  ?|((set-query-has-rand +.source) (ctes-have-rand ctes))
    ==
  =/  value-table=(list (list value-or-default:ast))
    ?:  ?=(%data -.source)  +.source
    (query-source-rows verb cols source named-ctes)
  ::  an empty query source changes nothing; =(~) keeps value-table wide
  ?:  =(~ value-table)
    :+  next-data
        state
    %^  result-warnings  random
                         %.y
    :~  :-  %action
            %-  crip
                %+  weld  (weld verb " INTO ")
                          (trip (qualified-table-to-cord qualified-table.ins))
        [%server-time now.bowl]
        [%schema-time tmsp.table.txn]
        [%data-time source-content-time.txn]
        [%message message]
        [%vector-count 0]
        [%message 'table data:']
        [%vector-count ~(wyt by pri-idx.file.txn)]
        ==
  =/  from-query=?  ?!(?=(%data -.source))
  =/  source-keys  *(set (list @))
  ::
  ?.  =((lent cols) (lent -.value-table))
        ?:  =(%insert op)
          ~|("INSERT: incorrect columns specified: {<-.value-table>}" !!)
        ~|("UPSERT: incorrect columns specified: {<-.value-table>}" !!)
  ::
  =/  i=@ud  0
  =/  key-pick=(list [@tas @])
        %+  turn
            key.pri-indx.table.txn
            |=(a=key-column:ast (make-key-pick name.a column-lookup.table.txn))
  =/  primary-key  (pri-key key.pri-indx.table.txn)
  =/  inserted-rows=(list indexed-row)  ~
  ::
  =.  state          (update-sys state now.bowl)
  ::
  |-
  ?~  value-table
    =/  result-rowcount=@ud  ~(wyt by pri-idx.file.txn)
    =/  fks=(list outbound-fk-entry)
          (collect-outbound-fks outbound-fk-index.table.txn)
    =/  dummy
          %:  assert-child-fks
                op
                tables.cur-schema
                content.db.txn
                effective-time
                tbl-key.txn
                file.txn
                inserted-rows
                fks
                ==
    =/  child-key-cols=(list @tas)
          %+  turn  key.pri-indx.table.txn
          |=(col=key-column:ast name.col)
    =/  constrained=[data file]
          %:  apply-insert-constrained-values
                content.db.txn
                effective-time
                tbl-key.txn
                child-key-cols
                file.txn
                inserted-rows
                fks
                nxt-data.txn
                now.bowl
                ==
    =.  nxt-data.txn  -.constrained
    =.  file.txn      +.constrained
    =.  content.db.txn
      %^  put:data-key  content.db.txn
                        now.bowl
                        %:  update-file  file.txn
                                         nxt-data.txn
                                         tbl-key.txn
                                         key.pri-indx.table.txn
                                         result-rowcount
                                         ==
    =.  view-cache.db.txn
      (upd-view-caches state db.txn now.bowl [~ ~] op)
    :+  (~(put by next-data) database.qualified-table.ins now.bowl)
      (~(put by state) name.db.txn db.txn)
      %^  result-warnings  random
                           %.y
      :~  :-  %action
              %-  crip
                  %+  weld  (weld verb " INTO ")
                            (trip (qualified-table-to-cord qualified-table.ins))
          [%server-time now.bowl]
          [%schema-time tmsp.table.txn]
          [%data-time source-content-time.txn]
          [%message message]
          [%vector-count i]
          [%message 'table data:']
          [%vector-count result-rowcount]
          ==
  ~|  "{<verb>}: {<tbl-key.txn>} row {<+(i)>}"
  =/  row=(list value-or-default:ast)  -.value-table
  =/  file-row=(map @tas @)  (row-cells-and-keys op row cols)
  =/  got-fr  ~(got by file-row)
  =/  row-key=(list @)  (turn key-pick |=(a=[@tas @] (got-fr -.a)))
  =/  inserted-row=indexed-row  [%indexed-row row-key file-row]
  ::  query rows are unordered, so an UPSERT of two rows of one key is
  ::  not deterministic
  ?:  &(from-query (~(has in source-keys) row-key))
    ~|("{verb}: query rows have duplicate key: {<row-key>}" !!)
  =.  pri-idx.file.txn  ?:  =(%insert op)
                          ?:  (has:primary-key pri-idx.file.txn row-key)
                            ~|("INSERT: cannot add duplicate key: {<row-key>}" !!)
                          (put:primary-key pri-idx.file.txn row-key file-row)
                        (put:primary-key pri-idx.file.txn row-key file-row)
  %=  $
    i              +(i)
    value-table    `(list (list value-or-default:ast))`+.value-table
    inserted-rows  [inserted-row inserted-rows]
    source-keys    ?.(from-query source-keys (~(put in source-keys) row-key))
  ==
::
++  query-source-rows
  ::  The rows of an INSERT or UPSERT query source as VALUES rows, each of
  ::  the target's column count.  The query ORDER BY serves only its TOP.
  |=  $:  verb=tape
          cols=(list column:ast)
          source=cte-body:ast
          =named-ctes
          ==
  ^-  (list (list value-or-default:ast))
  =/  results=(list result:ast)
    ?-  -.source
      %set-query
        (select-results named-ctes (do-set-query +.source named-ctes))
      %query
        =/  q=query:ast  +.source
        ?~  top.select.q
          (select-results named-ctes (do-query q named-ctes %.n))
        =/  plan  (order-by-plan q)
        =/  jr  (do-query -.plan named-ctes %.n)
        =/  ordered
          %^  order-select-results  +.plan
                                    top.select.q
                                    (select-results named-ctes jr)
        +.ordered
    ==
  =/  vectors=(list vector:ast)
    %-  zing
    %+  turn  +:(format-vectors:fmt [%results results])
    |=  r=result:ast
    ^-  (list vector:ast)
    ?.(?=(%result-set -.r) ~ +.r)
  %+  turn  vectors
  |=  v=vector:ast
  ^-  (list value-or-default:ast)
  =/  row=(list value-or-default:ast)
    (turn `(list vector-cell:ast)`+.v tail)
  ?:  =((lent row) (lent cols))  row
  ?:  (lth (lent row) (lent cols))
    ~|  "{verb}: query row lacks column {<name:(snag (lent row) cols)>}"
        !!
  ~|  "{verb}: query row has {<(lent row)>} columns, ".
      "target has {<(lent cols)>}"
      !!
::
++  do-delete
  ::  DELETE the rows of a table matching the predicate, enforcing ON DELETE
  ::  RESTRICT, CASCADE, and SET DEFAULT, and maintaining the constrained
  ::  values of the parents the deleted rows reference.
  |=  $:  d=delete:ast
          =named-ctes
          next-schemas=(map @tas @da)
          next-data=(map @tas @da)
          ==
  ^-  [(map @tas @da) server (list result:ast)]
  =/  txn  %:  common-txn  "DELETE FROM"
                           state
                           now.bowl
                           qualified-table.d
                           as-of.d
                           next-schemas
                           ==
  =/  cur-schema=schema
        %:  get-next-schema  sys.db.txn
                             next-schemas
                             now.bowl
                             database.qualified-table.d
                             ==
  =/  effective-time=@da  (set-tmsp as-of.d now.bowl)
  ?.  (gth rowcount.file.txn 0)  :: don't bother if table is empty
    :+  next-data
        state
        :~  :-  %action
                %-  crip
                    "DELETE FROM ".
                    "{<namespace.qualified-table.d>}".
                    ".{<name.qualified-table.d>}"
            [%server-time now.bowl]
            [%schema-time tmsp.table.txn]
            [%data-time tmsp.file.txn]
            [%message 'no rows deleted']
            ==
  ::
  =/  del-qualifier-lookup=qualifier-lookup
    %+  roll  columns.table.txn
              |=  [c=column:ast ql=qualifier-lookup]
              (~(put by ql) name.c (limo ~[qualified-table.d]))
  =/  resolved-scalars
    %:  resolve-query-scalars(state state, bowl bowl)
          scalars.d
          named-ctes
          del-qualifier-lookup
          [%unqualified-map-meta typ-addr-lookup.table.txn]
          ==
  =/  filter=(unit $-(data-row ?))
    ?~  predicate.d  ~
    :-  ~
        %:  prepare-predicate
              (pred-unqualify-qualified predicate.d)
              :-  %unqualified-map-meta
                  typ-addr-lookup.table.txn
              ~
              named-ctes
              resolved-scalars
              ==
  =/  deleted-parent-rows=(list indexed-row)
        ?~  filter
          indexed-rows.file.txn
        %+  skim  indexed-rows.file.txn
                  |=(a=indexed-row ((need filter) a))
  =/  dummy
        %:  assert-delete-restrict
              "DELETE"
              content.db.txn
              effective-time
              tbl-key.txn
              file.txn
              foreign-constraints.file.txn
              deleted-parent-rows
              ==
  =/  cascaded=[data file]
        %:  apply-delete-cascades
              tables.cur-schema
              content.db.txn
              effective-time
              now.bowl
              tbl-key.txn
              file.txn
              foreign-constraints.file.txn
              deleted-parent-rows
              nxt-data.txn
              ==
  =.  nxt-data.txn  -.cascaded
  =.  file.txn      +.cascaded
  =/  defaulted=[data file]
        %:  apply-delete-set-defaults
              "DELETE"
              tables.cur-schema
              content.db.txn
              effective-time
              now.bowl
              tbl-key.txn
              file.txn
              foreign-constraints.file.txn
              deleted-parent-rows
              nxt-data.txn
              ==
  =.  nxt-data.txn  -.defaulted
  =.  file.txn      +.defaulted
  =/  fks=(list outbound-fk-entry)
        (collect-outbound-fks outbound-fk-index.table.txn)
  =/  child-key-cols=(list @tas)
        %+  turn  key.pri-indx.table.txn
        |=(col=key-column:ast name.col)
  =/  constrained=[data file]
        %:  apply-delete-constrained-values
              content.db.txn
              effective-time
              tbl-key.txn
              child-key-cols
              file.txn
              deleted-parent-rows
              fks
              nxt-data.txn
              now.bowl
              ==
  =.  nxt-data.txn  -.constrained
  =.  file.txn      +.constrained
  =.  indexed-rows.file.txn  ?~  filter  ~
                             %+  skim  indexed-rows.file.txn
                                       |=(a=indexed-row !((need filter) a))
  :: 
  =/  primary-key  (pri-key key.pri-indx.table.txn)
  =/  comparator
        ~(order idx-comp `(list [@ta ?])`(reduce-key key.pri-indx.table.txn))

  =.  pri-idx.file.txn
      %+  gas:primary-key  *((mop (list @) ,(map @tas @)) comparator)
                           (turn indexed-rows.file.txn |=(a=indexed-row +.a))
  ::
  =/  rowcount  (lent indexed-rows.file.txn)
  =/  deleted-rows  (sub rowcount.file.txn rowcount)
  ?:  =(deleted-rows 0)
    :+  next-data
        state
        :~  :-  %action
                %-  crip
                    %+  weld  "DELETE FROM "
                              (trip (qualified-table-to-cord qualified-table.d))
            [%server-time now.bowl]
            [%schema-time tmsp.table.txn]
            [%data-time tmsp.file.txn]
            [%message 'no rows deleted']
            ==
  =.  rowcount.file.txn        rowcount
  =.  tmsp.file.txn            now.bowl
  =/  files  %+  ~(put by files.nxt-data.txn)
                 :-  namespace.qualified-table.d
                     name.qualified-table.d
             file.txn
  =.  files.nxt-data.txn       files
  =.  ship.nxt-data.txn        src.bowl
  =.  provenance.nxt-data.txn  sap.bowl
  =.  tmsp.nxt-data.txn        now.bowl
  ::
  =.  content.db.txn     (put:data-key content.db.txn now.bowl nxt-data.txn)
  =.  view-cache.db.txn  (upd-view-caches state db.txn now.bowl ~ %delete)
  =.  state          (update-sys state now.bowl)
  ::
  :+  (~(put by next-data) database.qualified-table.d now.bowl)
      (~(put by state) name.db.txn db.txn)
      :~  :-  %action
              %-  crip
                  %+  weld  "DELETE FROM "
                            (trip (qualified-table-to-cord qualified-table.d))
          [%server-time now.bowl]
          [%schema-time tmsp.table.txn]
          [%data-time source-content-time.txn]
          [%message 'deleted:']
          [%vector-count deleted-rows]
          [%message msg='table data:']
          [%vector-count rowcount.file.txn]
          ==
::
++  do-update
  ::  UPDATE the rows of a table matching the predicate with values and
  ::  scalars, enforcing ON UPDATE RESTRICT, CASCADE, and SET DEFAULT and the
  ::  FOREIGN KEYs of the table, and maintaining the constrained values of
  ::  the parents the updated rows reference.
  |=  $:  u=update:ast
          =named-ctes
          next-schemas=(map @tas @da)
          next-data=(map @tas @da)
          ==
  ^-  [(map @tas @da) server (list result:ast)]
  =/  txn  %:  common-txn  "UPDATE"
                           state
                           now.bowl
                           qualified-table.u
                           as-of.u
                           next-schemas
                           ==
  =/  cur-schema=schema
        %:  get-next-schema  sys.db.txn
                             next-schemas
                             now.bowl
                             database.qualified-table.u
                             ==
  =/  effective-time=@da  (set-tmsp as-of.u now.bowl)
  ?.  (gth rowcount.file.txn 0)  :: don't bother if table is empty
    :+  next-data
        state
        :~  :-  %action
                %-  crip
                    "UPDATE ".
                    "{<namespace.qualified-table.u>}".
                    ".{<name.qualified-table.u>}"
            [%server-time now.bowl]
            [%schema-time tmsp.table.txn]
            [%data-time tmsp.file.txn]
            [%message 'no rows updated']
            ==
  ::
  ?.  =((lent columns.u) (lent values.u))
    ~|("UPDATE: columns and values mismatch" !!)
  =/  upd-qualifier-lookup=qualifier-lookup
    %+  roll  columns.table.txn
              |=  [c=column:ast ql=qualifier-lookup]
              (~(put by ql) name.c (limo ~[qualified-table.u]))
  =/  resolved-scalars
    %:  resolve-query-scalars(state state, bowl bowl)
          scalars.u
          named-ctes
          upd-qualifier-lookup
          [%unqualified-map-meta typ-addr-lookup.table.txn]
          ==
  =/  filter  ?~  predicate.u  ~
              :-  ~
                  %:  prepare-predicate  %-  pred-unqualify-qualified
                                              predicate.u
                                          :-  %unqualified-map-meta
                                              typ-addr-lookup.table.txn
                                          ~
                                          named-ctes
                                          resolved-scalars
                                          ==
  =/  upd-result  %:  mk-updates  qualified-table.u
                                  columns.u
                                  values.u
                                  :-  %unqualified-map-meta
                                      typ-addr-lookup.table.txn
                                  ==
  =/  static-updates  -.upd-result
  =/  scalar-updates  +.upd-result
  ::  updating key column requires re-indexing
  =/  aa  %-  silt
              %+  turn
                  key.pri-indx.table.txn
                  |=(a=key-column:ast name.a)
  =/  bb  %-  silt
              %+  weld
                  (turn static-updates |=(a=[@tas @] -.a))
                  (turn scalar-updates |=(a=[@tas @tas] -.a))
  =/  pk-updated=?  (gth ~(wyt in (~(int in aa) bb)) 0)
  =/  updated-cols=(list @tas)
        %+  weld
          (turn static-updates |=(a=[@tas @] -.a))
          (turn scalar-updates |=(a=[@tas @tas] -.a))
  =/  xx  ?:  pk-updated  :: update key column?
            :*  filter
                static-updates
                scalar-updates
                resolved-scalars
                key.pri-indx.table.txn
                columns.table.txn
                ==
          :*  filter
              static-updates
              scalar-updates
              resolved-scalars
              ~
              columns.table.txn
              ==
  =/  rows-count=[(list indexed-row) @ud]
        %^  spin
              indexed-rows.file.txn
              0
              |=([a=indexed-row count=@ud] (plan-upd a count xx))
  ::
  ?:  =(+.rows-count 0)
    :+  next-data
        state
        :~  :-  %action
                %-  crip
                    %+  weld  "UPDATE "
                              (trip (qualified-table-to-cord qualified-table.u))
            [%server-time now.bowl]
            [%schema-time tmsp.table.txn]
            [%data-time tmsp.file.txn]
            [%message 'no rows updated']
            ==
  ::
  =/  primary-key  (pri-key key.pri-indx.table.txn)
  =/  comparator
        ~(order idx-comp `(list [@ta ?])`(reduce-key key.pri-indx.table.txn))
  =.  pri-idx.file.txn
      %+  gas:primary-key  *((mop (list @) (map @tas @)) comparator)
                           (turn -.rows-count |=(a=indexed-row +.a))
  ::
  =/  idx  ~(wyt by pri-idx.file.txn)
  =/  fil  (lent indexed-rows.file.txn)
  ?.  =(idx fil)
    ~|("{<(sub fil idx)>} duplicate row key(s)" !!)
  ::
  =/  changed-parent-rows=(list indexed-row)
        ?:  pk-updated
          (changed-parent-key-rows indexed-rows.file.txn -.rows-count)
        ~
  =/  changed-parent-pairs=(list [old=indexed-row new=indexed-row])
        ?:  pk-updated
          (changed-parent-key-pairs indexed-rows.file.txn -.rows-count)
        ~
  =/  dummy
        %:  assert-update-restrict
              content.db.txn
              effective-time
              tbl-key.txn
              file.txn
              foreign-constraints.file.txn
              changed-parent-rows
              ==
  ::
  =/  cascaded=[data file]
        %:  apply-update-cascades
              tables.cur-schema
              content.db.txn
              effective-time
              now.bowl
              tbl-key.txn
              file.txn
              foreign-constraints.file.txn
              changed-parent-pairs
              nxt-data.txn
              ==
  =.  nxt-data.txn  -.cascaded
  =.  file.txn      +.cascaded
  ::
  =/  defaulted=[data file]
        %:  apply-update-set-defaults
              tables.cur-schema
              content.db.txn
              effective-time
              now.bowl
              tbl-key.txn
              file.txn
              foreign-constraints.file.txn
              changed-parent-pairs
              nxt-data.txn
              ==
  =.  nxt-data.txn  -.defaulted
  =.  file.txn      +.defaulted
  ::
  =/  fks=(list outbound-fk-entry)
        ?:  pk-updated
          (collect-outbound-fks outbound-fk-index.table.txn)
        (outbound-fks-for-columns outbound-fk-index.table.txn updated-cols)
  =/  dummy
        %:  assert-child-fks
              %update
              tables.cur-schema
              content.db.txn
              effective-time
              tbl-key.txn
              file.txn
              -.rows-count
              fks
              ==
  ::
  =/  child-key-cols=(list @tas)
        %+  turn  key.pri-indx.table.txn
        |=(col=key-column:ast name.col)
  =/  child-row-pairs=(list [old=indexed-row new=indexed-row])
        (changed-row-pairs indexed-rows.file.txn -.rows-count)
  =/  constrained=[data file]
        %:  apply-update-constrained-values
              content.db.txn
              effective-time
              tbl-key.txn
              child-key-cols
              file.txn
              child-row-pairs
              fks
              nxt-data.txn
              now.bowl
              ==
  =.  nxt-data.txn  -.constrained
  =.  file.txn      +.constrained
  ::
  =/  new-indexed-rows  %+  turn  (tap:primary-key pri-idx.file.txn)
                                  |=(a=[(list @) (map @tas @)] [%indexed-row a])
  =.  indexed-rows.file.txn    new-indexed-rows
  =.  tmsp.file.txn            now.bowl
  =/  files  %+  ~(put by files.nxt-data.txn)
                 :-  namespace.qualified-table.u
                     name.qualified-table.u
             file.txn
  ::
  =.  files.nxt-data.txn       files
  =.  ship.nxt-data.txn        src.bowl
  =.  provenance.nxt-data.txn  sap.bowl
  =.  tmsp.nxt-data.txn        now.bowl
  ::
  =.  content.db.txn     (put:data-key content.db.txn now.bowl nxt-data.txn)
  =.  view-cache.db.txn  (upd-view-caches state db.txn now.bowl ~ %update)
  =.  state          (update-sys state now.bowl)
  ::
  :+  (~(put by next-data) database.qualified-table.u now.bowl)
      (~(put by state) name.db.txn db.txn)
      :~  :-  %action
              %-  crip
                  %+  weld  "UPDATE "
                            (trip (qualified-table-to-cord qualified-table.u))
          [%server-time now.bowl]
          [%schema-time tmsp.table.txn]
          [%data-time source-content-time.txn]
          [%message 'updated:']
          [%vector-count +.rows-count]
          [%message msg='table data:']
          [%vector-count rowcount.file.txn]
          ==
::
++  do-query
  ::  Execute one query AST and return raw relation rows in set-tables.
  ::
  ::  Paths:
  ::  - No FROM: resolve scalar context and delegate to +select-literals.
  ::    Literal-only results produce a synthetic single-row set-table.
  ::  - FROM with no joins: delegate to +select-relation.  Non-CTE SELECTs
  ::    materialize only when selected values have no source row address.
  ::  - FROM with joins in a CTE: delegate to +join-all and optionally filter
  ::    joined rows, leaving CTE materialization to +named-queries.
  ::  - FROM with joins in a normal SELECT: delegate to +join-all, qualify
  ::    selected columns, filter rows, then materialize the projected result
  ::    into an indexed-row set-table.
  ::  - Set queries are handled by +do-set-query, which applies set operations
  ::    over projected indexed rows.
  ::
  ::  State may be updated by insertion into view-cache, which does not affect
  ::  any other part of the state.
  |=  [q=query:ast =named-ctes is-cte=?]
  ^-  join-return
  ?:  (grouped-query q)  (do-grouped-query q named-ctes)
  :: literal/scalar only
  ?~  from.q
    =/  resolved-scalars
      %:  resolve-query-scalars(state state, bowl bowl)  scalars.q
                                                         named-ctes
                                                         *qualifier-lookup
                                                         *qualified-map-meta
                                                         ==
    (select-literals state columns.select.q is-cte resolved-scalars)
  :: no joins, it's a single relation
  =/  f  (normalize-from (need from.q))
  ?:  (query-row-types f named-ctes)
    (do-row-type-query q f named-ctes)
  ?~  joins.f
    =/  jr
      %.  [q is-cte named-ctes]
      select-relation(state state, bowl bowl, hidden hidden)
    ?:  is-cte  jr
    =/  selected  (normalize-selected columns.select.q)
    ?.  (selected-needs-materialization selected)
      jr
    =/  qualifier-lookup  (mk-qualifier-lookup set-tables.jr)
    =/  resolved-scalars
          %:  resolve-query-scalars(state state, bowl bowl)  scalars.q
                                                             named-ctes
                                                             qualifier-lookup
                                                             map-meta.jr
                                                             ==
    (mk-query-result selected named-ctes jr %.n resolved-scalars)
  ::
  =/  =join-return
    (join-all(state state, bowl bowl, hidden hidden) q named-ctes)
  ?:  is-cte
    ?~  predicate.q  join-return
    =/  qualifier-lookup
          (mk-qualifier-lookup set-tables.join-return)
    =/  resolved-scalars
          %:  resolve-query-scalars(state state, bowl bowl)
                scalars.q
                named-ctes
                qualifier-lookup
                map-meta.join-return
                ==
    =/  filter
      %:  prepare-predicate
            %+  normalize-predicate
                predicate.q
                qualifier-lookup
            map-meta.join-return
            qualifier-lookup
            named-ctes
            resolved-scalars
            ==
    ?~  set-tables.join-return  join-return
    =.  joined-rows.i.set-tables.join-return
      %+  skim  joined-rows.i.set-tables.join-return
                |=(a=joined-row (filter a))
    join-return
  (need (select-joined q named-ctes join-return ~))
::
::
::  +|  grouping
::
::  A grouped query (GROUP BY, HAVING, or an aggregate function) runs in
::  three steps.  The inner query, the FROM and WHERE of the query, selects
::  every source column and, as hidden columns, the GROUP BY values
::  (group.<k>) and the aggregate arguments (argument.<j>).  Its rows are
::  grouped into the group relation, a row per group of its group values
::  and aggregate results, each result named as its aggregate scalar
::  (aggregate.<i>).  The outer query selects from the group relation as a
::  CTE: the SELECT, HAVING as its WHERE, and the scalars they use, with a
::  grouped column or scalar reading its group value and an aggregate
::  scalar its result.  A value that does not exist is absent from its
::  group row, which is then of another row type.
::
+$  column-ref  $%(qualified-column:ast unqualified-column:ast)
+$  group-source  $%([%column column=column-ref] [%scalar name=@tas])
+$  aggregate-spec
  $:  name=@tas
      function=aggregate-function:ast
      distinct=?
      argument=(unit @tas)
  ==
+$  group-row  [types=(map @tas @ta) data=(map @tas @)]
::
++  group-relation-name
  ::  The name of the group relation, the CTE of a grouped outer query
  `@tas`'group.relation'
::
++  grouped-query
  ::  %.y when q groups its rows: GROUP BY, HAVING, or an aggregate
  |=  q=query:ast
  ^-  ?
  ?|  ?=(^ group-by.q)
      ?=(^ having.q)
      (lien scalars.q |=(s=scalar:ast ?=(%aggregate -.f.s)))
  ==
::
++  do-grouped-query
  ::  Run a grouped query: the inner query, its rows grouped into the group
  ::  relation, then the outer query of that relation.  See +|  grouping.
  |=  [q=query:ast =named-ctes]
  ^-  join-return
  ?~  from.q
    ~|("GROUP BY, HAVING, and aggregate functions require FROM" !!)
  =/  selected=(list selected-column:ast)  columns.select.q
  =/  scalar-pairs=(list [@tas scalar-function:ast])
    (turn scalars.q |=(s=scalar:ast `[@tas scalar-function:ast]`[name.s f.s]))
  =/  scalar-defs=(map @tas scalar-function:ast)  (malt scalar-pairs)
  =/  dependent=(set @tas)  (aggregate-dependent scalars.q)
  ?.  =(~ (~(int in (scalar-refs predicate.q)) dependent))
    ~|("aggregate functions are not allowed in WHERE" !!)
  =/  groups=(list group-source)
    %+  turn  group-by.q
    |=  g=grouping-column:ast
    (resolve-group-source g selected scalar-defs dependent)
  =/  group-names=(list @tas)
    =<  p
    (spin groups 0 |=([* k=@ud] [(indexed-name "group" k) +(k)]))
  =/  group-items=(list selected-column:ast)
    =/  rest  groups
    =/  names  group-names
    |-  ^-  (list selected-column:ast)
    ?~  rest  ~
    ?~  names  ~
    :_  $(rest t.rest, names t.names)
    ?-  -.i.rest
      %column  (alias-column column.i.rest i.names)
      %scalar  [%selected-scalar name.i.rest `i.names]
    ==
  =/  aggregates=(list scalar:ast)
    (skim scalars.q |=(s=scalar:ast ?=(%aggregate -.f.s)))
  =/  arguments
    =/  rest  aggregates
    =/  j  0
    =|  specs=(list aggregate-spec)
    =|  items=(list selected-column:ast)
    =|  argument-scalars=(list scalar:ast)
    |-  ^-  $:  (list aggregate-spec)
                (list selected-column:ast)
                (list scalar:ast)
            ==
    ?~  rest  [(flop specs) (flop items) (flop argument-scalars)]
    ?>  ?=(%aggregate -.f.i.rest)
    =/  agg=aggregate:ast  f.i.rest
    =/  arg=@tas  (indexed-name "argument" j)
    =/  selection  (argument-selection arg argument.agg)
    %=  $
      rest   t.rest
      j      +(j)
      specs
        :_  specs
        :^  name.i.rest
            function.agg
            distinct.agg
            ?~(argument.agg ~ `arg)
      items  ?~(-.selection items [u.-.selection items])
      argument-scalars
        ?~(+.selection argument-scalars [u.+.selection argument-scalars])
    ==
  ::  the inner query: the rows to group
  =/  inner-scalars=(list scalar:ast)
    %+  weld
      (skip scalars.q |=(s=scalar:ast (~(has in dependent) name.s)))
    +>.arguments
  =/  all-columns=(list selected-column:ast)  ~[[%all %all]]
  =/  argument-items=(list selected-column:ast)  +<.arguments
  =/  inner-selected=(list selected-column:ast)
    (weld all-columns (weld group-items argument-items))
  =/  qi=query:ast
    %=  q
      scalars         inner-scalars
      group-by        ~
      having          ~
      order-by        ~
      top.select      ~
      columns.select  inner-selected
    ==
  =/  jr-i=join-return  (do-query qi named-ctes %.n)
  =.  state  server.jr-i
  =/  ctes=^named-ctes
    %+  ~(put by named-ctes)  group-relation-name
    %+  set-query-cte-relation  group-relation-name
    (group-rows jr-i group-names -.arguments)
  ::  the outer query: the groups
  =/  column-groups=(list [@tas column-ref])
    =/  rest  groups
    =/  names  group-names
    |-  ^-  (list [@tas column-ref])
    ?~  rest  ~
    ?~  names  ~
    =/  tail  $(rest t.rest, names t.names)
    ?.  ?=(%column -.i.rest)  tail
    [[i.names column.i.rest] tail]
  =/  scalar-groups=(list [@tas @tas])
    =/  rest  groups
    =/  names  group-names
    |-  ^-  (list [@tas @tas])
    ?~  rest  ~
    ?~  names  ~
    =/  tail  $(rest t.rest, names t.names)
    ?.  ?=(%scalar -.i.rest)  tail
    [[name.i.rest i.names] tail]
  =/  group-value
    |=  [name=@tas column=@tas]
    ^-  scalar:ast
    [%scalar name [%coalesce ~[[%unqualified-column column ~]]]]
  ::  the aggregates and grouped scalars read the group relation
  =/  aggregate-names=(list @tas)
    (turn aggregates |=(s=scalar:ast `@tas`name.s))
  =/  scalar-group-names=(list @tas)
    (turn scalar-groups |=([name=@tas @tas] `@tas`name))
  =/  stop=(set @tas)  (silt (weld aggregate-names scalar-group-names))
  =/  selected-scalars=(list @tas)
    %+  murn  selected
    |=  s=selected-column:ast
    ^-  (unit @tas)
    ?.(?=(%selected-scalar -.s) ~ `name.s)
  =/  roots=(set @tas)
    (~(uni in (scalar-refs having.q)) (silt selected-scalars))
  =/  needed=(set @tas)  (needed-scalars scalars.q roots stop)
  =/  aggregate-values=(list scalar:ast)
    (turn aggregates |=(s=scalar:ast (group-value name.s name.s)))
  =/  scalar-group-values=(list scalar:ast)
    (turn scalar-groups group-value)
  =/  needed-outer=(list scalar:ast)
    %+  murn  scalars.q
    |=  s=scalar:ast
    ^-  (unit scalar:ast)
    ?.  (~(has in needed) name.s)  ~
    ?:  (~(has in stop) name.s)  ~
    =/  f=scalar-function:ast
      ;;(scalar-function:ast (rewrite-group-columns f.s column-groups))
    `s(f f)
  =/  outer-scalars=(list scalar:ast)
    (weld aggregate-values (weld scalar-group-values needed-outer))
  =/  outer-selected=(list selected-column:ast)
    %+  turn  selected
    |=  s=selected-column:ast
    ^-  selected-column:ast
    ?+  -.s  s
      %all
        ~|("SELECT * is not allowed with GROUP BY or aggregates" !!)
      %all-object
        ~|("SELECT <alias>.* is not allowed with GROUP BY or aggregates" !!)
      %qualified-column
        =/  c  ;;(qualified-column:ast s)
        :+  %unqualified-column
            (group-column c column-groups)
            `(fall alias.c name.c)
      %unqualified-column
        =/  c  ;;(unqualified-column:ast s)
        :+  %unqualified-column
            (group-column c column-groups)
            `(fall alias.c name.c)
    ==
  =/  qo=query:ast
    %=  q
      from            `[%from [%cte-name group-relation-name ~] ~ ~]
      scalars         outer-scalars
      predicate
        ;;(predicate:ast (rewrite-group-columns having.q column-groups))
      group-by        ~
      having          ~
      order-by        ~
      columns.select  outer-selected
    ==
  =/  jr-o=join-return  (do-query qo ctes %.n)
  ::  the source relations of the result are those of the inner query
  %=  jr-o
    set-tables
      %+  weld  (leading-result-tables set-tables.jr-o)
      (source-set-tables set-tables.jr-i)
  ==
::
++  resolve-group-source
  ::  What a GROUP BY column groups by: a SELECT output column (an output
  ::  name first, as for ORDER BY, or an ordinal), a scalar, or a source
  ::  column
  |=  $:  g=grouping-column:ast
          selected=(list selected-column:ast)
          scalar-defs=(map @tas scalar-function:ast)
          dependent=(set @tas)
          ==
  ^-  group-source
  =/  item=(unit selected-column:ast)
    ?@  g
      ?:  (gth g (lent selected))
        ~|  "GROUP BY: column ordinal {<g>} exceeds the selected columns"
            !!
      `(snag (dec g) selected)
    ?:  ?=(qualified-column:ast g)  ~
    =/  named=(list selected-column:ast)
      %+  skim  selected
      |=(s=selected-column:ast =(`name.g (selected-output-name s)))
    ?~  named  ~
    ?^  t.named  ~|("GROUP BY: column {<name.g>} is ambiguous in SELECT" !!)
    `i.named
  =/  source=group-source
    ?~  item
      ?>  ?=(^ g)
      ?:  ?&  ?=(unqualified-column:ast g)
              (~(has by scalar-defs) name.g)
          ==
        [%scalar name.g]
      [%column g]
    ?+  -.u.item  ~|("GROUP BY: cannot group by {<u.item>}" !!)
      %qualified-column    [%column ;;(qualified-column:ast u.item)]
      %unqualified-column  [%column ;;(unqualified-column:ast u.item)]
      %selected-scalar     [%scalar name:;;(selected-scalar:ast u.item)]
    ==
  ?.  ?=(%scalar -.source)  source
  ?.  (~(has in dependent) name.source)  source
  ~|("GROUP BY: cannot group by an aggregate function" !!)
::
++  selected-output-name
  ::  The lower case output name of a SELECT column, if it has one
  |=  s=selected-column:ast
  ^-  (unit @t)
  =/  out=(unit @t)
    ?+  -.s  ~
      %qualified-column     `(fall alias.s name.s)
      %unqualified-column   `(fall alias.s name.s)
      %selected-value       alias.s
      %selected-scalar      `(fall alias.s name.s)
      %selected-cte-column  `(fall alias.s name.s)
    ==
  ?~  out  ~
  `(crip (cass (trip u.out)))
::
++  alias-column
  ::  A column reference selected under alias
  |=  [c=column-ref alias=@tas]
  ^-  selected-column:ast
  ?:  ?=(qualified-column:ast c)  c(alias `alias)
  c(alias `alias)
::
++  argument-selection
  ::  The inner query column, aliased name, of an aggregate argument, and
  ::  the scalar computing it when it is a scalar function
  |=  [name=@tas argument=(unit scalar-node:ast)]
  ^-  [(unit selected-column:ast) (unit scalar:ast)]
  ?~  argument  [~ ~]
  ::  tested by tag as an untyped noun, as +evaluate-datum tests: ?= of the
  ::  recursive scalar-function type does not compile in reasonable time
  =/  raw=*  u.argument
  ?:  ?=([%qualified-column *] raw)
    [`(alias-column ;;(qualified-column:ast raw) name) ~]
  ?:  ?=([%unqualified-column *] raw)
    [`(alias-column ;;(unqualified-column:ast raw) name) ~]
  ?:  ?=([%scalar-name @] raw)
    [`[%selected-scalar ;;(@tas +.raw) `name] ~]
  ?:  ?=([%cte-column @ @] raw)
    [`[%selected-cte-column ;;(@tas +<.raw) ;;(@tas +>.raw) `name] ~]
  ::  a dime, but not a function of no arguments
  ?:  ?&  ?=([@ @] raw)
          ?!(?=([?(%e %getutcdate %phi %pi %tau %version) ~] raw))
      ==
    [`[%selected-value ;;(dime raw) `name] ~]
  :-  `[%selected-scalar name `name]
  `[%scalar name ;;(scalar-function:ast raw)]
::
++  indexed-name
  ::  The name prefix.i, as group.0 or aggregate.1
  |=  [prefix=tape i=@ud]
  ^-  @tas
  (crip "{prefix}.{<i>}")
::
++  scalar-refs
  ::  The scalar names a scalar function, predicate, or other noun uses
  |=  n=*
  ^-  (set @tas)
  ?@  n  ~
  ?:  ?=([%scalar-name @] n)  (silt ~[`@tas`+.n])
  ::  bound before the wet +uni, which loops on a self-reference
  =/  head=(set @tas)  $(n -.n)
  =/  tail=(set @tas)  $(n +.n)
  (~(uni in head) tail)
::
++  aggregate-dependent
  ::  The aggregate scalars and the scalars using them
  |=  scalars=(list scalar:ast)
  ^-  (set @tas)
  =/  dependent  *(set @tas)
  |-  ^-  (set @tas)
  ?~  scalars  dependent
  =?  dependent  ?|  ?=(%aggregate -.f.i.scalars)
                     ?!(=(~ (~(int in (scalar-refs f.i.scalars)) dependent)))
                 ==
    (~(put in dependent) name.i.scalars)
  $(scalars t.scalars)
::
++  needed-scalars
  ::  The scalars of roots and the scalars they use, short of the scalars
  ::  of stop, which read the group relation
  |=  [scalars=(list scalar:ast) roots=(set @tas) stop=(set @tas)]
  ^-  (set @tas)
  =/  rest  (flop scalars)
  =/  needed  roots
  |-  ^-  (set @tas)
  ?~  rest  needed
  ?.  ?&  (~(has in needed) name.i.rest)
          ?!((~(has in stop) name.i.rest))
      ==
    $(rest t.rest)
  $(rest t.rest, needed (~(uni in needed) (scalar-refs f.i.rest)))
::
++  group-column
  ::  The group relation column of a grouped column reference
  |=  $:  ref=column-ref
          groups=(list [@tas column-ref])
          ==
  ^-  @tas
  =/  ref-name=@tas  (column-name ref)
  =/  hits=(list @tas)
    %+  murn  groups
    |=  [name=@tas column=column-ref]
    ^-  (unit @tas)
    ?.  =((column-name column) ref-name)  ~
    ?.  ?=(qualified-column:ast column)  `name
    ?.  ?=(qualified-column:ast ref)  `name
    ?.  .=  (normalize-qt-alias qualifier.column)
            (normalize-qt-alias qualifier.ref)
      ~
    `name
  ?~  hits
    ~|  "column {<ref-name>} must be in GROUP BY or in an aggregate function"
        !!
  ?^  t.hits  ~|("column {<ref-name>} is ambiguous in GROUP BY" !!)
  i.hits
::
++  column-name
  ::  The name of a column reference
  |=  c=column-ref
  ^-  @tas
  ?:(?=(qualified-column:ast c) name.c name.c)
::
++  rewrite-group-columns
  ::  Rewrite n so each column reference reads its group relation column
  |=  $:  n=*
          groups=(list [@tas column-ref])
          ==
  ^-  *
  ?@  n  n
  ?:  ?=([%qualified-column [%qualified-table *] @ *] n)
    [%unqualified-column (group-column ;;(qualified-column:ast n) groups) ~]
  ?:  ?=([%unqualified-column @ *] n)
    [%unqualified-column (group-column ;;(unqualified-column:ast n) groups) ~]
  [$(n -.n) $(n +.n)]
::
++  leading-result-tables
  ::  The result set-tables leading the source set-tables
  |=  set-tables=(list set-table)
  ^-  (list set-table)
  ?~  set-tables  ~
  ?^  relation-id.i.set-tables  ~
  [i.set-tables $(set-tables t.set-tables)]
::
++  group-rows
  ::  The group relation of the inner query rows: a row per group of rows of
  ::  equal group values, of the group values and the aggregate results.
  ::  Without GROUP BY all rows, even none, are one group.
  |=  $:  jr=join-return
          group-names=(list @tas)
          specs=(list aggregate-spec)
          ==
  ^-  join-return
  =/  tables=(list set-table)  (leading-result-tables set-tables.jr)
  =/  base=(unit set-table)  ?~(tables ~ `i.tables)
  ::  each wet product typed before the next wet gate sees it
  =/  per-table=(list (list group-row))
    %+  turn  tables
    |=  st=set-table
    ^-  (list group-row)
    =/  pairs=(list [@tas @ta])
      (turn columns.st |=(c=column:ast [name.c type.c]))
    =/  types=(map @tas @ta)  (malt pairs)
    (turn indexed-rows.st |=(r=indexed-row `group-row`[types data.r]))
  =/  rows=(list group-row)  (zing per-table)
  =/  groups=(map (list (unit @)) [(list (unit dime)) (list group-row)])
    %+  roll  rows
    |=  $:  r=group-row
            acc=(map (list (unit @)) [(list (unit dime)) (list group-row)])
            ==
    ^-  (map (list (unit @)) [(list (unit dime)) (list group-row)])
    =/  values=(list (unit dime))  (turn group-names (cury row-value r))
    =/  key=(list (unit @))
      (turn values |=(v=(unit dime) (bind v value-key)))
    =/  prior  (~(get by acc) key)
    %+  ~(put by acc)  key
    ?~(prior [values ~[r]] [-.u.prior [r +.u.prior]])
  =?  groups  &(=(~ group-names) =(~ groups))
    (~(put by groups) ~ [~ ~])
  =/  out-rows=(list (list [@tas dime]))
    %+  turn  ~(val by groups)
    |=  [values=(list (unit dime)) members=(list group-row)]
    ^-  (list [@tas dime])
    =/  results=(list [@tas dime])
      %+  murn  specs
      |=  a=aggregate-spec
      ^-  (unit [@tas dime])
      =/  result  (aggregate-result a members)
      ?~(result ~ `[name.a u.result])
    (weld (name-values group-names values) results)
  =/  by-type=(map (list column:ast) (list indexed-row))
    %+  roll  out-rows
    |=  $:  cells=(list [@tas dime])
            acc=(map (list column:ast) (list indexed-row))
            ==
    ^-  (map (list column:ast) (list indexed-row))
    =/  plain=(list column:ast)
      (turn cells |=([n=@tas d=dime] `column:ast`[%column n p.d 0]))
    =/  cols=(list column:ast)  (addr-columns plain)
    =/  pairs=(list [@tas @])  (turn cells |=([n=@tas d=dime] [n q.d]))
    =/  data=(map @tas @)  (malt pairs)
    (~(put by acc) cols [[%indexed-row ~ data] (~(gut by acc) cols ~)])
  =/  populated=(list set-table)
    %+  turn  ~(tap by by-type)
    |=  [cols=(list column:ast) r=(list indexed-row)]
    (group-set-table base cols r)
  =/  full=(list column:ast)
    (addr-columns (full-group-columns tables group-names specs))
  ::  a row type lacking a column is one of several: the full columns lead
  =/  group-tables=(list set-table)
    ?:  (levy populated |=(st=set-table =(columns.st full)))
      ?^(populated populated ~[(group-set-table base full ~)])
    [(group-set-table base full ~) populated]
  :*  %join-return
      server.jr
      (weld group-tables (source-set-tables set-tables.jr))
      [%unqualified-map-meta (mk-unqualified-typ-addr-lookup full)]
      ~
  ==
::
++  group-set-table
  ::  A group relation set-table, of the times of base, a source of its rows,
  ::  as a CTE's tables carry them
  |=  [base=(unit set-table) cols=(list column:ast) rows=(list indexed-row)]
  ^-  set-table
  %*  .  *set-table
    schema-tmsp   ?~(base ~ schema-tmsp.u.base)
    data-tmsp     ?~(base ~ data-tmsp.u.base)
    columns       cols
    rowcount      (lent rows)
    map-meta      [%unqualified-map-meta (mk-unqualified-typ-addr-lookup cols)]
    indexed-rows  rows
  ==
::
++  full-group-columns
  ::  Every group relation column, typed by the inner query column of its
  ::  group value or aggregate argument
  |=  $:  tables=(list set-table)
          group-names=(list @tas)
          specs=(list aggregate-spec)
          ==
  ^-  (list column:ast)
  ::  each wet product typed before the next wet gate sees it
  =/  per-table=(list (list column:ast))
    (turn tables |=(st=set-table `(list column:ast)`columns.st))
  =/  all-columns=(list column:ast)  (zing per-table)
  =/  types=(map @tas @ta)
    %+  roll  all-columns
    |=  [c=column:ast acc=(map @tas @ta)]
    ^-  (map @tas @ta)
    ?:((~(has by acc) name.c) acc (~(put by acc) name.c type.c))
  %+  weld
    %+  turn  group-names
    |=(n=@tas `column:ast`[%column n (~(gut by types) n ~.ud) 0])
  %+  turn  specs
  |=  a=aggregate-spec
  ^-  column:ast
  =/  arg=@ta  ?~(argument.a ~.ud (~(gut by types) u.argument.a ~.ud))
  [%column name.a (aggregate-aura function.a arg) 0]
::
++  row-value
  ::  The value of column name in a group row, ~ when absent
  |=  [r=group-row name=@tas]
  ^-  (unit dime)
  =/  v  (~(get by data.r) name)
  ?~  v  ~
  `[(~(got by types.r) name) u.v]
::
++  value-key
  ::  An atom equal for equal values: numbers across number systems
  |=  d=dime
  ^-  @
  ?.  (number-aura p.d)  q.d
  (number-key p.d q.d)
::
++  name-values
  ::  The present values of names
  |=  [names=(list @tas) values=(list (unit dime))]
  ^-  (list [@tas dime])
  ?~  names  ~
  ?~  values  ~
  =/  rest  $(names t.names, values t.values)
  ?~(i.values rest [[i.names u.i.values] rest])
::
++  distinct-values
  ::  Values without repeats, the first of equal values kept
  |=  values=(list dime)
  ^-  (list dime)
  =/  seen  *(set @)
  |-  ^-  (list dime)
  ?~  values  ~
  =/  key  (value-key i.values)
  ?:  (~(has in seen) key)  $(values t.values)
  [i.values $(values t.values, seen (~(put in seen) key))]
::
++  aggregate-aura
  ::  The aura of aggregate function fn of values of aura arg
  |=  [fn=aggregate-function:ast arg=@ta]
  ^-  @ta
  ?-  fn
    %count                             ~.ud
    ?(%bool-and %bool-or)              ~.f
    ?(%max %min)                       arg
    %sum                               (base-aura arg)
    ?(%avg %stdev %stdevp %var %varp)  (fall (common-aura arg ~.rd) ~.rd)
  ==
::
++  aggregate-result
  ::  Aggregate a over the rows of a group; ~ when it does not exist
  |=  [a=aggregate-spec rows=(list group-row)]
  ^-  (unit dime)
  =/  values=(list dime)
    ?~  argument.a  ~
    (murn rows (curr row-value u.argument.a))
  =?  values  distinct.a  (distinct-values values)
  ?:  ?=(%count function.a)
    `[~.ud ?~(argument.a (lent rows) (lent values))]
  ?~  values  ~
  =/  label=tape  (cuss (trip function.a))
  ::  the common aura of the values
  =/  typ=@ta
    =/  rest=(list dime)  t.values
    =/  acc=@ta  p.i.values
    |-  ^-  @ta
    ?~  rest  acc
    =/  common  (common-aura acc p.i.rest)
    ?~  common
      ~|("{label}: values of @{(trip acc)} and @{(trip p.i.rest)}" !!)
    $(rest t.rest, acc u.common)
  ?:  ?=(?(%bool-and %bool-or) function.a)
    ?.  =(~.f typ)
      ~|("{label}: requires a loobean argument, not @{(trip typ)}" !!)
    =/  yes  |=(d=dime =(%.y q.d))
    :+  ~  ~.f
    ::  widen: values is narrowed non-empty, which the wet gates recurse on
    ?:  ?=(%bool-and function.a)  (levy `(list dime)`values yes)
    (lien `(list dime)`values yes)
  ?:  ?=(?(%max %min) function.a)
    =/  rest=(list @)
      (turn `(list dime)`values |=(d=dime (convert-number p.d typ q.d)))
    =/  best=(unit @)  ~
    |-  ^-  (unit dime)
    ?~  rest  ?~(best ~ `[typ u.best])
    ?~  best  $(rest t.rest, best `i.rest)
    =/  before=?
      ?:  ?=(%min function.a)  (order-atom typ i.rest u.best)
      (order-atom typ u.best i.rest)
    $(rest t.rest, best ?:(before `i.rest best))
  ?.  (number-aura typ)
    ~|("{label}: requires a numeric argument, not @{(trip typ)}" !!)
  ?:  ?=(%sum function.a)
    =/  res=@ta  (base-aura typ)
    =/  plus  (arithmetic-gate %lus res res res)
    =/  xs=(list @)
      (turn `(list dime)`values |=(d=dime (convert-number p.d res q.d)))
    `[res (roll xs |=([v=@ acc=@] ^-(@ (plus acc v))))]
  ::  AVG, STDEV, STDEVP, VAR, VARP compute in a float of at least @rd
  =/  float=@ta  (fall (common-aura typ ~.rd) ~.rd)
  ?>  ?=(float-systems:ast float)
  =/  fo  (get-float-ops float)
  =/  xs=(list @)
    (turn `(list dime)`values |=(d=dime (convert-number p.d float q.d)))
  =/  n=@ud  (lent xs)
  =/  mean=@  (div.fo (roll xs |=([v=@ acc=@] (add.fo acc v))) (sun.fo n))
  ?:  ?=(%avg function.a)  `[float mean]
  =/  sample=?  ?=(?(%stdev %var) function.a)
  ?:  &(sample (lth n 2))  ~
  =/  squares=@
    %+  roll  xs
    |=  [v=@ acc=@]
    =/  d  (sub.fo v mean)
    (add.fo acc (mul.fo d d))
  =/  variance=@  (div.fo squares (sun.fo ?:(sample (dec n) n)))
  ?:  ?=(?(%var %varp) function.a)  `[float variance]
  `[float (sqt.fo variance)]
::
++  select-joined
  ::  Filter and project joined rows into a result set-table.
  ::
  ::  prune is given for the rows of one row type of several: the presence
  ::  of values, by the scalars absent, and the relations present (~ for a
  ::  single source).  Values absent from the row type are pruned from the
  ::  query first.  Produces ~ when no selected value is present.
  |=  $:  q=query:ast
          =named-ctes
          jr=join-return
          prune=(unit row-type-prune)
          ==
  ^-  (unit join-return)
  =/  qualifier-lookup  (mk-qualifier-lookup set-tables.jr)
  =/  selected
    %+  qualify-unqualified  (normalize-selected columns.select.q)
                             qualifier-lookup
  =/  predicate=predicate:ast
    ?~  predicate.q  ~
    (normalize-predicate predicate.q qualifier-lookup)
  =/  pruned=[(list scalar:ast) predicate:ast (list selected-column:ast)]
    ?~  prune  [scalars.q predicate selected]
    (prune-query u.prune scalars.q predicate selected)
  ::  a row type holding only hidden ORDER BY values has no selected value
  ?:  (levy +>.pruned is-order-by-selected)  ~
  =/  resolved-scalars
        %:  resolve-query-scalars(state state, bowl bowl)  -.pruned
                                                           named-ctes
                                                           qualifier-lookup
                                                           map-meta.jr
                                                           ==
  =/  filter=(unit $-(data-row ?))
    ?~  +<.pruned  ~
    :-  ~
    %:  prepare-predicate  +<.pruned
                           map-meta.jr
                           qualifier-lookup
                           named-ctes
                           resolved-scalars
                           ==
  ?~  set-tables.jr  `jr
  =.  joined-rows.i.set-tables.jr
    %+  skim  joined-rows.i.set-tables.jr
              |=(a=joined-row ?~(filter %.y ((need filter) a)))
  `(mk-query-result +>.pruned named-ctes jr %.y resolved-scalars)
::
::  +|  row types
::
::  A query's rows are of several row types when it has an outer join (a row
::  that matched nothing lacks the relations it did not match) or a source
::  is a CTE of several row types.  Each row type runs the query against
::  its own rows, with the values absent from it pruned from the query:
::  every other part of the engine then sees one row type with a fixed
::  shape, addressed as before.  The result holds one result set-table per
::  row type.
::
++  query-row-types
  ::  %.y when a query's rows may be of several row types
  |=  [f=from:ast =named-ctes]
  ^-  ?
  ?|  %+  lien  joins.f
      |=  j=joined-relation:ast
      ?=(?(%left-join %right-join %outer-join) join-type.j)
    ::
      (cte-row-types relation-id.f named-ctes)
    ::
      %+  lien  joins.f
      |=(j=joined-relation:ast (cte-row-types relation-id.j named-ctes))
  ==
::
++  cte-row-types
  ::  %.y when a relation is a CTE of several row types
  |=  [rel=relation-id:ast =named-ctes]
  ^-  ?
  =/  tables  (cte-result-tables rel named-ctes)
  ?~  tables  %.n
  (lien t.tables |=(st=set-table !=(columns.st columns.i.tables)))
::
++  cte-result-tables
  ::  The result set-tables of a CTE, which precede its source set-tables;
  ::  ~ when rel is not a CTE
  |=  [rel=relation-id:ast =named-ctes]
  ^-  (list set-table)
  ?.  ?=(%cte-name -.rel)  ~
  =/  cte-fr  (~(get by named-ctes) name.rel)
  ?~  cte-fr  ~
  =/  tables  set-tables.u.cte-fr
  |-  ^-  (list set-table)
  ?~  tables  ~
  ?^  relation-id.i.tables  ~
  [i.tables $(tables t.tables)]
::
++  do-row-type-query
  ::  A query whose rows are of several row types: rows are partitioned by
  ::  row type and each partition selected with its absent values pruned
  |=  [q=query:ast f=from:ast =named-ctes]
  ^-  join-return
  ?~  joins.f  (cte-row-type-query q f named-ctes)
  =/  jr=join-return
    (join-all(state state, bowl bowl, hidden hidden) q named-ctes)
  =.  state  server.jr
  ?~  set-tables.jr  ~|("do-row-type-query can't get here" !!)
  =/  joined=set-table  i.set-tables.jr
  =/  all-pairs=(list [qualified-table:ast @tas])
    %+  turn  column-metas.jr
    |=  cm=column-meta
    ^-  [qualified-table:ast @tas]
    :-  (normalize-qt-alias qualifier.qualified-column.cm)
        name.qualified-column.cm
  =/  all=(set [qualified-table:ast @tas])  (silt all-pairs)
  =/  lookup=qualifier-lookup  (mk-qualifier-lookup set-tables.jr)
  =/  types=(jar (set [qualified-table:ast @tas]) joined-row)
    %+  roll  joined-rows.joined
    |=  $:  r=joined-row
            acc=(jar (set [qualified-table:ast @tas]) joined-row)
            ==
    (~(add ja acc) (joined-row-shape r) r)
  =/  results=(list join-return)
    %+  murn  ~(tap by types)
    |=  [here=(set [qualified-table:ast @tas]) rows=(list joined-row)]
    ^-  (unit join-return)
    =/  here-list=(list [qualified-table:ast @tas])  ~(tap in here)
    =/  qts=(list qualified-table:ast)
      (turn here-list |=([qt=qualified-table:ast @tas] qt))
    =/  tables=(set qualified-table:ast)  (silt qts)
    %:  select-joined  q
                       named-ctes
                       (row-type-join-return jr here (flop rows))
                       `[%.n [all here lookup] `tables]
                       ==
  ?~  results
    ::  no row has a selected value present: an empty result
    =.  set-tables.jr  [joined(joined-rows ~, rowcount 0) t.set-tables.jr]
    (need (select-joined q named-ctes jr ~))
  (row-type-results results)
::
++  cte-row-type-query
  ::  A query of a CTE of several row types, without joins: each row type
  ::  runs the query against a CTE of its own rows
  |=  [q=query:ast f=from:ast =named-ctes]
  ^-  join-return
  =/  rel  relation-id.f
  ?>  ?=(%cte-name -.rel)
  =/  cte-fr  (~(got by named-ctes) name.rel)
  =/  tables  (cte-result-tables rel named-ctes)
  ?~  tables  ~|("cte-row-type-query can't get here" !!)
  =/  sources=(list set-table)  (source-set-tables set-tables.cte-fr)
  =/  types=(map (list column:ast) (list indexed-row))
    %+  roll  `(list set-table)`tables
    |=  [st=set-table acc=(map (list column:ast) (list indexed-row))]
    %+  ~(put by acc)  columns.st
    (weld (~(gut by acc) columns.st ~) indexed-rows.st)
  =/  type-cols=(list (list column:ast))  ~(tap in ~(key by types))
  =/  all-cols=(list column:ast)  (zing type-cols)
  =/  all-pairs=(list [qualified-table:ast @tas])
    (turn all-cols |=(c=column:ast [*qualified-table:ast name.c]))
  =/  all=(set [qualified-table:ast @tas])  (silt all-pairs)
  =/  results=(list join-return)
    %+  murn  ~(tap by types)
    |=  [cols=(list column:ast) rows=(list indexed-row)]
    ^-  (unit join-return)
    =/  here-pairs=(list [qualified-table:ast @tas])
      (turn cols |=(c=column:ast [*qualified-table:ast name.c]))
    =/  here=(set [qualified-table:ast @tas])  (silt here-pairs)
    =/  pruned
      %:  prune-query  [%.y [all here *qualifier-lookup] ~]
                       scalars.q
                       predicate.q
                       columns.select.q
                       ==
    ?:  (levy +>.pruned is-order-by-selected)  ~
    =/  st=set-table
      %=  i.tables
        columns       cols
        indexed-rows  rows
        rowcount      (lent rows)
      ==
    =/  type-cte=full-relation
      %+  set-query-cte-relation  name.rel
      [%join-return state [st sources] *map-meta ~]
    =/  type-q=query:ast
      q(scalars -.pruned, predicate +<.pruned, columns.select +>.pruned)
    `(do-query type-q (~(put by named-ctes) name.rel type-cte) %.n)
  ?^  results  (row-type-results results)
  ::  no row has a selected value present: an empty result
  =/  empty=set-table  i.tables(indexed-rows ~, rowcount 0)
  [%join-return state [empty sources] map-meta.cte-fr column-metas.cte-fr]
::
++  row-type-results
  ::  One join-return of the results of several row types
  |=  results=(list join-return)
  ^-  join-return
  ?~  results  ~|("row-type-results can't get here" !!)
  =/  heads=(list set-table)
    %+  murn  `(list join-return)`results
    |=(r=join-return ?~(set-tables.r ~ `i.set-tables.r))
  i.results(set-tables (weld heads (source-set-tables set-tables.i.results)))
::
++  joined-row-shape
  ::  The row type of a joined row: the columns of its relations
  |=  row=joined-row
  ^-  (set [qualified-table:ast @tas])
  %+  roll  ~(tap by data.row)
  |=  $:  [qt=qualified-table:ast cols=(map @tas @)]
          shape=(set [qualified-table:ast @tas])
          ==
  ^-  (set [qualified-table:ast @tas])
  =/  nqt  (normalize-qt-alias qt)
  =/  names=(list @tas)  ~(tap in ~(key by cols))
  =/  pairs=(list [qualified-table:ast @tas])
    (turn names |=(c=@tas [nqt c]))
  (~(gas in shape) pairs)
::
++  row-type-join-return
  ::  The join-return of the joined rows of one row type, addressed by it
  |=  $:  jr=join-return
          here=(set [qualified-table:ast @tas])
          rows=(list joined-row)
          ==
  ^-  join-return
  ?~  set-tables.jr  ~|("row-type-join-return can't get here" !!)
  ?~  rows  ~|("row-type-join-return can't get here" !!)
  =/  metas=(list column-meta)
    %+  murn  column-metas.jr
    |=  cm=column-meta
    ^-  (unit column-meta)
    =/  qt    qualifier.qualified-column.cm
    =/  name  name.qualified-column.cm
    ?.  (~(has in here) [(normalize-qt-alias qt) name])  ~
    `cm(addr (calc-joined-addr data.i.rows qt name))
  =/  =map-meta
    :-  %qualified-map-meta
    %+  roll  metas
    |=  [cm=column-meta mm=(mip:mip qualifier @tas typ-addr)]
    %^  ~(put bi:mip mm)  qualifier.qualified-column.cm
                          name.qualified-column.cm
                          [type.cm addr.cm]
  =/  joined=set-table  i.set-tables.jr
  :*  %join-return
      server.jr
      [joined(joined-rows rows, rowcount (lent rows)) t.set-tables.jr]
      map-meta
      metas
      ==
::
++  row-presence
  ::  The presence in a row type of a datum: [~ %.y] present, [~ %.n] a
  ::  value of the query absent from the row type, ~ not a column or scalar.
  ::  Crashes on a column of no relation of the query.  by-name matches
  ::  columns by name alone, for a single source.
  |=  $:  by-name=?
          all=(set [qualified-table:ast @tas])
          here=(set [qualified-table:ast @tas])
          lookup=qualifier-lookup
          absent-scalars=(set @tas)
          ==
  |=  d=*
  ^-  (unit ?)
  ?:  ?=(scalar-name:ast d)  `!(~(has in absent-scalars) name.d)
  =/  key=(unit [qualified-table:ast @tas])
    ?:  ?=(qualified-column:ast d)
      ?:  by-name  `[*qualified-table:ast name.d]
      `[(normalize-qt-alias qualifier.d) name.d]
    ?.  ?=(unqualified-column:ast d)  ~
    ?:  by-name  `[*qualified-table:ast name.d]
    =/  qts  (~(gut by lookup) name.d ~)
    ?~  qts  ~|("column {<name.d>} does not exist" !!)
    `[(normalize-qt-alias i.qts) name.d]
  ?~  key  ~
  ?:  (~(has in here) u.key)  `%.y
  ?:  (~(has in all) u.key)  `%.n
  ~|("column {<+.u.key>} does not exist" !!)
::
++  prune-query
  ::  Remove from a query's scalars, predicate, and selected columns the
  ::  values absent from a row type.
  |=  $:  prune=row-type-prune
          scalars=(list scalar:ast)
          =predicate:ast
          selected=(list selected-column:ast)
          ==
  ^-  [(list scalar:ast) predicate:ast (list selected-column:ast)]
  =/  presence
    |=  absent=(set @tas)
    %:  row-presence  by-name.prune
                      all.shape.prune
                      here.shape.prune
                      lookup.shape.prune
                      absent
                      ==
  =/  kept=[(list scalar:ast) (set @tas)]  (prune-scalars scalars presence)
  =/  present=$-(* (unit ?))  (presence +.kept)
  :+  -.kept
      (prune-predicate predicate present)
      (prune-selected selected present tables.prune)
::
++  true-predicate
  ::  A predicate always true
  `predicate:ast`[%eq [[%ud 1] ~ ~] [[%ud 1] ~ ~]]
::
++  false-predicate
  ::  A predicate always false
  `predicate:ast`[%eq [[%ud 0] ~ ~] [[%ud 1] ~ ~]]
::
++  prune-predicate
  ::  Settle each predicate leaf over a value absent from a row type: a
  ::  comparison with an absent operand is false, EXISTS is constant, and
  ::  EQUIV of two absent operands is true.  EQUIV of present operands is =.
  |=  [p=predicate:ast present=$-(* (unit ?))]
  ^-  predicate:ast
  ?~  p  ~
  =/  operand
    |=  t=predicate:ast
    ^-  (unit ?)
    ?~  t  ~
    (present n.t)
  ?+  n.p  p
    ?(%and %or)  [n.p $(p l.p) $(p r.p)]
    %not         [%not $(p l.p) ~]
  ::
    ?(%exists %not-exists)
      =/  d  (operand l.p)
      ?~  d  p
      ?:  =(u.d =(%exists n.p))  true-predicate
      false-predicate
  ::
    ?(%equiv %not-equiv)
      =/  l  (operand l.p)
      =/  r  (operand r.p)
      ?:  &(!=([~ %.n] l) !=([~ %.n] r))
        ?:  =(%equiv n.p)  [%eq l.p r.p]
        [%not [%eq l.p r.p] ~]
      =/  equiv=?  &(=([~ %.n] l) =([~ %.n] r))
      ?:  =(equiv =(%equiv n.p))  true-predicate
      false-predicate
  ::
    ?(%between %not-between %eq %neq %gt %gte %lt %lte %in %not-in)
      ?:  (predicate-absent p present)  false-predicate
      p
  ==
::
++  predicate-absent
  ::  %.y when any datum of a predicate is absent
  |=  [p=predicate:ast present=$-(* (unit ?))]
  ^-  ?
  ?~  p  %.n
  ?|  =([~ %.n] (present n.p))
      $(p l.p)
      $(p r.p)
  ==
::
++  prune-scalars
  ::  Drop the scalars absent from a row type, in order, so a scalar of an
  ::  absent scalar is absent; produce the names of those dropped.
  |=  $:  scalars=(list scalar:ast)
          presence=$-((set @tas) $-(* (unit ?)))
          ==
  ^-  [(list scalar:ast) (set @tas)]
  =/  absent  *(set @tas)
  =/  out  *(list scalar:ast)
  |-
  ?~  scalars  [(flop out) absent]
  =/  f  (prune-scalar-node f.i.scalars (presence absent))
  ?~  f
    $(scalars t.scalars, absent (~(put in absent) name.i.scalars))
  %=  $
    scalars  t.scalars
    out      [i.scalars(f ;;(scalar-function:ast u.f)) out]
  ==
::
++  prune-scalar-node
  ::  A scalar node is absent when any value it uses is absent, except that
  ::  COALESCE keeps its present arguments and is absent only when all are.
  ::  IF and CASE conditions are pruned as predicates.
  |=  [n=* present=$-(* (unit ?))]
  ^-  (unit *)
  ?@  n  `n
  =/  d  (present n)
  ?^  d  ?:(u.d `n ~)
  ::  test the tag alone: the node types are recursive
  ?:  ?=([%coalesce *] n)
    =/  c  ;;(coalesce:ast n)
    =/  kept=(list *)
      (murn `(list *)`data.c |=(a=* (prune-scalar-node a present)))
    ?~  kept  ~
    `[%coalesce kept]
  ?:  ?=([%if-then-else *] n)
    =/  c  ;;(if-then-else:ast n)
    =/  then  $(n then.c)
    ?~  then  ~
    =/  else  $(n else.c)
    ?~  else  ~
    `[%if-then-else (prune-predicate if.c present) u.then u.else]
  ?:  ?=([%case *] n)
    =/  c  ;;(case:ast n)
    =/  target=(unit (unit *))
      ?~  target.c  `~
      =/  t  $(n u.target.c)
      ?~  t  ~
      ``u.t
    ?~  target  ~
    =/  else=(unit (unit *))
      ?~  else.c  `~
      =/  e  $(n u.else.c)
      ?~  e  ~
      ``u.e
    ?~  else  ~
    =/  cases=(unit (list *))
      =/  rest=(list case-when-then:ast)  cases.c
      =|  out=(list *)
      |-  ^-  (unit (list *))
      ?~  rest  `(flop out)
      =/  then  (prune-scalar-node then.i.rest present)
      ?~  then  ~
      =/  when=(unit *)
        ?~  target.c
          `(prune-predicate ;;(predicate:ast when.i.rest) present)
        (prune-scalar-node when.i.rest present)
      ?~  when  ~
      $(rest t.rest, out [[%case-when-then u.when u.then] out])
    ?~  cases  ~
    `[%case u.target u.cases u.else]
  =/  h  $(n -.n)
  ?~  h  ~
  =/  t  $(n +.n)
  ?~  t  ~
  `[u.h u.t]
::
++  prune-selected
  ::  Drop the selected columns and scalars absent from a row type, and the
  ::  <alias>.* of relations absent from it
  |=  $:  selected=(list selected-column:ast)
          present=$-(* (unit ?))
          tables=(unit (set qualified-table:ast))
          ==
  ^-  (list selected-column:ast)
  %+  skim  selected
  |=  s=selected-column:ast
  ?:  ?=(selected-scalar:ast s)
    !=([~ %.n] (present [%scalar-name name.s]))
  ?:  ?=(selected-all-table:ast s)
    ?~  tables  %.y
    (~(has in u.tables) (normalize-qt-alias qualified-table.s))
  !=([~ %.n] (present s))
::
++  do-set-query
  ::  Apply set operations left to right.  The running rows carry their row
  ::  type; out-cols is the running output row type, which division changes.
  |=  [sq=set-query:ast =named-ctes]
  ^-  join-return
  =/  last=query:ast  (last-set-query sq)
  ?^  top.select.last
    ~|("TOP is not allowed on the last query of a set operation" !!)
  =/  head-jr  (set-query-operand head.sq named-ctes)
  ?~  set-tables.head-jr          ~|("do-set-query can't get here" !!)
  =.  state                       server.head-jr
  =/  result-st=set-table         i.set-tables.head-jr
  =/  out-cols=(list column:ast)  columns.result-st
  =/  has-union                   (set-query-has-union sq)
  =.  out-cols                    ?:  has-union
                                    (check-output-names "UNION" out-cols)
                                  out-cols
  =/  rows=(set set-op-row)
    (set-op-operand-rows set-tables.head-jr)
  =/  sources=(list set-table)  (source-set-tables set-tables.head-jr)
  =/  rest                      tail.sq
  |-
  ?~  rest
    =/  result-tables
      (set-op-result-tables result-st out-cols ~(tap in rows))
    =/  out-metas
      %+  turn  out-cols
      |=  c=column:ast
      [[%qualified-column *qualified-table:ast name.c ~] type.c addr.c]
    :*  %join-return
        state
        (weld result-tables sources)
        [%unqualified-map-meta (mk-unqualified-typ-addr-lookup out-cols)]
        out-metas
        ==
  =/  next-jr  (set-query-operand query.i.rest named-ctes)
  ?~  set-tables.next-jr          ~|("do-set-query can't get here" !!)
  =.  state                       server.next-jr
  =/  next-cols=(list column:ast)  columns.i.set-tables.next-jr
  =.  next-cols  ?:  has-union  (check-output-names "UNION" next-cols)
                 next-cols
  =/  applied
    %:  apply-row-set-op  op.i.rest
                          out-cols
                          rows
                          next-cols
                          (set-op-operand-rows set-tables.next-jr)
                          ==
  %=  $
    out-cols  -.applied
    rows      +.applied
    sources   (weld sources (source-set-tables set-tables.next-jr))
    rest      t.rest
  ==
::
++  source-set-tables
  ::  The set-tables from the first source set-table on, dropping the result
  ::  set-tables that lead them
  |=  set-tables=(list set-table)
  ^-  (list set-table)
  ?~  set-tables  ~
  ?~  relation-id.i.set-tables
    $(set-tables t.set-tables)
  set-tables
::
++  set-query-has-union
  ::  %.y when a set query has a UNION operation
  |=  sq=set-query:ast
  ^-  ?
  %+  lien  tail.sq
  |=  item=[op=set-op:ast =query:ast]
  =(%union op.item)
::
++  project-set-query-operand
  ::  Project the rows of a set operation operand to its SELECT, unless they
  ::  are already projected or need no projection
  |=  [q=query:ast =named-ctes jr=join-return]
  ^-  join-return
  ?~  from.q
    jr
  ::  a grouped query is projected by +do-grouped-query
  ?:  (grouped-query q)  jr
  =/  f  (normalize-from u.from.q)
  ::  rows of several row types are projected per row type by +do-query
  ?:  (query-row-types f named-ctes)
    jr
  ?^  joins.f
    jr
  =/  selected  (normalize-selected columns.select.q)
  ?:  (selected-needs-materialization selected)
    jr
  ?:  (selected-preserves-source selected)
    jr
  =/  qualifier-lookup  (mk-qualifier-lookup set-tables.jr)
  =/  resolved-scalars
        %:  resolve-query-scalars(state state, bowl bowl)  scalars.q
                                                           named-ctes
                                                           qualifier-lookup
                                                           map-meta.jr
                                                           ==
  (mk-query-result selected named-ctes jr %.n resolved-scalars)
::
++  selected-preserves-source
  ::  %.y when the SELECT is only * and <alias>.*, so the source rows are
  ::  the result rows
  |=  selected=(list selected-column:ast)
  ^-  ?
  |-
  ?~  selected  %.y
  ?:  ?=(selected-all:ast i.selected)
    $(selected t.selected)
  ?:  ?=(selected-all-table:ast i.selected)
    $(selected t.selected)
  %.n
::
++  check-output-names
  ::  Crash on a duplicate output column name.  label names the set
  ::  operation requiring unique names.
  |=  [label=tape columns=(list column:ast)]
  ^-  (list column:ast)
  =/  seen  *(map @tas ~)
  =/  all-columns  columns
  |-
  ?~  columns  all-columns
  ?:  (~(has by seen) name.i.columns)
    ~|  "SET-QUERY {label}: duplicate output column ".
        "{<name.i.columns>} in SELECT"
        !!
  %=  $
    columns  t.columns
    seen     (~(put by seen) name.i.columns ~)
  ==
::
++  set-op-operand-rows
  ::  Rows of a set operation operand, identified by row type and data.
  ::
  ::  The operand's result set-tables precede its source set-tables.
  ::  Primary keys are dropped, and data is reduced to the row type's columns
  ::  (a CTE row keeps its source columns): equal column values from
  ::  different source rows are one row.
  |=  set-tables=(list set-table)
  ^-  (set set-op-row)
  =/  rows  *(set set-op-row)
  |-
  ?~  set-tables  rows
  ?^  relation-id.i.set-tables  rows
  =/  cols=(list column:ast)  columns.i.set-tables
  ::  data keys of cols; a repeated name is keyed as in +materialize-cte-row
  =/  keys=(list @tas)
    =/  counts  *(map @tas @ud)
    =/  remaining  cols
    |-  ^-  (list @tas)
    ?~  remaining  ~
    =/  count  (~(gut by counts) name.i.remaining 0)
    :-  (output-cell-key name.i.remaining count)
    %=  $
      remaining  t.remaining
      counts     (~(put by counts) name.i.remaining +(count))
    ==
  =/  width  (lent keys)
  %=  $
    set-tables  t.set-tables
    rows
      %-  ~(gas in rows)
      %+  turn  indexed-rows.i.set-tables
      |=  row=indexed-row
      ^-  set-op-row
      ?:  =(width ~(wyt by data.row))
        [cols row(key ~)]
      =/  data=(map @tas @)
        %-  malt
        %+  murn  keys
        |=  key=@tas
        ^-  (unit [@tas @])
        =/  value  (~(get by data.row) key)
        ?~  value  ~
        `[key u.value]
      [cols [%indexed-row ~ data]]
  ==
::
++  apply-row-set-op
  ::  Apply one set operation to the running left rows and the right operand
  ::  rows, producing the output row type and rows.  Only division changes
  ::  the output row type.
  |=  $:  op=set-op:ast
          left-cols=(list column:ast)
          left=(set set-op-row)
          right-cols=(list column:ast)
          right=(set set-op-row)
          ==
  ^-  [(list column:ast) (set set-op-row)]
  ?-  op
    %union                  [left-cols (~(uni in left) right)]
    %except                 [left-cols (~(dif in left) right)]
    %intersect              [left-cols (~(int in left) right)]
    %divided-by             (divide-rows %.n left-cols left right-cols right)
    %divide-with-remainder  (divide-rows %.y left-cols left right-cols right)
  ==
::
++  divide-rows
  ::  Relational division of dividend rows by divisor rows.
  ::
  ::  Each dividend row type is divided by each divisor row type whose column
  ::  names it contains, columns matched by name and aura.  The quotient
  ::  columns are the remaining dividend columns, in dividend order.  An
  ::  empty operand has one row type, its SELECT output.
  ::
  ::  remainder=%.n is exact division, DIVIDED BY: a quotient row is paired
  ::  with every divisor row and nothing else.  remainder=%.y is DIVIDED BY
  ::  WITH REMAINDER: other pairings are allowed.
  ::
  ::  Returns the output row type, which is the quotient of the left row type
  ::  when the dividend has one, and the quotient rows.
  |=  $:  remainder=?
          dividend-cols=(list column:ast)
          dividend=(set set-op-row)
          divisor-cols=(list column:ast)
          divisor=(set set-op-row)
          ==
  ^-  [(list column:ast) (set set-op-row)]
  =/  label=tape  ?:(remainder "DIVIDED BY WITH REMAINDER" "DIVIDED BY")
  =/  dividend-types  (row-types label dividend-cols dividend)
  =/  divisor-types   (row-types label divisor-cols divisor)
  =/  dividend-heads=(list (list column:ast))
    ~(tap in ~(key by dividend-types))
  =/  divisor-heads=(list (list column:ast))
    ~(tap in ~(key by divisor-types))
  =/  lost=(list (list column:ast))
    %+  skip  divisor-heads
    |=(s=(list column:ast) (lien dividend-heads (cury names-within s)))
  ?^  lost
    ~|  "SET-QUERY {label}: divisor columns {<(column-names i.lost)>} ".
        "not in dividend"
        !!
  =/  pairs=(list [t=(list column:ast) s=(list column:ast)])
    %-  zing
    %+  turn  dividend-heads
    |=  t=(list column:ast)
    ^-  (list [t=(list column:ast) s=(list column:ast)])
    =/  divisors=(list (list column:ast))
      (skim divisor-heads (curr names-within t))
    ?~  divisors
      ~|  "SET-QUERY {label}: no divisor for dividend columns ".
          "{<(column-names t)>}"
          !!
    =/  t-pairs=(list [t=(list column:ast) s=(list column:ast)])
      (turn `(list (list column:ast))`divisors (lead t))
    t-pairs
  %+  roll  pairs
  |=  $:  pair=[t=(list column:ast) s=(list column:ast)]
          out=[cols=(list column:ast) rows=(set set-op-row)]
          ==
  ^-  [cols=(list column:ast) rows=(set set-op-row)]
  =/  quotient
    %:  divide-row-type  label
                         remainder
                         t.pair
                         (~(get ja dividend-types) t.pair)
                         s.pair
                         (~(get ja divisor-types) s.pair)
                         ==
  :-  ?:(|(=(~ cols.out) =(t.pair dividend-cols)) -.quotient cols.out)
      (~(uni in rows.out) +.quotient)
::
++  divide-row-type
  ::  Divide the rows of dividend row type t by the rows of divisor row type
  ::  s, whose column names are all in t.
  ::
  ::  One pass over the dividend counts, per quotient row, the divisor rows it
  ::  is paired with and whether it is paired with anything else.  Dividend
  ::  rows are distinct and t is the quotient columns plus s, so a pairing is
  ::  counted once.  An empty divisor needs no special case: under exact
  ::  division every quotient row has an extra pairing; with remainder every
  ::  quotient row is paired with all zero divisor rows.
  ::
  ::  O(n log n) in dividend and divisor rows; no cross product.
  |=  $:  label=tape
          remainder=?
          t=(list column:ast)
          dividend=(list (map @tas @))
          s=(list column:ast)
          divisor=(list (map @tas @))
          ==
  ^-  [(list column:ast) (set set-op-row)]
  =/  mismatched=(list column:ast)
    %+  skip  s
    |=  c=column:ast
    (lien t |=(d=column:ast &(=(name.c name.d) =(type.c type.d))))
  ?^  mismatched
    =/  found=(list column:ast)
      (skim t |=(d=column:ast =(name.i.mismatched name.d)))
    ?>  ?=(^ found)
    ~|  "SET-QUERY {label}: column {<name.i.mismatched>} is ".
        "@{(trip type.i.mismatched)} in divisor, ".
        "@{(trip type.i.found)} in dividend"
        !!
  =/  quotient-cols=(list column:ast)
    (skip t |=(c=column:ast (lien s |=(d=column:ast =(name.c name.d)))))
  ?~  quotient-cols
    ~|  "SET-QUERY {label}: divisor columns {<(column-names s)>} ".
        "leave no quotient columns"
        !!
  =/  divisor-keys=(set (list @))  (silt (turn divisor (cury row-values s)))
  =/  needed=@ud  ~(wyt in divisor-keys)
  =/  counts=(map (list @) [data=(map @tas @) hits=@ud extra=?])
    %+  roll  dividend
    |=  $:  data=(map @tas @)
            acc=(map (list @) [data=(map @tas @) hits=@ud extra=?])
            ==
    =/  quotient-key=(list @)  (row-values quotient-cols data)
    =/  hit=?  (~(has in divisor-keys) (row-values s data))
    =/  prior  (~(get by acc) quotient-key)
    %+  ~(put by acc)  quotient-key
    ?~  prior
      =/  quotient-data=(map @tas @)
        %-  malt
        %+  turn  `(list column:ast)`quotient-cols
        |=(c=column:ast [name.c (~(got by data) name.c)])
      [quotient-data ?:(hit 1 0) !hit]
    :+  data.u.prior
        ?:(hit +(hits.u.prior) hits.u.prior)
        |(extra.u.prior !hit)
  =/  out-cols=(list column:ast)  (addr-columns quotient-cols)
  :-  out-cols
  %-  silt
  %+  murn  ~(val by counts)
  |=  [data=(map @tas @) hits=@ud extra=?]
  ^-  (unit set-op-row)
  ?.  =(needed hits)  ~
  ?:  &(extra !remainder)  ~
  `[out-cols [%indexed-row ~ data]]
::
++  row-types
  ::  Group set operation rows by row type, rejecting duplicate output column
  ::  names.  An empty operand has one row type, cols, its SELECT output.
  |=  $:  label=tape
          cols=(list column:ast)
          rows=(set set-op-row)
          ==
  ^-  (jar (list column:ast) (map @tas @))
  =/  types=(jar (list column:ast) (map @tas @))
    ?~  rows  (malt ~[[cols ~]])
    %-  ~(rep in `(set set-op-row)`rows)
    |=  [row=set-op-row acc=(jar (list column:ast) (map @tas @))]
    (~(add ja acc) columns.row data.indexed-row.row)
  ::  crashes on a duplicate output column name
  =/  checked=(list (list column:ast))
    (turn ~(tap in ~(key by types)) (cury check-output-names label))
  types
::
++  row-values
  ::  Values of the cols columns of a row, in cols order: a hash key for
  ::  matching rows on those columns.
  |=  [cols=(list column:ast) data=(map @tas @)]
  ^-  (list @)
  %+  turn  cols
  |=  c=column:ast
  ~|  "row-values: column {<name.c>} not in row"
      (~(got by data) name.c)
::
++  names-within
  ::  %.y when every column name of inner is a column name of outer
  |=  [inner=(list column:ast) outer=(list column:ast)]
  ^-  ?
  %+  levy  inner
  |=(c=column:ast (lien outer |=(d=column:ast =(name.c name.d))))
::
++  column-names
  ::  The names of columns
  |=  cols=(list column:ast)
  ^-  (list @tas)
  (turn cols |=(c=column:ast name.c))
::
++  set-op-result-tables
  ::  The result set-tables of set operation rows: one set-table when every
  ::  row has the out-cols columns, else a set-table per row
  |=  $:  base=set-table
          out-cols=(list column:ast)
          rows=(list set-op-row)
          ==
  ^-  (list set-table)
  ?~  rows
    =.  columns.base       out-cols
    =.  relation-id.base   ~
    =.  pri-indx.base      ~
    =.  indexed-rows.base  ~
    =.  rowcount.base      0
    ~[base]
  ?:  (same-set-op-columns out-cols rows)
    =.  columns.base       out-cols
    =.  relation-id.base   ~
    =.  pri-indx.base      ~
    =.  indexed-rows.base
      %+  turn  rows
      |=  row=set-op-row
      +.row
    =.  rowcount.base      (lent indexed-rows.base)
    =.  pri-indexed.base   *(tree [(list @) (map @tas @)])
    ~[base]
  (set-op-result-tables-loop base rows ~)
::
++  same-set-op-columns
  ::  %.y when every set operation row has the columns cols
  |=  [cols=(list column:ast) rows=(list set-op-row)]
  ^-  ?
  |-
  ?~  rows  %.y
  ?.  =(cols -.i.rows)
    %.n
  $(rows t.rows)
::
++  set-op-result-tables-loop
  ::  A single-row result set-table of base per set operation row, in order
  |=  $:  base=set-table
          rows=(list set-op-row)
          out=(list set-table)
          ==
  ^-  (list set-table)
  ?~  rows
    (flop out)
  =/  st  base
  =.  columns.st       -.i.rows
  =.  relation-id.st   ~
  =.  pri-indx.st      ~
  =.  indexed-rows.st  ~[+.i.rows]
  =.  rowcount.st      1
  =.  pri-indexed.st   *(tree [(list @) (map @tas @)])
  $(rows t.rows, out [st out])
::
++  select-results
  ::  The results of a SELECT: the action, result relations, server time,
  ::  the schema and data times of each source relation not a CTE, and the
  ::  row count
  |=  [=named-ctes =join-return]
  ^-  (list result:ast)
  =/  out  *(list (list result:ast))
  =/  ctes=(list set-table)
        (zing (turn ~(val by named-ctes) |=(a=full-relation set-tables.a)))
  =/  raw  %+  sort  %~  tap  in
                              %^  fold  (weld set-tables.join-return ctes)
                                        *(set [qualified-table:ast @da @da])
                                        pick-from-object
                     order-results
  ?~  set-tables.join-return  ~|("select-results can't get here" !!)
  =/  relations=(list relation)  (result-relations set-tables.join-return)
  =/  count=@ud  (result-row-count relations)
  |-
  ?~  raw  ?~  out
             :~  [%action 'SELECT']
                 [%relations relations]
                 [%server-time now.bowl]
                 [%schema-time created-tmsp:(~(got by server.join-return) %sys)]
                 [%data-time created-tmsp:(~(got by server.join-return) %sys)]
                 [%vector-count count]
                 ==
    %-  zing  :~  :~  [%action 'SELECT']
                      [%relations relations]
                      [%server-time now.bowl]
                      ==
                  `(list result:ast)`(zing out)
                  :~  [%vector-count count]
                      ==
                  ==
  ?:  (~(has by named-ctes) name.-.i.raw)
    $(raw t.raw)
  %=  $
    raw  t.raw
    out  :-  :~  [%relation-name (qualified-table-to-cord -.i.raw)]
                 [%schema-time +<.i.raw]
                 [%data-time +>.i.raw]
                 ==
             out
  ==
::
++  result-relations
  ::  The result relation of the result set-tables, those of no relation-id
  |=  set-tables=(list set-table)
  ^-  (list relation)
  =/  result-tables
    %+  skim  set-tables
    |=  st=set-table
    ?=(~ relation-id.st)
  ?~  result-tables  ~
  ~[(set-tables-relation [i.result-tables t.result-tables])]
::
++  result-row-count
  ::  The total row count of relations
  |=  relations=(list relation)
  ^-  @ud
  ?~  relations  0
  (add (lent data-rows.i.relations) $(relations t.relations))
::
++  set-tables-relation
  ::  One relation of set-tables, each row indexed to its set-table's column
  ::  format, set-tables of the same columns sharing a format
  |=  set-tables=(lest set-table)
  ^-  relation
  =/  first=set-table  i.set-tables
  =/  formats  *(list (lest $%(column:ast qualified-column:ast)))
  =/  rows  *(list [columns-index=@ud =data-row:ast])
  =/  remaining=(list set-table)  set-tables
  |-
  ?~  remaining
    ?~  formats  ~|("set-tables-relation: no columns" !!)
    :*  %relation
        relation-id.first
        [i.formats t.formats]
        pri-indx.first
        ordered.first
        pri-indexed.first
        rows
        ==
  =/  st=set-table  i.remaining
  ?~  columns.st  ~|("set-tables-relation: no columns" !!)
  =/  format  ^-  (lest $%(column:ast qualified-column:ast))
    [i.columns.st t.columns.st]
  =/  found  (relation-format-index format formats)
  =/  format-index=@ud  ?~(found (lent formats) u.found)
  =.  formats  ?~(found (snoc formats format) formats)
  =/  st-rows=(list data-row:ast)
    ?~  joined-rows.st
      ;;((list data-row:ast) indexed-rows.st)
    ;;((list data-row:ast) joined-rows.st)
  %=  $
    remaining  t.remaining
    formats    formats
    rows
      %+  weld  rows
      %+  turn  st-rows
      |=(row=data-row:ast [format-index row])
  ==
::
++  relation-format-index
  ::  The index of format in formats, ~ when absent
  |=  $:  format=(lest $%(column:ast qualified-column:ast))
          formats=(list (lest $%(column:ast qualified-column:ast)))
          ==
  ^-  (unit @ud)
  =/  index  0
  |-
  ?~  formats  ~
  ?:  =(format i.formats)  `index
  $(formats t.formats, index +(index))
::
::  +|  order by
::
++  order-by-plan
  ::  Append to the SELECT of q a hidden output column for each ORDER BY
  ::  column, so every query path carries the sort values through its
  ::  projection, and produce the sort specs of the result.
  ::
  ::  An ORDER BY column names a SELECT output (an alias first), a SCALARS
  ::  scalar, or a source column, selected or not.  An ordinal at or past *
  ::  or t.* is resolved against the shown result columns instead.
  |=  q=query:ast
  ^-  [query:ast (list sort-spec)]
  ?~  order-by.q  [q ~]
  =/  selected=(list selected-column:ast)  columns.select.q
  =/  scalar-names=(set @tas)
    (silt (turn scalars.q |=(s=scalar:ast name.s)))
  =/  planned=(list [(unit selected-column:ast) sort-spec])
    %+  spun  `(list ordering-column:ast)`order-by.q
    |=  [oc=ordering-column:ast i=@ud]
    ^-  [[(unit selected-column:ast) sort-spec] @ud]
    =/  alias=@t  (order-by-alias i)
    =/  hidden=(unit selected-column:ast)
      %:  order-by-selected  column.oc
                             selected
                             scalar-names
                             alias
                             ==
    =/  key=sort-key
      ?~  hidden
        ?>  ?=(@ column.oc)
        [%ordinal column.oc]
      [%name alias]
    [[hidden [key ascending.oc]] +(i)]
  =/  hidden=(list selected-column:ast)
    (murn planned |=([s=(unit selected-column:ast) *] s))
  :_  (turn planned |=([* s=sort-spec] s))
  q(columns.select (weld selected hidden))
::
++  order-by-selected
  ::  The hidden output column, aliased alias, carrying an ORDER BY column;
  ::  ~ for an ordinal at or past * or t.*
  |=  $:  column=grouping-column:ast
          selected=(list selected-column:ast)
          scalar-names=(set @tas)
          alias=@t
          ==
  ^-  (unit selected-column:ast)
  ?@  column
    ?:  =(0 column)  ~|("ORDER BY: column ordinal must be 1 or greater" !!)
    =/  n  1
    |-  ^-  (unit selected-column:ast)
    ?~  selected
      ~|  "ORDER BY: column ordinal {<column>} exceeds the selected columns"
          !!
    ?:  ?=(?(%all %all-object) -.i.selected)  ~
    ?:  =(n column)  `(hide-selected i.selected alias)
    $(selected t.selected, n +(n))
  ?:  ?=(qualified-column:ast column)  `column(alias `alias)
  ?^  alias.column
    ~|  "ORDER BY: unresolved column {<(need alias.column)>}.{<name.column>}"
        !!
  =/  named=(list selected-column:ast)
    %+  skim  selected
    |=  s=selected-column:ast
    ^-  ?
    =/  out=(unit @t)
      ?+  -.s  ~
        %qualified-column     alias.s
        %unqualified-column   alias.s
        %selected-value       alias.s
        %selected-scalar      `(fall alias.s name.s)
        %selected-cte-column  `(fall alias.s name.s)
      ==
    ?~  out  %.n
    =(name.column (crip (cass (trip u.out))))
  ?^  named
    ?^  t.named
      ~|("ORDER BY: column {<name.column>} is ambiguous in SELECT" !!)
    `(hide-selected i.named alias)
  ?:  (~(has in scalar-names) name.column)
    `[%selected-scalar name.column `alias]
  `column(alias `alias)
::
++  hide-selected
  ::  A SELECT column as the hidden output column alias
  |=  [s=selected-column:ast alias=@t]
  ^-  selected-column:ast
  ?+  -.s  ~|("ORDER BY: cannot order by {<s>}" !!)
    %qualified-column     s(alias `alias)
    %unqualified-column   s(alias `alias)
    %selected-scalar      s(alias `alias)
    %selected-cte-column  s(alias `alias)
    %selected-value       s(alias `alias)
  ==
::
++  last-set-query
  ::  The last query of a set query
  |=  sq=set-query:ast
  ^-  query:ast
  ?~(tail.sq head.sq query:(rear tail.sq))
::
++  set-query-sort-specs
  ::  The sort specs of a set query, from the ORDER BY of its last query,
  ::  over the output columns of the combined result
  |=  sq=set-query:ast
  ^-  (list sort-spec)
  %+  turn  order-by:(last-set-query sq)
  |=  oc=ordering-column:ast
  ^-  sort-spec
  :_  ascending.oc
  =/  column  column.oc
  ?@  column
    ?:  =(0 column)  ~|("ORDER BY: column ordinal must be 1 or greater" !!)
    [%ordinal column]
  ?:  ?=(qualified-column:ast column)
    ~|  "ORDER BY of a set operation must name an output column or ordinal"
        !!
  ?^  alias.column
    ~|  "ORDER BY of a set operation must name an output column or ordinal"
        !!
  [%name name.column]
::
++  set-query-operand
  ::  Execute and project a set operation operand.  An operand with TOP
  ::  keeps its top rows by its ORDER BY; otherwise its ORDER BY is ignored.
  |=  [q=query:ast =named-ctes]
  ^-  join-return
  ?~  top.select.q
    (project-set-query-operand q named-ctes (do-query q named-ctes %.n))
  =/  plan  (order-by-plan q)
  %^  top-join-return  +.plan
                       u.top.select.q
  (project-set-query-operand -.plan named-ctes (do-query -.plan named-ctes %.n))
::
++  result-warnings
  ::  Prefix results with the warnings of a non-deterministic result
  |=  [random=? total=? results=(list result:ast)]
  ^-  (list result:ast)
  =?  results  !total
    :_  results
    [%message 'warning: result set order is partial and non-deterministic']
  ?.  random  results
  [[%message 'warning: results are non-deterministic'] results]
::
++  order-select-results
  ::  Order the result relation of a SELECT by specs and keep its top rows.
  ::  Produces %.n when the order is not total over the result.
  |=  [specs=(list sort-spec) top=(unit @ud) results=(list result:ast)]
  ^-  [? (list result:ast)]
  ?~  specs
    ?^  top  ~|("TOP requires ORDER BY" !!)
    [%.y results]
  =/  total=?  %.y
  =/  count=@ud  0
  =/  out  *(list result:ast)
  |-
  ?~  results  [total (flop out)]
  ?:  ?=(%relations -.i.results)
    =/  ordered=(list [? relation:ast])
      %+  turn  `(list relation:ast)`+.i.results
      |=(r=relation:ast (order-relation specs top r))
    =/  relations=(list relation:ast)
      (turn ordered |=([? r=relation:ast] r))
    %=  $
      results  t.results
      total    &(total (levy ordered |=([t=? *] t)))
      count    (roll (turn relations |=(r=relation:ast (lent data-rows.r))) add)
      out      [[%relations relations] out]
    ==
  ?:  ?=(%vector-count -.i.results)
    $(results t.results, out [[%vector-count count] out])
  $(results t.results, out [i.results out])
::
++  order-relation
  ::  Sort the rows of a result relation by specs, keep the first of rows
  ::  shown alike, remove the hidden ORDER BY columns, then keep the top
  ::  rows.  Produces %.n when two shown rows have equal sort keys; TOP
  ::  crashes on such an order, which is not total.
  |=  [specs=(list sort-spec) top=(unit @ud) rel=relation:ast]
  ^-  [? relation:ast]
  =/  formats=(list relation-format)  columns.rel
  ::  shown columns, readdressed when hidden columns are removed
  =/  shown=(list (list format-column))
    %+  turn  formats
    |=  f=relation-format
    ^-  (list format-column)
    =/  cols=(list format-column)
      %+  skip  `(list format-column)`f
      |=(c=format-column (is-order-by-name (format-column-name c)))
    ?:  =((lent cols) (lent f))  f
    %-  addr-columns
    %+  turn  cols
    |=  c=format-column
    ^-  column:ast
    ?>  ?=(%column -.c)
    c
  =/  out-formats=(list relation-format)
    %+  roll  shown
    |=  $:  f=(list format-column)
            acc=(list relation-format)
            ==
    ^-  (list relation-format)
    ?~  f  acc
    ?^  (find ~[f] acc)  acc
    (snoc acc [i.f t.f])
  ?:  ?&  (gth (lent out-formats) 1)
          (lien specs |=(s=sort-spec ?=(%ordinal -.key.s)))
      ==
    ~|  "ORDER BY: a column ordinal cannot order rows of several row ".
        "types, order by column name"
        !!
  =/  rows=(list sort-row)
    %+  murn  data-rows.rel
    |=  [ci=@ud row=data-row:ast]
    ^-  (unit sort-row)
    =/  full  (format-values (snag ci formats) row)
    =/  vis=(list format-value)
      %+  skip  full
      |=([c=format-column *] (is-order-by-name (format-column-name c)))
    =/  oi  (find ~[(snag ci shown)] out-formats)
    ?~  oi  ~
    =/  key=(list (unit [p=@ta q=@]))
      %+  turn  specs
      |=  s=sort-spec
      ^-  (unit [p=@ta q=@])
      ?-  -.key.s
        %name
          =/  at=(list format-value)
            %+  skim  full
            |=([c=format-column *] =(name.key.s (format-column-name c)))
          ?~  at  ~
          ?^  t.at
            ~|("ORDER BY: column {<name.key.s>} is ambiguous" !!)
          value.i.at
        %ordinal
          ?:  (gth ordinal.key.s (lent vis))
            ~|  "ORDER BY: column ordinal {<ordinal.key.s>} exceeds the ".
                "selected columns"
                !!
          value:(snag (dec ordinal.key.s) vis)
      ==
    :-  ~
    :+  key
        [u.oi (turn vis |=([* v=(unit [p=@ta q=@])] v))]
    ?.  ?=(%indexed-row -.row)  row
    %=  row
      data  %-  malt
            %+  skip  ~(tap by data.row)
            |=([k=@tas *] (is-order-by-name k))
    ==
  =/  ascending=(list ?)  (turn specs |=(s=sort-spec ascending.s))
  =/  sorted=(list sort-row)
    (sort rows |=([a=sort-row b=sort-row] (key-before ascending key.a key.b)))
  ::  keep the first of rows shown alike
  =/  distinct=(list sort-row)
    =/  seen  *(set [@ud (list (unit [p=@ta q=@]))])
    =/  out  *(list sort-row)
    |-
    ?~  sorted  (flop out)
    ?:  (~(has in seen) ident.i.sorted)  $(sorted t.sorted)
    %=  $
      sorted  t.sorted
      out     [i.sorted out]
      seen    (~(put in seen) ident.i.sorted)
    ==
  ::  sorted, so rows of equal keys are adjacent
  =/  total=?
    =/  remaining  distinct
    |-
    ?~  remaining  %.y
    ?~  t.remaining  %.y
    ?:  =(key.i.remaining key.i.t.remaining)  %.n
    $(remaining t.remaining)
  =/  kept=(list sort-row)
    ?~  top  distinct
    ?.  total
      ~|  "TOP {<u.top>}: ORDER BY is not a total ordering of the result"
          !!
    (scag u.top distinct)
  ?~  out-formats  [total rel(data-rows ~, ordered %.y)]
  :-  total
  %=  rel
    columns      [i.out-formats t.out-formats]
    ordered      %.y
    pri-indexed  ~
    data-rows    (turn kept |=(r=sort-row [format.ident.r data-row.r]))
  ==
::
++  format-values
  ::  Each column of a result format with its value in row, ~ when absent.
  ::  A repeated column name is keyed as in +materialize-cte-row.
  |=  [format=(list format-column) row=data-row:ast]
  ^-  (list format-value)
  =/  counts  *(map @tas @ud)
  |-  ^-  (list format-value)
  ?~  format  ~
  =/  col  i.format
  =/  name  (format-column-name col)
  =/  count  (~(gut by counts) name 0)
  =/  type=@ta  ?:(?=(%column -.col) type.col ~.ud)
  =/  value=(unit [p=@ta q=@])
    ?-  -.row
      %indexed-row
        =/  keyed  (~(get by data.row) (output-cell-key name count))
        ?^  keyed  `[type u.keyed]
        =/  named  (~(get by data.row) name)
        ?^  named  `[type u.named]
        ?.  ?=(%column -.col)  ~
        ?:  =(0 addr.col)  ~
        =/  x  .*(data.row [%0 addr.col])
        `[type ?@(x x ;;(@ +.x))]
      %joined-row
        ?.  ?=(%qualified-column -.col)  ~
        =/  vals  (~(get by data.row) qualifier.col)
        ?~  vals  ~
        (bind (~(get by u.vals) name) (lead type))
    ==
  :-  [col value]
  $(format t.format, counts (~(put by counts) name +(count)))
::
++  format-column-name
  ::  The name of a format column
  |=  c=format-column
  ^-  @tas
  ?-(-.c %column name.c, %qualified-column name.c)
::
++  top-join-return
  ::  Keep the top rows by specs of the result set-tables of jr, for a CTE or
  ::  a set operation operand with TOP.  The kept rows have no order.
  |=  [specs=(list sort-spec) top=@ud jr=join-return]
  ^-  join-return
  =/  results=(list set-table)
    (skim set-tables.jr |=(st=set-table ?=(~ relation-id.st)))
  ?~  results  jr
  =/  rel=relation:ast
    +:(order-relation specs `top (set-tables-relation [i.results t.results]))
  =/  tables=(list set-table)
    %+  spun  `(list relation-format)`columns.rel
    |=  [f=relation-format i=@ud]
    ^-  [set-table @ud]
    =/  cols=(list column:ast)
      %+  turn  `(list format-column)`f
      |=  c=format-column
      ^-  column:ast
      ?>  ?=(%column -.c)
      c
    =/  rows=(list indexed-row)
      %+  murn  data-rows.rel
      |=  [ci=@ud row=data-row:ast]
      ^-  (unit indexed-row)
      ?.  =(ci i)  ~
      ?>  ?=(%indexed-row -.row)
      `row
    :_  +(i)
    %=  i.results
      columns       cols
      map-meta      :-  %unqualified-map-meta
                        (mk-unqualified-typ-addr-lookup cols)
      indexed-rows  rows
      joined-rows   ~
      rowcount      (lent rows)
      ordered       %.n
      pri-indexed   (materialize-cte-pri-index pri-indx.i.results rows)
    ==
  jr(set-tables (weld tables (source-set-tables set-tables.jr)))
::
++  order-results
  ::  Sort comparator for select-results table metadata output.
  ::  returns %.y if p should appear before q in the results list.
  ::  priority order (highest to lowest), all within the same enclosing scope:
  ::    1. ship: reverse-aor order on biff'd ship atom
  ::    2. database: reverse-aor within same ship
  ::    3. namespace: reverse-aor within same ship+database
  ::    4. table name: reverse-aor within same ship+database+namespace
  ::    5. schema-time: more recent first 
  ::                    within same ship+database+namespace+name
  ::    6. data-time: more recent first 
  ::                  within same ship+database+namespace+name+schema-time
  |=  $:  p=[=qualified-table:ast schema-tmsp=@da data-tmsp=@da]
          q=[=qualified-table:ast schema-tmsp=@da data-tmsp=@da]
          ==
  =/  ship-p  (biff ship.qualified-table.p same)
  =/  ship-q  (biff ship.qualified-table.q same)
  ?.  =(ship-p ship-q)
    ?!  (aor ship-p ship-q)
  ?.  =(database.qualified-table.p database.qualified-table.q)
    ?!  (aor database.qualified-table.p database.qualified-table.q)
  ?.  =(namespace.qualified-table.p namespace.qualified-table.q)
    ?!  (aor namespace.qualified-table.p namespace.qualified-table.q)
  ?.  =(name.qualified-table.p name.qualified-table.q)
    ?!  (aor name.qualified-table.p name.qualified-table.q)
  ?.  =(schema-tmsp.p schema-tmsp.q)
    (gth schema-tmsp.p schema-tmsp.q)
  (gth data-tmsp.p data-tmsp.q)
::
++  pick-from-object
  ::  Add the schema and data times of a source set-table to sources-state;
  ::  result set-tables are skipped
  |=  [a=set-table sources-state=(set [qualified-table:ast @da @da])]
  ^-  (set [qualified-table:ast @da @da])
  ?~  relation-id.a    sources-state
  =/  qt  (need relation-id.a)
  %-  ~(put in sources-state)  :+  qt(alias ~)
                           (need schema-tmsp.a)
                           (need data-tmsp.a)
::
++  select-literals
  ::  A crud-txn of literals and scalars only, no FROM clause
  |=  [=server columns=(list selected-column:ast) is-cte=? =resolved-scalars]
  ^-  join-return
  =/  sys-db  ~|  "At least 1 user database must exist before 'sys' database ".
                  "can be accessed"
                  (~(got by state) %sys)
  =/  indexed-cols  *(map @tas @)
  =/  columns-out   *(list column:ast)
  =/  i             0
  =/  empty-row     [%indexed-row ~ *(map @tas @)]
  |-
  ?~  columns
    =/  addressed-cols  (addr-columns (flop columns-out))
    =/  map-meta        :-  %unqualified-map-meta
                            (mk-unqualified-typ-addr-lookup addressed-cols)
    :*  %join-return
        server
        :~  :*  %set-table
                ~
                ~
                [~ created-tmsp.sys-db]
                [~ created-tmsp.sys-db]
                addressed-cols
                ~
                1
                map-meta
                ~
                %.n
                *(tree [(list @) (map @tas @)])
                ~[[%indexed-row ~ indexed-cols]]
                *(list joined-row)
                ==
            ==
        *qualified-map-meta
        ~
        ==
  ?:  ?=(selected-value:ast -.columns)
    =/  column-name  ?~  alias.i.columns  (crip "literal-{<i>}")
                                          (need alias.i.columns)
    %=  $
      i             +(i)
      columns       +.columns
      columns-out   :-  [%column column-name p.value.i.columns 0]
                        columns-out
      indexed-cols  (~(put by indexed-cols) column-name q.value.i.columns)
    ==
  ?:  ?=(selected-scalar:ast -.columns)
    =/  rs=resolved-scalar
      ~|  "SELECT: scalar {<name.i.columns>} not found"
      (~(got by resolved-scalars) name.i.columns)
    =/  x=dime  (resolve-selected-scalar empty-row rs)
    =/  column-name  (heading i.columns name.i.columns)
    %=  $
      i             +(i)
      columns       +.columns
      columns-out   :-  [%column column-name (resolved-scalar-type rs) 0]
                        columns-out
      indexed-cols  (~(put by indexed-cols) column-name q.x)
    ==
  ~|("selected value/scalar {<-.columns>} not supported without FROM" !!)
::
++  plan-upd
  ::  UPDATE one row when it matches filter f: apply the value and scalar
  ::  updates, rekeying when a key column changes.  count is incremented for
  ::  an updated row.
  |=  $:  row=indexed-row
          count=@ud
          f=(unit $-(data-row ?))
          updates=(list [@tas @])
          scalar-updates=(list [@tas @tas])
          rs=resolved-scalars
          key-columns=(list key-column:ast)
          cols=(list column:ast)
          ==
  ^-  [indexed-row @ud]
  =/  col-map=(map @tas column:ast)
    (malt (turn cols |=(c=column:ast [name.c c])))
  =/  row-scalars=(list [@tas @])
    %+  turn  scalar-updates
              |=  [col-name=@tas sname=@tas]
              =/  d=dime
                %+  apply-resolved-scalar
                  (~(got by rs) sname)
                [%indexed-row key.row data.row]
              =/  col=column:ast  (~(got by col-map) col-name)
              ?:  (value-type-compatible type.col -.d)
                :-  col-name
                (validate-aura-value %update col-name type.col +.d)
              ~|("value type: {<-.d>} does not match column: {<col-name>}" !!)
  =/  all-updates=(list [@tas @])  (weld updates row-scalars)
  ?~  f
    ?~  key-columns  :-  :+  %indexed-row
                             key.row
                             (produce-update row all-updates cols)
                         +(count)
    [(update-key row all-updates key-columns cols) +(count)]
  ?.  ((need f) [%indexed-row key.row data.row])  [row count]
  ?~  key-columns  :-  :+  %indexed-row
                           key.row
                           (produce-update row all-updates cols)
                       +(count)
  [(update-key row all-updates key-columns cols) +(count)]
::
++  update-key
  ::  Apply updates to row r and rebuild its key from key-columns
  |=  $:  r=indexed-row
          updates=(list [@tas @])
          key-columns=(list key-column:ast)
          cols=(list column:ast)
          ==
  ^-  indexed-row
  =/  new-key  *(list @)
  =/  upd-row  (produce-update r updates cols)
  |-
  ?~  key-columns  [%indexed-row (flop new-key) upd-row]
  %=  $
    new-key      [(~(got by upd-row) name.i.key-columns) new-key]
    key-columns  t.key-columns
  ==
::
++  produce-update
  ::  The data of row r with updates applied
  |=  [r=indexed-row updates=(list [@tas @]) cols=(list column:ast)]
  ^-  (map @tas @)
  =/  x  data.r
  |-
  ?~  updates  x
  %=  $
    x        (~(put by x) -.i.updates +.i.updates)
    updates  +.updates
  ==
::
++  value-type-compatible
  ::  %.y when a value of aura val-type may be stored in a column of aura
  ::  col-type
  |=  [col-type=@ta val-type=@ta]
  ^-  ?
  ?:  =(%ta col-type)
    ?|  =(%ta val-type)
        =(%tas val-type)
        ==
  ?:  =(%tas col-type)
    =(%tas val-type)
  ::  an aura and its sized form are compatible; +validate-aura-value
  ::  checks the width
  ?=(^ (sized-match col-type val-type))
::
++  aura-value-valid
  ::  %.y when val is valid for column aura col-type: @ta and @tas must be
  ::  sane
  |=  [col-type=@ta val=@]
  ^-  ?
  ?:  =(%ta col-type)   ((sane %ta) val)
  ?:  =(%tas col-type)  ((sane %tas) val)
  %.y
::
++  validate-aura-value
  ::  val fitted to the width of col-type and validated for its aura; crash
  ::  naming op and the column name when it does not fit or is invalid
  |=  [op=?(%insert %upsert %update) name=@tas col-type=@ta val=@]
  ^-  @
  =/  verb  ?-(op %insert "INSERT", %upsert "UPSERT", %update "UPDATE")
  =.  val  ~|  "{verb}: value of column {<name>} does not fit"
               (fit-width col-type val)
  ?:  (aura-value-valid col-type val)
    val
  ?:  =(%insert op)
    ~|("INSERT: value of column {<name>} does not match aura {<col-type>}" !!)
  ?:  =(%upsert op)
    ~|("UPSERT: value of column {<name>} does not match aura {<col-type>}" !!)
  ~|("UPDATE: value of column {<name>} does not match aura {<col-type>}" !!)
::
++  mk-updates
  ::  The UPDATE SET values of the columns of a table: literal and DEFAULT
  ::  values validated against the column auras, and scalar names to apply
  ::  per row
  |=  $:  =qualified-table:ast
          columns=(list qualified-column:ast)
          values=(list *)   ::(list value-or-default:ast)
          map-meta=unqualified-map-meta
          ==
  ^-  [(list [@tas @]) (list [@tas @tas])]
  =/  updates         *(list [@tas @])
  =/  scalar-updates  *(list [@tas @tas])
  |-
  ?~  columns  [updates scalar-updates]
  ?~  values  ~|("mk-updates can't get here" !!)
  ?:  ?=(%default i.values)
    %=  $
      columns   t.columns
      values    t.values
      updates   ?:  =(~.da -:(~(got by +.map-meta) name.i.columns))
                  [[name.i.columns *@da] updates]
                [[name.i.columns 0] updates]
    ==
  ?:  ?=([%scalar-name *] i.values)
    %=  $
      columns        t.columns
      values         t.values
      scalar-updates  [[name.i.columns ;;(@tas +.i.values)] scalar-updates]
    ==
  ?:  ?=(dime i.values)
    %=  $
      columns   t.columns
      values    t.values
      updates
        ?.  =(qualified-table qualifier.i.columns)
          ~|  "UPDATE: {<qualified-table>} not matched by column qualifier ".
              "{<qualifier.i.columns>}"
              !!
        =/  col-type=@ta
          ~|  "UPDATE: {<qualified-table>} does not have ".
              "column {<name.i.columns>}"
              -:(~(got by +.map-meta) name.i.columns)
        ?:  (value-type-compatible col-type p.i.values)
          :-  :-  name.i.columns
                  %:  validate-aura-value  %update
                                           name.i.columns
                                           col-type
                                           +.i.values
                                           ==
              updates
        ~|("value type: {<-.i.values>} does not match column: {<i.columns>}" !!)
    ==
  ~|("value type not supported: {<i.values>}" !!)
::
++  named-queries
  ::  Resolve CTEs
  ::  state is recycled because view cache could have been updated
  |=  [ctes=(list cte:ast) nctes=named-ctes]
  ^-  named-ctes
  |-
  ?~  ctes            nctes
  ?.  ?=([%query *] body.i.ctes)
    ?>  ?=([%set-query *] body.i.ctes)
    =/  cte-sq=set-query:ast  +.body.i.ctes
    =/  sq-jr  (do-set-query cte-sq nctes)
    =.  state  server.sq-jr
    =/  cte-fr
      %-  set-query-cte-relation
      [name.i.ctes sq-jr]
    %=  $
      nctes  (~(put by nctes) name.i.ctes cte-fr)
      ctes   +.ctes
    ==
  =/  cte-q=query:ast   +.body.i.ctes
  ?^  top.select.cte-q
    ::  a CTE with TOP keeps its top rows by its ORDER BY, as a set query
    =/  plan  (order-by-plan cte-q)
    =/  jr  (do-query -.plan nctes %.n)
    =.  state  server.jr
    =.  jr  (top-join-return +.plan u.top.select.cte-q jr)
    =/  checked=(list (list column:ast))
      %+  turn  (skim set-tables.jr |=(st=set-table ?=(~ relation-id.st)))
      |=(st=set-table (cte-col-dups name.i.ctes columns.st))
    %=  $
      nctes  %+  ~(put by nctes)  name.i.ctes
             (set-query-cte-relation name.i.ctes jr)
      ctes   +.ctes
    ==
  ?:  ?|  (grouped-query cte-q)
          ?&  ?=(^ from.cte-q)
              (query-row-types (normalize-from u.from.cte-q) nctes)
          ==
      ==
    ::  rows of several row types, or of groups: one result set-table per
    ::  row type, as for a set query
    =/  jr  (do-query cte-q nctes %.n)
    =.  state  server.jr
    =/  checked=(list (list column:ast))
      %+  turn  (skim set-tables.jr |=(st=set-table ?=(~ relation-id.st)))
      |=(st=set-table (cte-col-dups name.i.ctes columns.st))
    %=  $
      nctes  %+  ~(put by nctes)  name.i.ctes
             (set-query-cte-relation name.i.ctes jr)
      ctes   +.ctes
    ==
  =/  =join-return    (do-query cte-q nctes %.y)
  =.  state             server.join-return
  =/  selected          (normalize-selected columns.select.cte-q)
  =/  qualifier-lookup  (mk-qualifier-lookup set-tables.join-return)
  =/  resolved-scalars
        %:  resolve-query-scalars(state state, bowl bowl)  scalars.cte-q
                                                           nctes
                                                           qualifier-lookup
                                                           map-meta.join-return
                                                           ==
  =/  cte-shaped
    %-  cte-set-tables
    [name.i.ctes selected set-tables.join-return nctes resolved-scalars]
  =/  needs-mat       (selected-needs-materialization selected)
  =/  has-joined
    ?~  from.cte-q
      %.n
    =/  cte-from  (normalize-from u.from.cte-q)
    !=(~ joins.cte-from)
  =/  set-tables      ?:  ?|(needs-mat has-joined)
                        %-  mk-set-tables
                        :*  name.i.ctes
                            selected
                            nctes
                            join-return
                            cte-shaped
                            has-joined
                            %.y
                            resolved-scalars
                            ==
                      cte-shaped
  ?~  set-tables      ~|("named-queries can't get here" !!)
  =/  canonical-list  %+  murn  set-tables
                                |=  s=set-table
                                ?~  relation-id.s  ~
                                (some [(need relation-id.s) columns.s])
  =/  canonical-map   (malt canonical-list)
  =/  map-meta        ;;(qualified-map-meta map-meta.join-return)
  =/  column-metas
    ?:  ?|(needs-mat has-joined)
      (materialized-cte-column-metas name.i.ctes columns.i.set-tables)
    =/  data-row  ?~  joined-rows.i.set-tables
                    ?~  indexed-rows.i.set-tables
                      *indexed-row
                    i.indexed-rows.i.set-tables
                  i.joined-rows.i.set-tables
    %-  mk-cte-column-metas
    :*  selected
        name.i.ctes
        data-row
        map-meta
        canonical-list
        canonical-map
        columns.i.set-tables
        nctes
        ==

  =/  cte-map-meta
    %+  roll  column-metas
              |=  $:  =column-meta
                      map-meta=qualified-map-meta
                      ==
              ^-  qualified-map-meta
              :-  %qualified-map-meta
                  %^  ~(put bi:mip +.map-meta)
                        [%cte-name name.i.ctes ~]
                        name.qualified-column.column-meta
                        [type.column-meta addr.column-meta]
  ::
  %=  $
    nctes  %+  ~(put by nctes)  name.i.ctes
                                :*  %full-relation
                                    [%cte-name name.i.ctes ~]
                                    set-tables
                                    cte-map-meta
                                    column-metas
                                ==
    ctes   +.ctes
  ==
::
++  set-query-cte-relation
  ::  The full-relation of a CTE named name whose body is a set query
  |=  [name=@tas =join-return]
  ^-  full-relation
  ?~  set-tables.join-return  ~|("set-query-cte-relation can't get here" !!)
  =/  st=set-table  i.set-tables.join-return
  =/  cols=(list column:ast)  columns.st
  =/  cte-map-meta
    %+  roll  cols
    |=  [c=column:ast map-meta=qualified-map-meta]
    ^-  qualified-map-meta
    :-  %qualified-map-meta
        %^  ~(put bi:mip +.map-meta)
              [%cte-name name ~]
              name.c
              [type.c addr.c]
  :*  %full-relation
      [%cte-name name ~]
      [st t.set-tables.join-return]
      cte-map-meta
      (materialized-cte-column-metas name cols)
      ==
::
++  cte-set-tables
  ::  Prepend to st the result set-table of the selected columns of a CTE,
  ::  unless st already leads with a result set-table
  |=  $:  name=@tas
          columns=(list selected-column:ast)
          st=(list set-table)
          =named-ctes
          =resolved-scalars
          ==
  ^-  (list set-table)
  ?~  st  ~|("cte-set-tables can't get here" !!)
  ?:  =(~ relation-id.i.st)  st
  =/  new  i.st
  =.  join.new        ~
  =.  relation-id.new  ~
  ::
  =/  col-lookup      (mk-col-lookup st)
  =/  rel-col-lookup  (mk-rel-col-lookup st)
  =/  flipped-st      (flop st)
  =/  f  |=  a=selected-column:ast
          %-  cte-columns
          [col-lookup rel-col-lookup named-ctes resolved-scalars flipped-st a]
  =.  columns.new  (addr-columns (cte-col-dups name (zing (turn columns f))))
  =.  map-meta.new
        [%unqualified-map-meta (mk-unqualified-typ-addr-lookup columns.new)]
  [new st]
::
++  cte-columns
  ::  The columns of a CTE produced by one selected column
  |=  $:  col-lookup=(mip:mip qualified-table:ast @tas @ta)
          rel-col-lookup=(map qualified-table:ast (list column:ast))
          =named-ctes
          =resolved-scalars
          st=(list set-table)
          a=selected-column:ast
          ==
  ^-  (list column:ast)
  ~|  "failed lookup for column:  {<a>}"
  ?-  a
    qualified-column
    ?~  alias.a
      ~[[%column name.a (~(got bi:mip col-lookup) qualifier.a name.a) 0]]
    ~[[%column (need alias.a) (~(got bi:mip col-lookup) qualifier.a name.a) 0]]
    unqualified-column
      ~|("can't be unqualified in join" !!)
    selected-scalar
      =/  rs=resolved-scalar
        ~|  "selected scalar {<name.a>} not in resolved-scalars"
        (~(got by resolved-scalars) name.a)
      ~[[%column (heading a name.a) (resolved-scalar-type rs) 0]]
    selected-value
      ~[[%column (need alias.a) p.value.a 0]]
    selected-all
    %-  flop
        %+  roll  st
                  |=  [a=set-table b=(list column:ast)]
                  ?~(relation-id.a b (weld (flop columns.a) b))
    selected-all-table
      (~(got by rel-col-lookup) qualified-table.a)
    selected-cte-column
      =/  cte-fr  (~(got by named-ctes) cte.a)
      =/  ta=typ-addr  %+  ~(got bi:mip +.map-meta.cte-fr)  [%cte-name cte.a ~]
                                                              name.a
      ~[[%column (heading a name.a) type.ta 0]]
    ==
::
++  mk-cte-column-metas
  ::  The column metas of the selected columns of a CTE, addressed in
  ::  data-row
  |=  $:  sel-cols=(list selected-column:ast)
          cte=@tas
          =data-row
          map-meta=qualified-map-meta
          canonical-list=(list [qualified-table:ast *])
          canonical-map=(map qualified-table:ast (list column:ast))
          cte-cols=(list column:ast)
          =named-ctes
          ==
  ^-  (list column-meta)
  =/  default-qt  :*  %qualified-table
                      ship=~
                      database=%cte
                      namespace=%cte
                      name=cte
                      alias=~
                  ==
  =/  unq-lookup  (mk-unqualified-typ-addr-lookup cte-cols)
  =/  f  |=  q=qualified-table:ast
         ^-  (list column-meta)
         ~|  "can't lookup {<q>}"
         %:  cte-meta  (~(got by canonical-map) q)
             data-row
             q
             map-meta
             ==
  ::
  %-  zing
    %+  turn  sel-cols
              |=  c=selected-column:ast
              ?-  c
                qualified-column:ast
                  =/  typ-addr  (~(got bi:mip +.map-meta) qualifier.c name.c)
                  :~  :+  :^  %qualified-column
                              qualifier.c
                              ?~(alias.c name.c (need alias.c))
                              ?~(alias.c ~ [~ name.c])
                          type.typ-addr
                          ?:  =(%indexed-row -.data-row)  addr.typ-addr
                          %^  calc-joined-addr  data:;;(joined-row data-row)
                                                qualifier.c
                                                name.c
                      ==
                unqualified-column:ast
                  =/  qt        -<.canonical-list
                  =/  typ-addr  (~(got bi:mip +.map-meta) qt name.c)
                  :~  :+  :^  %qualified-column
                              qt
                              ?~(alias.c name.c (need alias.c))
                              ?~(alias.c ~ [~ name.c])
                          type.typ-addr
                          ?:  =(%indexed-row -.data-row)  addr.typ-addr
                          %^  calc-joined-addr  data:;;(joined-row data-row)
                                                qt
                                                name.c
                      ==
                selected-scalar:ast
                  =/  out-name  (heading c name.c)
                  =/  typ-addr  (~(got by unq-lookup) out-name)
                  =/  qt  ?~(canonical-list default-qt -.i.canonical-list)
                  :~  :+  :^  %qualified-column
                              qt
                              out-name
                              ?~(alias.c ~ [~ name.c])
                          type.typ-addr
                          addr.typ-addr
                      ==
                selected-cte-column:ast
                  =/  out-name  (heading c name.c)
                  =/  cte-fr  (~(got by named-ctes) cte.c)
                  =/  cte-ta=typ-addr
                    %+  ~(got bi:mip +.map-meta.cte-fr)  [%cte-name cte.c ~]
                                                        name.c
                  =/  qt  ?~(canonical-list default-qt -.i.canonical-list)
                  =/  out-ta  (~(got by unq-lookup) out-name)
                  :~  :+  :^  %qualified-column
                              qt
                              out-name
                              ?~(alias.c ~ [~ name.c])
                          type.cte-ta
                          addr.out-ta
                      ==
                selected-value:ast
                  =/  out-name  (heading c (crip "literal"))
                  =/  out-ta  (~(got by unq-lookup) out-name)
                  =/  qt  ?~(canonical-list default-qt -.i.canonical-list)
                  :~  :+  :^  %qualified-column
                              qt
                              out-name
                              ~
                          type.out-ta
                          addr.out-ta
                      ==
                selected-all:ast
                  %+  roll  canonical-list
                            |=  $:  qt=[q=qualified-table:ast z=*]
                                    column-metas=(list column-meta)
                                    ==
                            ^-  (list column-meta)
                            (weld column-metas (f q.qt))
                selected-all-table:ast
                  (f +.c)
                ==
::
++  cte-meta
  ::  The column metas of columns of qualified-table, addressed in data-row
  |=  $:  columns=(list column:ast)
          =data-row
          =qualified-table:ast
          =qualified-map-meta
          ==
  ^-  (list column-meta)
  =/  metas  *(list column-meta)
  |-
  ?~  columns  (flop metas)
  ~|  "can't lookup column {<qualified-table>} {<name.i.columns>}"
  =/  typ-addr  %+  ~(got bi:mip +.qualified-map-meta)  %-  normalize-qt-alias
                                                                qualified-table
                                                            name.i.columns
  %=  $
    columns  t.columns
    metas  :-  :+  :^  %qualified-column
                        qualified-table
                        name.i.columns
                        ~
                    type.typ-addr
                    ?:  =(%indexed-row -.data-row)  addr.typ-addr
                    %^  calc-joined-addr  data:;;(joined-row data-row)
                                          qualified-table
                                          name.i.columns
                metas
  ==
::
++  selected-has-cte-column
  ::  %.y when a selected column is a CTE column
  |=  selected=(list selected-column:ast)
  ^-  ?
  |-
  ?~  selected  %.n
  ?:  ?=(selected-cte-column:ast i.selected)  %.y
  $(selected t.selected)
::
++  selected-needs-materialization
  ::  Results must be materialized when selected columns include cte-columns,
  ::  literal values, scalars, or aliases, since these have no real addr in
  ::  source rows.
  |=  selected=(list selected-column:ast)
  ^-  ?
  |-
  ?~  selected  %.n
  ?:  ?=(unqualified-column:ast i.selected)
    ?^  alias.i.selected  %.y  $(selected t.selected)
  ?:  ?=(qualified-column:ast i.selected)
    ?^  alias.i.selected  %.y  $(selected t.selected)
  ?:  ?=(selected-cte-column:ast i.selected)  %.y
  ?:  ?=(selected-value:ast i.selected)  %.y
  ?:  ?=(selected-scalar:ast i.selected)  %.y
  $(selected t.selected)
::
++  materialized-cte-column-metas
  ::  The column metas of the materialized columns of CTE cte
  |=  [cte=@tas cols=(list column:ast)]
  ^-  (list column-meta)
  %+  turn
      cols
      |=  c=column:ast
      :+  [%qualified-column [%qualified-table ~ %cte %cte cte ~] name.c ~]
          type.c
          addr.c
::
++  mk-query-result
  ::  The join-return of the result set-table of the selected columns of jr
  |=  $:  selected=(list selected-column:ast)
          =named-ctes
          jr=join-return
          use-joined=?
          =resolved-scalars
          ==
  ^-  join-return
  =/  result-tables
    %-  mk-set-tables
    :*  %result
        selected
        named-ctes
        jr
        set-tables.jr
        use-joined
        %.n
        resolved-scalars
        ==
  ?~  result-tables  ~|("mk-query-result can't get here" !!)
  =/  cols=(list column:ast)  columns.i.result-tables
  :*  %join-return
      server.jr
      result-tables
      [%unqualified-map-meta (mk-unqualified-typ-addr-lookup cols)]
      (materialized-cte-column-metas %result cols)
      ==
::
++  mk-set-tables
  ::  Materialize the rows of the first of set-tables to the selected
  ::  columns, as result set-table name, followed by the source set-tables
  |=  $:  name=@tas
          selected=(list selected-column:ast)
          =named-ctes
          jr=join-return
          set-tables=(list set-table)
          use-joined=?
          check-dups=?
          =resolved-scalars
          ==
  ^-  (list set-table)
  ?~  set-tables  ~|("mk-set-tables can't get here" !!)
  =/  st  i.set-tables
  =/  rows=(list data-row)  ?~  joined-rows.st
                             ?:  use-joined  ~
                             indexed-rows.st
                           joined-rows.st
  =/  src-map-meta=map-meta
    ?:  use-joined
      map-meta.jr
    :-  %unqualified-map-meta
    %-  malt
    %+  turn
        column-metas.jr
    |=(a=column-meta [name.qualified-column.a [type.a addr.a]])
  ::  the template reads only a row's kind, so with no rows a bare row of
  ::  the kind the rows would have still gives the selected columns
  =/  templ-row=data-row
    ?^  rows  i.rows
    ?:  use-joined  [%joined-row ~ ~]
    [%indexed-row ~ ~]
  =/  out-cols
    %-  templ-cells-columns
    :*  name
        check-dups
        %-  mk-rel-row-templ
        :*  column-metas.jr
            selected
            templ-row
            src-map-meta
            resolved-scalars
            named-ctes
            ==
        ==
  =.  columns.st       out-cols
  =.  relation-id.st   ~
  =.  join.st          ~
  =.  map-meta.st
        [%unqualified-map-meta (mk-unqualified-typ-addr-lookup out-cols)]
  ::  when materializing joined-rows, the inner query's primary key
  ::  doesn't apply to the flattened result; skip key extraction
  =/  mat-pri  ?:  use-joined  ~  pri-indx.st
  =.  indexed-rows.st
    %-  mk-indexed-rows
        :*  rows
            mat-pri
            column-metas.jr
            src-map-meta
            selected
            named-ctes
            resolved-scalars
            ==
  =.  joined-rows.st   ~
  =.  rowcount.st      (lent indexed-rows.st)
  =.  pri-indexed.st   (materialize-cte-pri-index mat-pri indexed-rows.st)
  [st (source-set-tables set-tables)]
::
++  templ-cells-columns
  ::  The output columns of a row template, in order
  |=  [name=@tas check-dups=? templ-cells=(list templ-cell)]
  ^-  (list column:ast)
  =/  cols
    %+  turn  (flop templ-cells)
    |=  tc=templ-cell
    [%column p.output.tc p.q.output.tc 0]
  (materialized-columns name check-dups cols)
::
++  materialized-columns
  ::  Columns addressed in order, checked for duplicate names when check-dups
  |=  [name=@tas check-dups=? cols=(list column:ast)]
  ^-  (list column:ast)
  %-  addr-columns
  ?:  check-dups
    (cte-col-dups name cols)
  cols
::
++  mk-indexed-rows
  ::  Materialize rows to the selected columns, keyed by primary index pri
  ::  when given
  |=  $:  rows=(list data-row)
          pri=(unit index)
          column-metas=(list column-meta)
          =map-meta
          selected=(list selected-column:ast)
          =named-ctes
          =resolved-scalars
          ==
  ^-  (list indexed-row)
  ?~  rows  ~
  =/  templ-cells
    %-  flop
    %-  mk-rel-row-templ
    [column-metas selected -.rows map-meta resolved-scalars named-ctes]
  =/  key-cols=(unit (list key-column:ast))  ?~(pri ~ [~ key.u.pri])
  =/  out=(list indexed-row)  ~
  =/  rows=(list data-row)  rows
  |-
  ?~  rows  (flop out)
  =/  data  (materialize-cte-row i.rows templ-cells)
  =/  key   ?~  key-cols
              ~
            (materialized-row-key i.rows data u.key-cols)
  %=  $
    rows  t.rows
    out   :-  [%indexed-row key data]  out
  ==
::
++  materialized-row-key
  ::  The key of a materialized row: its own key for an indexed row, else
  ::  the values of key-cols in data
  |=  [row=data-row data=(map @tas @) key-cols=(list key-column:ast)]
  ^-  (list @)
  ?-  -.row
    %indexed-row
      key.row
    %joined-row
      %+  turn
          key-cols
      |=  a=key-column:ast
      ~|  "materialized-row-key: key column {<name.a>} not found"
          (~(got by data) name.a)
  ==
::
++  materialize-cte-row
  ::  The data of row by the cells of its template, a repeated output name
  ::  suffixed by its count
  |=  [row=data-row templ-cells=(list templ-cell)]
  ^-  (map @tas @)
  =/  out     *(map @tas @)
  =/  counts  *(map @tas @ud)
  |-
  ?~  templ-cells  out
  =/  name  p.output.i.templ-cells
  =/  count  (~(gut by counts) name 0)
  =/  x
    ?^  scalar.i.templ-cells
      q:(resolve-selected-scalar row (need scalar.i.templ-cells))
    ?~  column.i.templ-cells
      q.q.output.i.templ-cells
    .*(data.row [%0 addr.i.templ-cells])
  %=  $
    templ-cells  t.templ-cells
    out          (~(put by out) (output-cell-key name count) ?@(x x ;;(@ +.x)))
    counts       (~(put by counts) name +(count))
  ==
::
++  output-cell-key
  ::  The output name of the count-th cell named name: name, then name-1, ...
  |=  [name=@tas count=@ud]
  ^-  @tas
  ?:  =(0 count)
    name
  %-  crip
  %-  zing
  :~  (trip name)
      "-"
      (trip (scot %ud count))
      ==
::
++  materialize-cte-pri-index
  ::  The primary index tree of materialized rows, ~ when no primary index
  |=  [pri=(unit index) rows=(list indexed-row)]
  ^-  (tree [(list @) (map @tas @)])
  ?~  pri  ~
  =/  primary-key  (pri-key key.u.pri)
  =/  out  *(tree [(list @) (map @tas @)])
  |-
  ?~  rows  out
  %=  $
    rows  t.rows
    out   (put:primary-key out key.i.rows data.i.rows)
  ==
::
++  mk-col-lookup
  ::  The aura of each column of each source set-table, by relation and name
  |=  st=(list set-table)
  ^-  (mip:mip qualified-table:ast @tas @ta)
  =/  lookup  *(mip:mip qualified-table:ast @tas @ta)
  |-
  ?~  st  lookup
  ?~  relation-id.i.st  $(st t.st)
  |-
  ?~  columns.i.st  ^$(st t.st)
  =.  lookup  %^  ~(put bi:mip lookup)  (need relation-id.i.st)
                                        name.i.columns.i.st
                                        type.i.columns.i.st
  $(columns.i.st t.columns.i.st)
::
++  mk-rel-col-lookup
  ::  The columns of each source set-table, by relation
  |=  st=(list set-table)
  ^-  (map qualified-table:ast (list column:ast))
  =/  lookup  *(map qualified-table:ast (list column:ast))
  |-
  ?~  st  lookup
  ?~  relation-id.i.st  $(st t.st)
  %=  $
    st      t.st
    lookup  (~(put by lookup) (need relation-id.i.st) columns.i.st)
  ==
::
++  cte-col-dups
  ::  cols, crashing on a duplicate column name in CTE name
  |=  [name=@tas cols=(list column:ast)]
  ^-  (list column:ast)
  =/  dup  *(map @tas ~)
  =/  cs   cols
  |-
  ?~  cs  cols
  ?:  (~(has by dup) name.i.cs)
    ~|  "{<name.i.cs>} is duplicate column name in ".
        "common table expression {<name>}"
        !!
  %=  $
    cs  t.cs
    dup  (~(put by dup) name.i.cs ~)
  ==
::
++  qualified-table-to-cord
  ::  A qualified table as database.namespace.name, or ship.name when remote
  |=  =qualified-table:ast
  ^-  @t
  =/  b  %-  zing  :~  (trip database.qualified-table)
                       "."
                       (trip namespace.qualified-table)
                       "."
                       (trip name.qualified-table)
                       ==
  ?~  ship.qualified-table  (crip b)
  %-  crip  %-  zing  :~  (trip (need ship.qualified-table))
                          "."
                          (trip name.qualified-table)
                          ==
::
++  upd-indices-views
  ::  Post INSERT, UPDATE, DELETE, TRUNCATE procedure to create new view
  ::  and index instances for effected tables
  ::  =views passes effected sys views
  :: to do: revisit when there are views & indices
  |=  $:  state=server
          sys-time=@da
          objs=(list qualified-table:ast)
          sys-vws=(list [@tas @tas])
          ==
  ^-  server
  :: to do: iterate through objects
  state
::
++  update-file
  ::  Set the rows and rowcount of a file from its primary index and store
  ::  it in data at tbl-key
  |=  $:  =file
          =data
          tbl-key=[@tas @tas]
          primary-key=(list key-column:ast)
          result-rowcount=@ud
          ==
  =/  new-indexed-rows  %+  turn  (tap:(pri-key primary-key) pri-idx.file)
                                  |=(a=[(list @) (map @tas @)] [%indexed-row a])
  =.  indexed-rows.file    new-indexed-rows
  =.  rowcount.file        result-rowcount
  =.  files.data  (~(put by files.data) tbl-key file)
  data
::
++  collect-outbound-fks
  ::  The distinct outbound FOREIGN KEYs of an outbound fk index
  |=  idx=outbound-fk-index
  ^-  (list outbound-fk-entry)
  =/  pairs=(list [@tas (list outbound-fk-entry)])  ~(tap by idx)
  =/  out=(list outbound-fk-entry)  ~
  |-
  ?~  pairs  (flop out)
  =.  out  (add-unique-outbound-entries +.i.pairs out)
  $(pairs t.pairs)
::
++  apply-insert-constrained-values
  ::  Add to the parent constrained values a reference by each inserted row
  ::  for each outbound FOREIGN KEY fks
  |=  $:  content=((mop @da data) gth)
          effective-time=@da
          child-key=[@tas @tas]
          child-key-cols=(list @tas)
          child-file=file
          rows=(list indexed-row)
          fks=(list outbound-fk-entry)
          acc-data=data
          edit-time=@da
          ==
  ^-  [data file]
  ?~  fks  [acc-data child-file]
  =/  updated=[data file]
        %:  apply-insert-constrained-value-fk  content
                                               effective-time
                                               child-key
                                               child-key-cols
                                               child-file
                                               rows
                                               i.fks
                                               acc-data
                                               edit-time
                                               ==
  %=  $
    fks         t.fks
    child-file  +.updated
    acc-data    -.updated
  ==
::
++  apply-insert-constrained-value-fk
  ::  Add to the parent constrained values a reference by each inserted row
  ::  for FOREIGN KEY fk
  |=  $:  content=((mop @da data) gth)
          effective-time=@da
          child-key=[@tas @tas]
          child-key-cols=(list @tas)
          child-file=file
          rows=(list indexed-row)
          fk=outbound-fk-entry
          acc-data=data
          edit-time=@da
          ==
  ^-  [data file]
  ?~  rows  [acc-data child-file]
  =/  tuples=[parent-key=(list @) child-pk=(list @)]
        %:  outbound-fk-row-tuples  data.i.rows
                                    child-key-cols
                                    fk
                                    ==
  =/  updated=[data file]
        %:  add-insert-constrained-value-reference  content
                                                    effective-time
                                                    child-key
                                                    child-file
                                                    fk
                                                    parent-key.tuples
                                                    child-pk.tuples
                                                    acc-data
                                                    edit-time
                                                    ==
  %=  $
    rows        t.rows
    child-file  +.updated
    acc-data    -.updated
  ==
::
++  add-insert-constrained-value-reference
  ::  Add the reference of child row child-pk to parent row parent-row-key
  ::  in the constrained values of the parent of fk.  A self-referencing
  ::  table edits child-file.
  |=  $:  content=((mop @da data) gth)
          effective-time=@da
          child-key=[@tas @tas]
          child-file=file
          fk=outbound-fk-entry
          parent-row-key=(list @)
          child-pk=(list @)
          acc-data=data
          edit-time=@da
          ==
  ^-  [data file]
  =/  parent-table-key=[@tas @tas]  reference-table.fk
  =/  edit=constrained-value-edit  [%add parent-row-key child-pk]
  ?:  =(parent-table-key child-key)
    =.  child-file
      %:  apply-constrained-value-edit-to-parent-file  child-file
                                                       child-key
                                                       constrained-columns.fk
                                                       edit
                                                       edit-time
                                                       ==
    [acc-data child-file]
  =/  parent-file=file
        ?:  (~(has by files.acc-data) parent-table-key)
          (~(got by files.acc-data) parent-table-key)
        (get-content content effective-time parent-table-key)
  =.  parent-file
    %:  apply-constrained-value-edit-to-parent-file  parent-file
                                                     child-key
                                                     constrained-columns.fk
                                                     edit
                                                     edit-time
                                                     ==
  =.  files.acc-data  (~(put by files.acc-data) parent-table-key parent-file)
  [acc-data child-file]
::
++  apply-update-constrained-values
  ::  Move in the parent constrained values the reference of each updated
  ::  row for each outbound FOREIGN KEY fks
  |=  $:  content=((mop @da data) gth)
          effective-time=@da
          child-key=[@tas @tas]
          child-key-cols=(list @tas)
          child-file=file
          pairs=(list [old=indexed-row new=indexed-row])
          fks=(list outbound-fk-entry)
          acc-data=data
          edit-time=@da
          ==
  ^-  [data file]
  ?~  fks  [acc-data child-file]
  =/  updated=[data file]
        %:  apply-update-constrained-value-fk  content
                                               effective-time
                                               child-key
                                               child-key-cols
                                               child-file
                                               pairs
                                               i.fks
                                               acc-data
                                               edit-time
                                               ==
  %=  $
    fks         t.fks
    child-file  +.updated
    acc-data    -.updated
  ==
::
++  apply-update-constrained-value-fk
  ::  Move in the parent constrained values the reference of each updated
  ::  row for FOREIGN KEY fk, when its parent key or primary key changed
  |=  $:  content=((mop @da data) gth)
          effective-time=@da
          child-key=[@tas @tas]
          child-key-cols=(list @tas)
          child-file=file
          pairs=(list [old=indexed-row new=indexed-row])
          fk=outbound-fk-entry
          acc-data=data
          edit-time=@da
          ==
  ^-  [data file]
  ?~  pairs  [acc-data child-file]
  =/  pair=[old=indexed-row new=indexed-row]  i.pairs
  =/  tuples=constrained-value-row-tuples
        %:  outbound-fk-row-move-tuples
              data.old.pair
              data.new.pair
              child-key-cols
              fk
              ==
  =/  updated=[data file]
        ?:  ?&  =(old-parent-key.tuples new-parent-key.tuples)
                =(old-child-pk.tuples new-child-pk.tuples)
                ==
          [acc-data child-file]
        %:  move-update-constrained-value-reference  content
                                                     effective-time
                                                     child-key
                                                     child-file
                                                     fk
                                                     tuples
                                                     acc-data
                                                     edit-time
                                                     ==
  %=  $
    pairs       t.pairs
    child-file  +.updated
    acc-data    -.updated
  ==
::
++  move-update-constrained-value-reference
  ::  Move a child row reference from its old to its new parent key and
  ::  primary key in the constrained values of the parent of fk.  A
  ::  self-referencing table edits child-file.
  |=  $:  content=((mop @da data) gth)
          effective-time=@da
          child-key=[@tas @tas]
          child-file=file
          fk=outbound-fk-entry
          tuples=constrained-value-row-tuples
          acc-data=data
          edit-time=@da
          ==
  ^-  [data file]
  =/  parent-table-key=[@tas @tas]  reference-table.fk
  =/  edit=constrained-value-edit  :*  %move
                                       old-parent-key.tuples
                                       new-parent-key.tuples
                                       old-child-pk.tuples
                                       new-child-pk.tuples
                                       ==
  ?:  =(parent-table-key child-key)
    =.  child-file
      %:  apply-constrained-value-edit-to-parent-file  child-file
                                                       child-key
                                                       constrained-columns.fk
                                                       edit
                                                       edit-time
                                                       ==
    [acc-data child-file]
  =/  parent-file=file
        ?:  (~(has by files.acc-data) parent-table-key)
          (~(got by files.acc-data) parent-table-key)
        (get-content content effective-time parent-table-key)
  =.  parent-file
    %:  apply-constrained-value-edit-to-parent-file  parent-file
                                                     child-key
                                                     constrained-columns.fk
                                                     edit
                                                     edit-time
                                                     ==
  =.  files.acc-data  (~(put by files.acc-data) parent-table-key parent-file)
  [acc-data child-file]
::
++  apply-delete-constrained-values
  ::  Remove from the parent constrained values the reference of each
  ::  deleted row for each outbound FOREIGN KEY fks
  |=  $:  content=((mop @da data) gth)
          effective-time=@da
          child-key=[@tas @tas]
          child-key-cols=(list @tas)
          child-file=file
          rows=(list indexed-row)
          fks=(list outbound-fk-entry)
          acc-data=data
          edit-time=@da
          ==
  ^-  [data file]
  ?~  fks  [acc-data child-file]
  =/  updated=[data file]
        %:  apply-delete-constrained-value-fk  content
                                               effective-time
                                               child-key
                                               child-key-cols
                                               child-file
                                               rows
                                               i.fks
                                               acc-data
                                               edit-time
                                               ==
  %=  $
    fks         t.fks
    child-file  +.updated
    acc-data    -.updated
  ==
::
++  apply-delete-constrained-value-fk
  ::  Remove from the parent constrained values the reference of each
  ::  deleted row for FOREIGN KEY fk
  |=  $:  content=((mop @da data) gth)
          effective-time=@da
          child-key=[@tas @tas]
          child-key-cols=(list @tas)
          child-file=file
          rows=(list indexed-row)
          fk=outbound-fk-entry
          acc-data=data
          edit-time=@da
          ==
  ^-  [data file]
  ?~  rows  [acc-data child-file]
  =/  tuples=[parent-key=(list @) child-pk=(list @)]
        %:  outbound-fk-row-tuples  data.i.rows
                                    child-key-cols
                                    fk
                                    ==
  =/  updated=[data file]
        %:  remove-delete-constrained-value-reference  content
                                                       effective-time
                                                       child-key
                                                       child-file
                                                       fk
                                                       parent-key.tuples
                                                       child-pk.tuples
                                                       acc-data
                                                       edit-time
                                                       ==
  %=  $
    rows        t.rows
    child-file  +.updated
    acc-data    -.updated
  ==
::
++  remove-delete-constrained-value-reference
  ::  Remove the reference of child row child-pk to parent row
  ::  parent-row-key from the constrained values of the parent of fk.  A
  ::  self-referencing table edits child-file.
  |=  $:  content=((mop @da data) gth)
          effective-time=@da
          child-key=[@tas @tas]
          child-file=file
          fk=outbound-fk-entry
          parent-row-key=(list @)
          child-pk=(list @)
          acc-data=data
          edit-time=@da
          ==
  ^-  [data file]
  =/  parent-table-key=[@tas @tas]  reference-table.fk
  =/  edit=constrained-value-edit  [%remove parent-row-key child-pk]
  ?:  =(parent-table-key child-key)
    =.  child-file
      %:  apply-constrained-value-edit-to-parent-file  child-file
                                                       child-key
                                                       constrained-columns.fk
                                                       edit
                                                       edit-time
                                                       ==
    [acc-data child-file]
  =/  parent-file=file
        ?:  (~(has by files.acc-data) parent-table-key)
          (~(got by files.acc-data) parent-table-key)
        (get-content content effective-time parent-table-key)
  =.  parent-file
    %:  apply-constrained-value-edit-to-parent-file  parent-file
                                                     child-key
                                                     constrained-columns.fk
                                                     edit
                                                     edit-time
                                                     ==
  =.  files.acc-data  (~(put by files.acc-data) parent-table-key parent-file)
  [acc-data child-file]
::
++  clear-constrained-values-on-parent-file
  ::  Clear the constrained values of the incoming FOREIGN KEY of child-key
  ::  on source-cols in parent-file
  |=  $:  parent-file=file
          child-key=[@tas @tas]
          source-cols=(list @tas)
          clear-time=@da
          ==
  ^-  file
  =/  incoming=foreign-constraint
        %^  find-canonical-incoming-fk  foreign-constraints.parent-file
                                        child-key
                                        source-cols
  =.  constrained-values.incoming  *constrained-values
  =.  foreign-constraints.parent-file
        %:  replace-canonical-incoming-fk
              foreign-constraints.parent-file
              child-key
              source-cols
              incoming
              ==
  =.  tmsp.parent-file  clear-time
  parent-file
::
++  clear-all-incoming-constrained-values
  ::  Clear the constrained values of every incoming FOREIGN KEY of
  ::  parent-file
  |=  [parent-file=file clear-time=@da]
  ^-  file
  =.  foreign-constraints.parent-file
    %+  turn  foreign-constraints.parent-file
    |=  incoming=foreign-constraint
    =.  constrained-values.incoming  *constrained-values
    incoming
  =.  tmsp.parent-file  clear-time
  parent-file
::
++  clear-outbound-constrained-values
  ::  Clear in each parent of fks the constrained values of child-key, as
  ::  when its rows are truncated
  |=  $:  content=((mop @da data) gth)
          effective-time=@da
          child-key=[@tas @tas]
          child-file=file
          fks=(list outbound-fk-entry)
          acc-data=data
          clear-time=@da
          ==
  ^-  [data file]
  ?~  fks  [acc-data child-file]
  =/  cleared=[data file]  %:  clear-outbound-constrained-value  content
                                                                 effective-time
                                                                 child-key
                                                                 child-file
                                                                 i.fks
                                                                 acc-data
                                                                 clear-time
                                                                 ==
  %=  $
    fks         t.fks
    child-file  +.cleared
    acc-data    -.cleared
  ==
::
++  clear-outbound-constrained-value
  ::  Clear in the parent of fk the constrained values of child-key.  A
  ::  self-referencing table edits child-file.
  |=  $:  content=((mop @da data) gth)
          effective-time=@da
          child-key=[@tas @tas]
          child-file=file
          fk=outbound-fk-entry
          acc-data=data
          clear-time=@da
          ==
  ^-  [data file]
  =/  parent-table-key=[@tas @tas]  reference-table.fk
  ?:  =(parent-table-key child-key)
    =.  child-file
      %:  clear-constrained-values-on-parent-file  child-file
                                                   child-key
                                                   constrained-columns.fk
                                                   clear-time
                                                   ==
    [acc-data child-file]
  =/  parent-file=file
        ?:  (~(has by files.acc-data) parent-table-key)
          (~(got by files.acc-data) parent-table-key)
        (get-content content effective-time parent-table-key)
  =.  parent-file
    %:  clear-constrained-values-on-parent-file
          parent-file
          child-key
          constrained-columns.fk
          clear-time
          ==
  =.  files.acc-data  (~(put by files.acc-data) parent-table-key parent-file)
  [acc-data child-file]
::
++  outbound-fks-for-columns
  ::  The distinct outbound FOREIGN KEYs on any of cols
  |=  [idx=outbound-fk-index cols=(list @tas)]
  ^-  (list outbound-fk-entry)
  =/  out=(list outbound-fk-entry)  ~
  |-
  ?~  cols  (flop out)
  =/  found=(unit (list outbound-fk-entry))  (~(get by idx) i.cols)
  =.  out
    ?~  found
      out
    (add-unique-outbound-entries u.found out)
  $(cols t.cols)
::
++  add-unique-outbound-entries
  ::  Prepend to out each of entries not already in it
  |=  [entries=(list outbound-fk-entry) out=(list outbound-fk-entry)]
  ^-  (list outbound-fk-entry)
  |-
  ?~  entries  out
  %=  $
    entries  t.entries
    out      ?:  (outbound-entry-exists out i.entries)  out
              [i.entries out]
  ==
::
++  outbound-entry-exists
  ::  %.y when entries has an entry of the same parent and columns as entry
  |=  [entries=(list outbound-fk-entry) entry=outbound-fk-entry]
  ^-  ?
  ?~  entries  %.n
  ?:  ?&  =(reference-table.i.entries reference-table.entry)
          =(constrained-columns.i.entries constrained-columns.entry)
          =(reference-columns.i.entries reference-columns.entry)
          ==
    %.y
  $(entries t.entries)
::
++  assert-child-fks
  ::  Crash when a row has a FOREIGN KEY of fks with no parent row
  |=  $:  op=@tas
          tbls=tables
          content=((mop @da data) gth)
          effective-time=@da
          child-key=[@tas @tas]
          child-file=file
          rows=(list indexed-row)
          fks=(list outbound-fk-entry)
          ==
  ^-  ~
  ?~  fks  ~
  |-
  ?~  rows  ~
  =/  dummy  %:  assert-row-child-fks  op
                                       tbls
                                       content
                                       effective-time
                                       child-key
                                       child-file
                                       data.i.rows
                                       fks
                                       ==
  $(rows t.rows)
::
++  assert-row-child-fks
  ::  Crash when row has a FOREIGN KEY of fks with no parent row
  |=  $:  op=@tas
          tbls=tables
          content=((mop @da data) gth)
          effective-time=@da
          child-key=[@tas @tas]
          child-file=file
          row=(map @tas @)
          fks=(list outbound-fk-entry)
          ==
  ^-  ~
  ?~  fks  ~
  =/  dummy  %:  assert-one-child-fk  op
                                      tbls
                                      content
                                      effective-time
                                      child-key
                                      child-file
                                      row
                                      i.fks
                                      ==
  $(fks t.fks)
::
++  assert-one-child-fk
  ::  Crash when the FOREIGN KEY fk of row has no parent row
  |=  $:  op=@tas
          tbls=tables
          content=((mop @da data) gth)
          effective-time=@da
          child-key=[@tas @tas]
          child-file=file
          row=(map @tas @)
          fk=outbound-fk-entry
          ==
  ^-  ~
  =/  parent-key=[@tas @tas]  reference-table.fk
  =/  parent-table=table  (~(got by tbls) parent-key)
  =/  parent-file=file  ?:  =(parent-key child-key)
                          child-file
                        (get-content content effective-time parent-key)
  =/  parent-primary-key  (pri-key key.pri-indx.parent-table)
  =/  fk-key=(list @)  (fk-row-values row constrained-columns.fk)
  ?.  (has:parent-primary-key pri-idx.parent-file fk-key)
    (fk-parent-not-found op)
  ~
::
++  fk-parent-not-found
  ::  Crash with the FOREIGN KEY parent not found message of op
  |=  op=@tas
  ^-  ~
  ?:  =(%insert op)
    ~|("INSERT: FOREIGN KEY parent key not found" !!)
  ?:  =(%upsert op)
    ~|("UPSERT: FOREIGN KEY parent key not found" !!)
  ~|("UPDATE: FOREIGN KEY parent key not found" !!)
::
++  fk-row-values
  ::  The values of cols in row, in cols order
  |=  [row=(map @tas @) cols=(list @tas)]
  ^-  (list @)
  =/  values=(list @)  ~
  |-
  ?~  cols  (flop values)
  %=  $
    cols    t.cols
    values  [(~(got by row) i.cols) values]
  ==
::
++  assert-delete-restrict
  ::  Crash when an ON DELETE RESTRICT child row references a deleted row
  |=  $:  op=tape
          content=((mop @da data) gth)
          effective-time=@da
          parent-key=[@tas @tas]
          parent-file=file
          constraints=(list foreign-constraint)
          deleted-rows=(list indexed-row)
          ==
  ^-  ~
  ?~  deleted-rows  ~
  |-
  ?~  constraints  ~
  ?.  =(on-delete.actions.i.constraints %restrict)
    $(constraints t.constraints)
  =/  child-key=[@tas @tas]  constrained-table.i.constraints
  =/  child-file=file
        ?:  =(child-key parent-key)
          parent-file
        (get-content content effective-time child-key)
  =/  dummy  %:  assert-delete-restrict-constraint
                 op
                 child-file
                 constrained-columns.i.constraints
                 deleted-rows
                 ==
  $(constraints t.constraints)
::
++  assert-delete-restrict-constraint
  ::  Crash when a row of child-file references a deleted row on source-cols
  |=  $:  op=tape
          child-file=file
          source-cols=(list @tas)
          deleted-rows=(list indexed-row)
          ==
  ^-  ~
  ?~  deleted-rows  ~
  ?:  %^  child-has-fk-reference  indexed-rows.child-file
                                  source-cols
                                  key.i.deleted-rows
    ~|  %+  weld  op  ": FOREIGN KEY restrict violation"
        !!
  $(deleted-rows t.deleted-rows)
::
++  assert-update-restrict
  ::  Crash when an ON UPDATE RESTRICT child row references a row whose key
  ::  changed
  |=  $:  content=((mop @da data) gth)
          effective-time=@da
          parent-key=[@tas @tas]
          parent-file=file
          constraints=(list foreign-constraint)
          changed-rows=(list indexed-row)
          ==
  ^-  ~
  ?~  changed-rows  ~
  |-
  ?~  constraints  ~
  ?.  =(on-update.actions.i.constraints %restrict)
    $(constraints t.constraints)
  =/  child-key=[@tas @tas]  constrained-table.i.constraints
  =/  child-file=file
        ?:  =(child-key parent-key)
          parent-file
        (get-content content effective-time child-key)
  =/  dummy
        %:  assert-update-restrict-constraint
              child-file
              constrained-columns.i.constraints
              changed-rows
              ==
  $(constraints t.constraints)
::
++  assert-update-restrict-constraint
  ::  Crash when a row of child-file references a changed row on source-cols
  |=  $:  child-file=file
          source-cols=(list @tas)
          changed-rows=(list indexed-row)
          ==
  ^-  ~
  ?~  changed-rows  ~
  ?:  %^  child-has-fk-reference  indexed-rows.child-file
                                  source-cols
                                  key.i.changed-rows
    ~|("UPDATE: FOREIGN KEY restrict violation" !!)
  $(changed-rows t.changed-rows)
::
++  changed-parent-key-rows
  ::  The old rows whose key differs from the new row in the same position
  |=  [old-rows=(list indexed-row) new-rows=(list indexed-row)]
  ^-  (list indexed-row)
  =/  changed=(list indexed-row)  ~
  |-
  ?~  old-rows
    (flop changed)
  ?~  new-rows
    (flop changed)
  %=  $
    old-rows  t.old-rows
    new-rows  t.new-rows
    changed   ?:  =(key.i.old-rows key.i.new-rows)
                changed
              [i.old-rows changed]
  ==
::
++  changed-parent-key-pairs
  ::  The old and new row pairs, by position, whose key changed
  |=  [old-rows=(list indexed-row) new-rows=(list indexed-row)]
  ^-  (list [old=indexed-row new=indexed-row])
  =/  changed=(list [old=indexed-row new=indexed-row])  ~
  |-
  ?~  old-rows
    (flop changed)
  ?~  new-rows
    (flop changed)
  %=  $
    old-rows  t.old-rows
    new-rows  t.new-rows
    changed   ?:  =(key.i.old-rows key.i.new-rows)
                changed
              [[i.old-rows i.new-rows] changed]
  ==
::
++  changed-row-pairs
  ::  The old and new row pairs, by position, that differ
  |=  [old-rows=(list indexed-row) new-rows=(list indexed-row)]
  ^-  (list [old=indexed-row new=indexed-row])
  =/  changed=(list [old=indexed-row new=indexed-row])  ~
  |-
  ?~  old-rows
    (flop changed)
  ?~  new-rows
    (flop changed)
  %=  $
    old-rows  t.old-rows
    new-rows  t.new-rows
    changed   ?:  =(i.old-rows i.new-rows)
                changed
              [[i.old-rows i.new-rows] changed]
  ==
::
++  child-has-fk-reference
  ::  %.y when a child row references parent-row-key on source-cols
  |=  $:  child-rows=(list indexed-row)
          source-cols=(list @tas)
          parent-row-key=(list @)
          ==
  ^-  ?
  ?~  child-rows  %.n
  ?:  =((fk-row-values data.i.child-rows source-cols) parent-row-key)
    %.y
  $(child-rows t.child-rows)
::
++  apply-update-cascades
  ::  Apply each ON UPDATE CASCADE constraint of a parent to its changed
  ::  keys
  |=  $:  tbls=tables
          content=((mop @da data) gth)
          effective-time=@da
          now=@da
          parent-key=[@tas @tas]
          parent-file=file
          constraints=(list foreign-constraint)
          changed-pairs=(list [old=indexed-row new=indexed-row])
          cur-data=data
          ==
  ^-  [data file]
  ?~  changed-pairs  [cur-data parent-file]
  |-
  ?~  constraints  [cur-data parent-file]
  ?.  =(on-update.actions.i.constraints %cascade)
    $(constraints t.constraints)
  =/  cascaded=[data file]
        %:  apply-update-cascade-constraint  tbls
                                             content
                                             effective-time
                                             now
                                             parent-key
                                             parent-file
                                             i.constraints
                                             changed-pairs
                                             cur-data
                                             ==
  %=  $
    constraints  t.constraints
    cur-data     -.cascaded
    parent-file  +.cascaded
  ==
::
++  apply-update-cascade-constraint
  ::  Set the FOREIGN KEY of each child row of constraint referencing a
  ::  changed parent key to its new key, maintaining the constrained values
  ::  of the child's parents and its primary index
  |=  $:  tbls=tables
          content=((mop @da data) gth)
          effective-time=@da
          now=@da
          parent-key=[@tas @tas]
          parent-file=file
          constraint=foreign-constraint
          changed-pairs=(list [old=indexed-row new=indexed-row])
          cur-data=data
          ==
  ^-  [data file]
  =/  child-key=[@tas @tas]  constrained-table.constraint
  =/  child-table=table      (~(got by tbls) child-key)
  =/  child-file=file
        ?:  =(child-key parent-key)
          parent-file
        ?:  (~(has by files.cur-data) child-key)
          (~(got by files.cur-data) child-key)
        (get-content content effective-time child-key)
  =/  old-child-rows=(list indexed-row)  indexed-rows.child-file
  =.  indexed-rows.child-file
        %+  turn  indexed-rows.child-file
        |=  row=indexed-row
        =/  updates=(list [@tas @])  %:  update-cascade-row-updates
                                         row
                                         constrained-columns.constraint
                                         changed-pairs
                                         ==
        ?~  updates
          row
        (update-key row updates key.pri-indx.child-table columns.child-table)
  =/  child-row-pairs=(list [old=indexed-row new=indexed-row])
        (changed-row-pairs old-child-rows indexed-rows.child-file)
  =.  files.cur-data
        ?:  =(child-key parent-key)
          files.cur-data
        (~(put by files.cur-data) parent-key parent-file)
  =/  child-key-cols=(list @tas)
        %+  turn  key.pri-indx.child-table
        |=(col=key-column:ast name.col)
  =/  child-fks=(list outbound-fk-entry)
        (collect-outbound-fks outbound-fk-index.child-table)
  =/  constrained=[data file]
        %:  apply-update-constrained-values  content
                                             effective-time
                                             child-key
                                             child-key-cols
                                             child-file
                                             child-row-pairs
                                             child-fks
                                             cur-data
                                             now
                                             ==
  =.  cur-data    -.constrained
  =.  child-file  +.constrained
  =.  parent-file
        ?:  =(child-key parent-key)
          child-file
        (~(got by files.cur-data) parent-key)
  =.  tmsp.child-file  now
  =.  child-file       (rebuild-primary-index child-table child-file)
  ?:  =(child-key parent-key)
    [cur-data child-file]
  =.  files.cur-data  (~(put by files.cur-data) child-key child-file)
  [cur-data parent-file]
::
++  update-cascade-row-updates
  ::  The updates of a child row whose FOREIGN KEY matches the old key of a
  ::  changed pair: source-cols set to the new key, else ~
  |=  $:  child-row=indexed-row
          source-cols=(list @tas)
          changed-pairs=(list [old=indexed-row new=indexed-row])
          ==
  ^-  (list [@tas @])
  =/  child-fk-key=(list @)  (fk-row-values data.child-row source-cols)
  |-
  ?~  changed-pairs  ~
  =/  pair=[old=indexed-row new=indexed-row]  i.changed-pairs
  ?:  =(child-fk-key key.old.pair)
    (pair-cols-values source-cols key.new.pair)
  $(changed-pairs t.changed-pairs)
::
++  pair-cols-values
  ::  Pair each of cols with the value in the same position
  |=  [cols=(list @tas) values=(list @)]
  ^-  (list [@tas @])
  =/  out=(list [@tas @])  ~
  |-
  ?~  cols  (flop out)
  ?~  values  (flop out)
  %=  $
    cols    t.cols
    values  t.values
    out     [[i.cols i.values] out]
  ==
::
++  apply-update-set-defaults
  ::  Apply each ON UPDATE SET DEFAULT constraint of a parent to its changed
  ::  keys
  |=  $:  tbls=tables
          content=((mop @da data) gth)
          effective-time=@da
          now=@da
          parent-key=[@tas @tas]
          parent-file=file
          constraints=(list foreign-constraint)
          changed-pairs=(list [old=indexed-row new=indexed-row])
          cur-data=data
          ==
  ^-  [data file]
  ?~  changed-pairs  [cur-data parent-file]
  |-
  ?~  constraints  [cur-data parent-file]
  ?.  =(on-update.actions.i.constraints %set-default)
    $(constraints t.constraints)
  =/  defaulted=[data file]
        %:  apply-update-set-default-constraint  tbls
                                                 content
                                                 effective-time
                                                 now
                                                 parent-key
                                                 parent-file
                                                 i.constraints
                                                 changed-pairs
                                                 cur-data
                                                 ==
  %=  $
    constraints  t.constraints
    cur-data     -.defaulted
    parent-file  +.defaulted
  ==
::
++  apply-update-set-default-constraint
  ::  Set to default the FOREIGN KEY of each child row of constraint
  ::  referencing a changed parent key, maintaining the constrained values of
  ::  the child's parents and its primary index.  The default key must be a
  ::  parent row.
  |=  $:  tbls=tables
          content=((mop @da data) gth)
          effective-time=@da
          now=@da
          parent-key=[@tas @tas]
          parent-file=file
          constraint=foreign-constraint
          changed-pairs=(list [old=indexed-row new=indexed-row])
          cur-data=data
          ==
  ^-  [data file]
  =/  child-key=[@tas @tas]  constrained-table.constraint
  =/  child-table=table      (~(got by tbls) child-key)
  =/  child-file=file
        ?:  =(child-key parent-key)
          parent-file
        ?:  (~(has by files.cur-data) child-key)
          (~(got by files.cur-data) child-key)
        (get-content content effective-time child-key)
  =/  updates=(list [@tas @])
        (default-updates constrained-columns.constraint columns.child-table)
  =/  default-key=(list @)  (turn updates |=(u=[@tas @] +.u))
  =/  parent-table=table  (~(got by tbls) parent-key)
  =/  dummy  %^  assert-update-set-default-parent  parent-table
                                                   parent-file
                                                   default-key
  =/  old-child-rows=(list indexed-row)  indexed-rows.child-file
  =.  indexed-rows.child-file
        %+  turn  indexed-rows.child-file
        |=  row=indexed-row
        ?:  %^  child-row-matches-changed  row
                                           constrained-columns.constraint
                                           changed-pairs
          (update-key row updates key.pri-indx.child-table columns.child-table)
        row
  =/  child-row-pairs=(list [old=indexed-row new=indexed-row])
        (changed-row-pairs old-child-rows indexed-rows.child-file)
  =.  files.cur-data
        ?:  =(child-key parent-key)
          files.cur-data
        (~(put by files.cur-data) parent-key parent-file)
  =/  child-key-cols=(list @tas)
        %+  turn  key.pri-indx.child-table
        |=(col=key-column:ast name.col)
  =/  child-fks=(list outbound-fk-entry)
        (collect-outbound-fks outbound-fk-index.child-table)
  =/  constrained=[data file]
        %:  apply-update-constrained-values  content
                                             effective-time
                                             child-key
                                             child-key-cols
                                             child-file
                                             child-row-pairs
                                             child-fks
                                             cur-data
                                             now
                                             ==
  =.  cur-data    -.constrained
  =.  child-file  +.constrained
  =.  parent-file
        ?:  =(child-key parent-key)
          child-file
        (~(got by files.cur-data) parent-key)
  =.  tmsp.child-file  now
  =.  child-file       (rebuild-primary-index child-table child-file)
  ?:  =(child-key parent-key)
    [cur-data child-file]
  =.  files.cur-data  (~(put by files.cur-data) child-key child-file)
  [cur-data parent-file]
::
++  child-row-matches-changed
  ::  %.y when a child row references the old key of a changed pair
  |=  $:  child-row=indexed-row
          source-cols=(list @tas)
          changed-pairs=(list [old=indexed-row new=indexed-row])
          ==
  ^-  ?
  =/  child-fk-key=(list @)  (fk-row-values data.child-row source-cols)
  |-
  ?~  changed-pairs  %.n
  =/  pair=[old=indexed-row new=indexed-row]  i.changed-pairs
  ?:  =(child-fk-key key.old.pair)  %.y
  $(changed-pairs t.changed-pairs)
::
++  assert-update-set-default-parent
  ::  Crash when default-key is not a parent row
  |=  [parent-table=table parent-file=file default-key=(list @)]
  ^-  ~
  =/  parent-primary-key  (pri-key key.pri-indx.parent-table)
  ?.  (has:parent-primary-key pri-idx.parent-file default-key)
    ~|("UPDATE: FOREIGN KEY SET DEFAULT parent bunt key not found" !!)
  ~
::
++  apply-truncate-cascades
  ::  Apply each ON DELETE CASCADE constraint of a truncated parent
  |=  $:  tbls=tables
          content=((mop @da data) gth)
          effective-time=@da
          now=@da
          parent-key=[@tas @tas]
          parent-file=file
          constraints=(list foreign-constraint)
          cur-data=data
          ==
  ^-  [data file]
  |-
  ?~  constraints  [cur-data parent-file]
  ?.  =(on-delete.actions.i.constraints %cascade)
    $(constraints t.constraints)
  =/  cascaded=[data file]
        %:  apply-truncate-cascade-constraint  tbls
                                               content
                                               effective-time
                                               now
                                               parent-key
                                               parent-file
                                               i.constraints
                                               cur-data
                                               ==
  %=  $
    constraints  t.constraints
    cur-data     -.cascaded
    parent-file  +.cascaded
  ==
::
++  apply-truncate-cascade-constraint
  ::  Truncate the child table of constraint, clearing its references in the
  ::  constrained values of its parents
  |=  $:  tbls=tables
          content=((mop @da data) gth)
          effective-time=@da
          now=@da
          parent-key=[@tas @tas]
          parent-file=file
          constraint=foreign-constraint
          cur-data=data
          ==
  ^-  [data file]
  =/  child-key=[@tas @tas]  constrained-table.constraint
  =/  child-table=table      (~(got by tbls) child-key)
  =/  child-file=file  ?:  =(child-key parent-key)
                         parent-file
                       ?:  (~(has by files.cur-data) child-key)
                         (~(got by files.cur-data) child-key)
                       (get-content content effective-time child-key)
  ?:  =(rowcount.child-file 0)
    [cur-data parent-file]
  =.  files.cur-data
        ?:  =(child-key parent-key)
          files.cur-data
        (~(put by files.cur-data) parent-key parent-file)
  =/  child-fks=(list outbound-fk-entry)
        (collect-outbound-fks outbound-fk-index.child-table)
  =/  cleared=[data file]
        %:  clear-outbound-constrained-values  content
                                               effective-time
                                               child-key
                                               child-file
                                               child-fks
                                               cur-data
                                               now
                                               ==
  =.  cur-data    -.cleared
  =.  child-file  +.cleared
  =.  parent-file
        ?:  =(child-key parent-key)
          child-file
        (~(got by files.cur-data) parent-key)
  =.  pri-idx.child-file       ~
  =.  indexed-rows.child-file  ~
  =.  rowcount.child-file      0
  =.  tmsp.child-file          now
  ?:  =(child-key parent-key)
    [cur-data child-file]
  =.  files.cur-data  (~(put by files.cur-data) child-key child-file)
  [cur-data parent-file]
::
++  apply-delete-cascades
  ::  Apply each ON DELETE CASCADE constraint of a parent to its deleted
  ::  rows
  |=  $:  tbls=tables
          content=((mop @da data) gth)
          effective-time=@da
          now=@da
          parent-key=[@tas @tas]
          parent-file=file
          constraints=(list foreign-constraint)
          deleted-rows=(list indexed-row)
          cur-data=data
          ==
  ^-  [data file]
  ?~  deleted-rows  [cur-data parent-file]
  |-
  ?~  constraints  [cur-data parent-file]
  ?.  =(on-delete.actions.i.constraints %cascade)
    $(constraints t.constraints)
  =/  cascaded=[data file]
        %:  apply-delete-cascade-constraint  tbls
                                             content
                                             effective-time
                                             now
                                             parent-key
                                             parent-file
                                             i.constraints
                                             deleted-rows
                                             cur-data
                                             ==
  %=  $
    constraints  t.constraints
    cur-data     -.cascaded
    parent-file  +.cascaded
  ==
::
++  apply-delete-cascade-constraint
  ::  Delete each child row of constraint referencing a deleted row,
  ::  maintaining the constrained values of the child's parents
  |=  $:  tbls=tables
          content=((mop @da data) gth)
          effective-time=@da
          now=@da
          parent-key=[@tas @tas]
          parent-file=file
          constraint=foreign-constraint
          deleted-rows=(list indexed-row)
          cur-data=data
          ==
  ^-  [data file]
  =/  child-key=[@tas @tas]  constrained-table.constraint
  =/  child-table=table      (~(got by tbls) child-key)
  =/  child-file=file
        ?:  =(child-key parent-key)
          parent-file
        ?:  (~(has by files.cur-data) child-key)
          (~(got by files.cur-data) child-key)
        (get-content content effective-time child-key)
  =/  matching-rows=(list indexed-row)
        %+  skim  indexed-rows.child-file
                  |=  a=indexed-row
                  %:  child-row-matches-deleted
                        a
                        constrained-columns.constraint
                        deleted-rows
                        ==
  =/  kept-rows=(list indexed-row)
        %+  skim  indexed-rows.child-file
                  |=  a=indexed-row
                  =/  matches=?
                        %:  child-row-matches-deleted
                            a
                            constrained-columns.constraint
                            deleted-rows
                            ==
                  !matches
  ?:  =((lent kept-rows) rowcount.child-file)
    [cur-data parent-file]
  =.  files.cur-data
        ?:  =(child-key parent-key)
          files.cur-data
        (~(put by files.cur-data) parent-key parent-file)
  =/  child-key-cols=(list @tas)
        %+  turn  key.pri-indx.child-table
        |=(col=key-column:ast name.col)
  =/  child-fks=(list outbound-fk-entry)
        (collect-outbound-fks outbound-fk-index.child-table)
  =/  constrained=[data file]
        %:  apply-delete-constrained-values  content
                                             effective-time
                                             child-key
                                             child-key-cols
                                             child-file
                                             matching-rows
                                             child-fks
                                             cur-data
                                             now
                                             ==
  =.  cur-data    -.constrained
  =.  child-file  +.constrained
  =.  parent-file
        ?:  =(child-key parent-key)
          child-file
        (~(got by files.cur-data) parent-key)
  =.  indexed-rows.child-file  kept-rows
  =.  rowcount.child-file      (lent kept-rows)
  =.  tmsp.child-file          now
  =.  child-file               (rebuild-primary-index child-table child-file)
  ?:  =(child-key parent-key)
    [cur-data child-file]
  =.  files.cur-data  (~(put by files.cur-data) child-key child-file)
  [cur-data parent-file]
::
++  apply-delete-set-defaults
  ::  Apply each ON DELETE SET DEFAULT constraint of a parent to its deleted
  ::  rows
  |=  $:  op=tape
          tbls=tables
          content=((mop @da data) gth)
          effective-time=@da
          now=@da
          parent-key=[@tas @tas]
          parent-file=file
          constraints=(list foreign-constraint)
          deleted-rows=(list indexed-row)
          cur-data=data
          ==
  ^-  [data file]
  ?~  deleted-rows  [cur-data parent-file]
  |-
  ?~  constraints  [cur-data parent-file]
  ?.  =(on-delete.actions.i.constraints %set-default)
    $(constraints t.constraints)
  =/  defaulted=[data file]
        %:  apply-delete-set-default-constraint  op
                                                 tbls
                                                 content
                                                 effective-time
                                                 now
                                                 parent-key
                                                 parent-file
                                                 i.constraints
                                                 deleted-rows
                                                 cur-data
                                                 ==
  %=  $
    constraints  t.constraints
    cur-data     -.defaulted
    parent-file  +.defaulted
  ==
::
++  apply-delete-set-default-constraint
  ::  Set to default the FOREIGN KEY of each child row of constraint
  ::  referencing a deleted row, maintaining the constrained values of the
  ::  child's parents.  The default key must be a parent row not deleted.
  |=  $:  op=tape
          tbls=tables
          content=((mop @da data) gth)
          effective-time=@da
          now=@da
          parent-key=[@tas @tas]
          parent-file=file
          constraint=foreign-constraint
          deleted-rows=(list indexed-row)
          cur-data=data
          ==
  ^-  [data file]
  =/  child-key=[@tas @tas]  constrained-table.constraint
  =/  child-table=table      (~(got by tbls) child-key)
  =/  child-file=file
        ?:  =(child-key parent-key)
          parent-file
        ?:  (~(has by files.cur-data) child-key)
          (~(got by files.cur-data) child-key)
        (get-content content effective-time child-key)
  =/  matching-rows=(list indexed-row)
        %+  skim  indexed-rows.child-file
                  |=  a=indexed-row
                  %:  child-row-matches-deleted
                        a
                        constrained-columns.constraint
                        deleted-rows
                        ==
  ?~  matching-rows  [cur-data parent-file]
  =/  updates=(list [@tas @])
        (default-updates constrained-columns.constraint columns.child-table)
  =/  default-key=(list @)  (turn updates |=(u=[@tas @] +.u))
  =/  parent-table=table  (~(got by tbls) parent-key)
  =/  dummy
        %:  assert-delete-set-default-parent  op
                                              parent-table
                                              parent-file
                                              default-key
                                              deleted-rows
                                              ==
  =/  old-child-rows=(list indexed-row)  indexed-rows.child-file
  =.  indexed-rows.child-file
        %+  turn  indexed-rows.child-file
        |=  row=indexed-row
        =/  matches=?
              %:  child-row-matches-deleted  row
                                             constrained-columns.constraint
                                             deleted-rows
                                             ==
        ?:  matches
          (update-key row updates key.pri-indx.child-table columns.child-table)
        row
  =/  changed-pairs=(list [old=indexed-row new=indexed-row])
        (changed-row-pairs old-child-rows indexed-rows.child-file)
  =.  files.cur-data
        ?:  =(child-key parent-key)
          files.cur-data
        (~(put by files.cur-data) parent-key parent-file)
  =/  child-key-cols=(list @tas)
        %+  turn  key.pri-indx.child-table
        |=(col=key-column:ast name.col)
  =/  child-fks=(list outbound-fk-entry)
        (collect-outbound-fks outbound-fk-index.child-table)
  =/  constrained=[data file]
        %:  apply-update-constrained-values
              content
              effective-time
              child-key
              child-key-cols
              child-file
              changed-pairs
              child-fks
              cur-data
              now
              ==
  =.  cur-data    -.constrained
  =.  child-file  +.constrained
  =.  parent-file
        ?:  =(child-key parent-key)
          child-file
        (~(got by files.cur-data) parent-key)
  =.  tmsp.child-file  now
  =.  child-file       (rebuild-primary-index child-table child-file)
  ?:  =(child-key parent-key)
    [cur-data child-file]
  =.  files.cur-data  (~(put by files.cur-data) child-key child-file)
  [cur-data parent-file]
::
++  default-updates
  ::  The updates setting source-cols to their column defaults
  |=  [source-cols=(list @tas) cols=(list column:ast)]
  ^-  (list [@tas @])
  =/  cmap=(map @tas column:ast)  (malt (turn cols |=(c=column:ast [name.c c])))
  =/  updates=(list [@tas @])  ~
  |-
  ?~  source-cols  (flop updates)
  =/  col=column:ast  (~(got by cmap) i.source-cols)
  %=  $
    source-cols  t.source-cols
    updates      [[i.source-cols (default-column-value col)] updates]
  ==
::
++  default-column-value
  ::  The default value of a column, the bunt of its aura
  |=  col=column:ast
  ^-  @
  ?:  =(%da type.col)  *@da
  0
::
++  assert-delete-set-default-parent
  ::  Crash when default-key is not a parent row or is a deleted row
  |=  $:  op=tape
          parent-table=table
          parent-file=file
          default-key=(list @)
          deleted-rows=(list indexed-row)
          ==
  ^-  ~
  =/  parent-primary-key  (pri-key key.pri-indx.parent-table)
  ?.  (has:parent-primary-key pri-idx.parent-file default-key)
    ~|  %+  weld  op  ": FOREIGN KEY SET DEFAULT parent bunt key not found"
        !!
  ?:  (deleted-row-key-exists deleted-rows default-key)
    ~|  %+  weld  op  ": FOREIGN KEY SET DEFAULT parent bunt key not found"
        !!
  ~
::
++  deleted-row-key-exists
  ::  %.y when a deleted row has key row-key
  |=  [deleted-rows=(list indexed-row) row-key=(list @)]
  ^-  ?
  ?~  deleted-rows  %.n
  ?:  =(key.i.deleted-rows row-key)  %.y
  $(deleted-rows t.deleted-rows)
::
++  child-row-matches-deleted
  ::  %.y when a child row references a deleted row on source-cols
  |=  $:  child-row=indexed-row
          source-cols=(list @tas)
          deleted-rows=(list indexed-row)
          ==
  ^-  ?
  =/  child-fk-key=(list @)  (fk-row-values data.child-row source-cols)
  |-
  ?~  deleted-rows  %.n
  ?:  =(child-fk-key key.i.deleted-rows)
    %.y
  $(deleted-rows t.deleted-rows)
::
++  rebuild-primary-index
  ::  Rebuild the primary index of f from its rows
  |=  [tbl=table f=file]
  ^-  file
  =/  primary-key  (pri-key key.pri-indx.tbl)
  =/  comparator
        ~(order idx-comp `(list [@ta ?])`(reduce-key key.pri-indx.tbl))
  =.  pri-idx.f
      %+  gas:primary-key  *((mop (list @) (map @tas @)) comparator)
                           (turn indexed-rows.f |=(a=indexed-row +.a))
  f
::
++  row-cells
  ::  Create the saved row-wise file data.
  |=  [op=?(%insert %upsert) p=(list value-or-default:ast) q=(list column:ast)]
  ^-  (map @tas @)
  =/  cells  *(list [@tas @])
  |-
  ?~  p  (malt cells)
  %=  $
    cells  [(row-cell op -.p -.q) cells]
    p  +.p
    q  +.q
  ==
::
++  row-cells-and-keys
  ::  Build row map incrementally, no intermediate list or key-map.
  |=  [op=?(%insert %upsert) p=(list value-or-default:ast) q=(list column:ast)]
  ^-  (map @tas @)
  =/  cells  *(map @tas @)
  |-
  ?~  p  cells
  =/  cell=[@tas @]  (row-cell op -.p -.q)
  %=  $
    cells  (~(put by cells) -.cell +.cell)
    p  +.p
    q  +.q
  ==
::
++  row-cell
  ::  The cell of an INSERT or UPSERT value or DEFAULT for column q, its
  ::  value validated against the column aura
  |=  [op=?(%insert %upsert) p=value-or-default:ast q=column:ast]
  ^-  [@tas @]
  ?:  ?=(dime p)
    ?:  (value-type-compatible type.q p.p)
      :-  name.q
      (validate-aura-value op name.q type.q q.p)
    ?:  =(%insert op)
      ~|  "INSERT: type of column {<-.q>} {<+<.q>} ".
          "does not match input value type {<p.p>}"
          !!
    ~|  "UPSERT: type of column {<-.q>} {<+<.q>} ".
        "does not match input value type {<p.p>}"
        !!
  ?:  =(%default p)
    ?:  =(%da type.q)  [name.q *@da]                :: default to bunt
    [name.q 0]
  ~|("row cell {<p>} not supported" !!)
::
++  make-key-pick
  ::  The column name key paired with its value in column-lookup
  |=  [key=@tas column-lookup=(map @tas [aura @])]
  ^-  [@tas @]
  [key +:(~(got by column-lookup) key)]
::
++  crud-txn-has-rand
  ::  %.y when the scalars of a query or its CTEs use RAND
  |=  [scalars=(list scalar:ast) ctes=(list cte:ast)]
  ^-  ?
  ?|  (scalars-have-rand scalars)
      (ctes-have-rand ctes)
  ==
::
++  ctes-have-rand
  ::  %.y when a CTE uses RAND
  |=  ctes=(list cte:ast)
  ^-  ?
  %+  lien  ctes
  |=  c=cte:ast
  ?-  -.body.c
    %query      (query-has-rand +.body.c)
    %set-query  (set-query-has-rand +.body.c)
  ==
::
++  set-query-has-rand
  ::  %.y when a query of a set query uses RAND
  |=  sq=set-query:ast
  ^-  ?
  ?|  (query-has-rand head.sq)
      %+  lien  tail.sq
      |=  item=[op=set-op:ast =query:ast]
      (query-has-rand query.item)
  ==
::
++  query-has-rand
  ::  %.y when the scalars of a query use RAND
  |=  q=query:ast
  ^-  ?
  (scalars-have-rand scalars.q)
::
++  scalars-have-rand
  ::  %.y when a scalar uses RAND
  |=  scalars=(list scalar:ast)
  ^-  ?
  (lien scalars |=(s=scalar:ast (node-has-rand `scalar-node:ast`f.s)))
::
++  node-has-rand
  ::  %.y when a scalar node, or a node within it, is RAND
  |=  sn=scalar-node:ast
  ^-  ?
  ?:  ?=([%rand *] sn)  %.y
  %+  lien  (scalar-node-children sn)
  |=(n=scalar-node:ast ^$(sn n))
::
++  scalar-node-children
  ::  The scalar nodes directly within a scalar node
  |=  sn=scalar-node:ast
  ^-  (list scalar-node:ast)
  ::  exclude dime and scalar-name (atom payloads, no children)
  ::  also excludes concat with empty args (no children)
  ?:  ?=(@ +.sn)  ~
  ?+  -.sn  ~
    %arithmetic     ~[left.sn right.sn]
    %if-then-else   ~[then.sn else.sn]
  ::
    %case
      %+  weld  ?~(target.sn ~ ~[u.target.sn])
      %+  weld  (turn cases.sn |=(cwt=case-when-then:ast then.cwt))
      ?~(else.sn ~ ~[u.else.sn])
  ::
    %coalesce  data.sn
  ::  datetime
    %year      ~[date.sn]
    %month     ~[date.sn]
    %day       ~[time-expression.sn]
    %hour      ~[time-expression.sn]
    %minute    ~[time-expression.sn]
    %second    ~[time-expression.sn]
  ::
    %add-time       ~[time-expression.sn duration.sn]
    %subtract-time  ~[time-expression.sn duration.sn]
  ::  math
    %abs       ~[numeric-expression.sn]
    %acos      ~[numeric-expression.sn]
    %asin      ~[numeric-expression.sn]
    %atan      ~[numeric-expression.sn]
    %ceiling   ~[numeric-expression.sn]
    %cos       ~[numeric-expression.sn]
    %degrees   ~[numeric-expression.sn]
    %floor     ~[numeric-expression.sn]
    %sign      ~[numeric-expression.sn]
    %sin       ~[numeric-expression.sn]
    %tan       ~[numeric-expression.sn]
    %sqrt      ~[float-expression.sn]
    %atan2     ~[numeric-expression-1.sn numeric-expression-2.sn]
    %max       ~[numeric-expression-1.sn numeric-expression-2.sn]
    %min       ~[numeric-expression-1.sn numeric-expression-2.sn]
    %round     ~[numeric-expression.sn length.sn]
  ::
    %log
      ?~(base.sn ~[float-expression.sn] ~[float-expression.sn u.base.sn])
  ::  string
    %len       ~[string-expression.sn]
    %lower     ~[string-expression.sn]
    %reverse   ~[string-expression.sn]
    %upper     ~[string-expression.sn]
    %string    ~[numeric-expression.sn]
  ::
    %left       ~[string-expression.sn integer-expression.sn]
    %patindex   ~[string-expression.sn pattern.sn]
    %replicate  ~[string-expression.sn integer-expression.sn]
    %right      ~[string-expression.sn integer-expression.sn]
  ::
    %ltrim
      ?~  pattern.sn  ~[string-expression.sn]
      ~[string-expression.sn u.pattern.sn]
    %rtrim
      ?~  pattern.sn  ~[string-expression.sn]
      ~[string-expression.sn u.pattern.sn]
    %trim
      ?~  pattern.sn  ~[string-expression.sn]
      ~[string-expression.sn u.pattern.sn]
    %substring
      ?~  length.sn  ~[string-expression.sn start.sn]
      ~[string-expression.sn start.sn u.length.sn]
  ::
    %replace  ~[string-expression.sn pattern.sn replacement.sn]
    %stuff    ~[string-expression.sn start.sn length.sn replace.sn]
  ::
    %concat       args.sn
    %string-concat
      ?@(args.sn ~[delimiter.sn] [delimiter.sn args.sn])
    %quotestring
      ?~  quote.sn  ~[string-expression.sn]
      ~[string-expression.sn -.u.quote.sn +.u.quote.sn]
  ==
--
