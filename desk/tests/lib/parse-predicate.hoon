/-  ast=obelisk-ast
/+  parse,  *test
::
:: we frequently break the rules of unit and regression tests here
:: by testing more than one thing per result, otherwise there would
:: just be too many tests
::
:: each arm tests one urql command
::
:: common things to test
:: 1) basic command works producing AST object
:: 2) multiple ASTs
:: 3) all keywords are case ambivalent
:: 4) all names follow rules for faces
:: 5) all qualifier combinations work
::
:: -test /=urql=/tests/lib/parse/hoon ~
|%
::
::  predicate
::
::  re-used components
++  select-all-columns  [%select top=~ columns=~[[%all %all]]]
++  foo
  [[%unqualified-column 'foo' ~] ~ ~]
++  t1-foo
  :+  :^  %qualified-column
          [%qualified-table ~ %db1 %dbo %adoptions alias=[~ 'T1']]
          'foo'
          ~
      ~
      ~
++  a1-foo
  :+  :^  %qualified-column
          [%qualified-table ~ %db1 %dbo %adoptions alias=[~ 'A1']]
          'foo'
          ~
      ~
      ~
++  foo2
  [[%unqualified-column 'foo2' ~] ~ ~]
++  t1-foo2
  :+  :^  %qualified-column
          [%qualified-table ~ %db1 %dbo %adoptions alias=[~ 'T1']]
          'foo2'
          ~
      ~
      ~
++  foo3
  [[%unqualified-column 'foo3' ~] ~ ~]
++  t1-foo3
  :+  :^  %qualified-column
          [%qualified-table ~ %db1 %dbo %adoptions alias=[~ 'T1']]
          'foo3'
          ~
      ~
      ~
++  foo4
  [[%unqualified-column 'foo4' ~] ~ ~]
++  foo5
  [[%unqualified-column 'foo5' ~] ~ ~]
++  foo6
  [[%unqualified-column 'foo6' ~] ~ ~]
++  foo7
  [[%unqualified-column 'foo7' ~] ~ ~]
++  path
  [[%unqualified-column 'path' ~] ~ ~]
++  term
  [[%unqualified-column 'term' ~] ~ ~]
++  bar
  [[%unqualified-column 'bar' ~] ~ ~]
++  t2-bar
  :+  :^  %qualified-column
          [%qualified-table ~ %db1 %dbo %adoptions alias=[~ 'T2']]
          'bar'
          ~
      ~
      ~
++  a2-bar
  :+  :^  %qualified-column
          [%qualified-table ~ %db1 %dbo %adoptions alias=[~ 'A2']]
          'bar'
          ~
      ~
      ~
++  foobar
  [[%unqualified-column 'foobar' ~] ~ ~]
++  left-scalar
  [[%unqualified-column 'left-scalar' ~] ~ ~]
++  a1-adoption-email
  :+  :^  %qualified-column
          [%qualified-table ~ %db1 %dbo %adoptions alias=[~ 'A1']]
          'adoption-email'
          alias=~
      ~
      ~
++  a2-adoption-email
  :+  :^  %qualified-column
          [%qualified-table ~ %db1 %dbo %adoptions alias=[~ 'A2']]
          'adoption-email'
          alias=~
      ~
      ~
++  a1-adoption-date
  :+  :^  %qualified-column
          [%qualified-table ~ %db1 %dbo %adoptions alias=[~ 'A1']]
          'adoption-date'
          alias=~
      ~
      ~
++  a2-adoption-date
  :+  :^  %qualified-column
          [%qualified-table ~ %db1 %dbo %adoptions alias=[~ 'A2']]
          'adoption-date'
          alias=~
      ~
      ~
++  a1-name
  :+  :^  %qualified-column
          [%qualified-table ~ %db1 %dbo %adoptions alias=[~ 'A1']]
          'name'
          alias=~
      ~
      ~
++  a2-name
  :+  :^  %qualified-column
          [%qualified-table ~ %db1 %dbo %adoptions alias=[~ 'A2']]
          'name'
          alias=~
      ~
      ~
++  a1-species
  :+  :^  %qualified-column
          [%qualified-table ~ %db1 %dbo %adoptions alias=[~ 'A1']]
          'species'
          alias=~
      ~
      ~
++  a2-species
  :+  :^  %qualified-column
          [%qualified-table ~ %db1 %dbo %adoptions alias=[~ 'A2']]
          'species'
          alias=~
      ~
      ~
++  value-literals   [[%value-literals %ud '3;2;1'] ~ ~]
++  literal-10           [[%ud 10] ~ ~]
::
::  re-used simple predicates
++  foobar-gte-foo       [%gte foobar foo]
++  foobar-lte-bar       [%lte foobar bar]
++  foo-eq-1             [%eq foo [[%ud 1] ~ ~]]
++  t1-foo-gt-foo2       [%gt t1-foo foo2]
++  t2-bar-in-list       [%in t2-bar value-literals]
++  t1-foo2-eq-zod       [%eq t1-foo2 [[%p 0] ~ ~]]
++  t1-foo3-lt-any-list  [%lt t1-foo3 [%any value-literals ~]]
::
::  re-used predicates with conjunctions
++  and-fb-gte-f--fb-lte-b   [%and foobar-gte-foo foobar-lte-bar]
++  and-fb-gte-f--t1f2-eq-z  [%and foobar-gte-foo t1-foo2-eq-zod]
++  and-f-eq-1--t1f3-lt-any  [%and foo-eq-1 t1-foo3-lt-any-list]
++  and-and                  [%and and-fb-gte-f--fb-lte-b t1-foo2-eq-zod]
++  and-and-or               [%or and-and t2-bar-in-list]
++  and-and-or-and           [%or and-and and-fb-gte-f--t1f2-eq-z]
++  and-and-or-and-or-and    [%or and-and-or-and and-f-eq-1--t1f3-lt-any]
::
::  predicates with conjunctions and nesting
++  and-fb-gt-f--fb-lt-b     [%and [%gt foobar foo] [%lt foobar bar]]
++  and-t1f-gt-f2--t2b-in-l  [%and t1-foo-gt-foo2 t2-bar-in-list]
++  or2
      [%and [%and t1-foo3-lt-any-list t1-foo2-eq-zod] foo-eq-1]
++  or3                      [%and [%eq foo3 foo4] [%eq foo5 foo6]]
++  big-or
      [%or [%or [%or and-t1f-gt-f2--t2b-in-l or2] or3] [%eq foo4 foo5]]
++  big-and                  [%and and-fb-gt-f--fb-lt-b big-or]
++  a-a-l-a-o-l-a-a-r-o-r-a-l-o-r-a
                             [%and big-and [%eq foo6 foo7]]
++  first-or                 [%or [%gt foobar foo] [%lt foobar bar]]
++  last-or
      [%or t1-foo3-lt-any-list [%and t1-foo2-eq-zod foo-eq-1]]
++  first-and                [%and first-or t1-foo-gt-foo2]
++  second-and               [%and first-and t2-bar-in-list]
++  king-and                 [%and [second-and] last-or]
::
++  select-top-10-all  [%select top=[~ 10] columns=~[[%all %all]]]
++  foo-table
  [%qualified-table ship=~ database='db1' namespace='dbo' name='foo' alias=~]
++  foo-table-f1
  :*  %qualified-table
      ship=~
      database='db1'
      namespace='dbo'
      name='foo'
      alias=[~ 'F1']
      ==
++  from-foo
  [~ [%from relation-id=foo-table as-of=~ joins=~]]
++  from-foo-aliased
  [~ [%from relation-id=foo-table-f1 as-of=~ joins=~]]
++  simple-from-foo
  [%query from-foo scalars=~ ~ group-by=~ having=~ select-top-10-all ~]
++  aliased-from-foo
  [%query from-foo-aliased scalars=~ ~ group-by=~ having=~ select-top-10-all ~]
++  foo-alias-y
  :*  %qualified-table
          ship=~
          database='db1'
          namespace='dbo'
          name='foo'
          alias=[~ 'y']
          ==
++  bar-alias-x
  :*  %qualified-table
          ship=~
          database='db1'
          namespace='dbo'
          name='bar'
          alias=[~ 'x']
          ==
++  foo-unaliased
  :*  %qualified-table
          ship=~
          database='db1'
          namespace='dbo'
          name='foo'
          alias=~
          ==
++  bar-unaliased
  :*  %qualified-table
          ship=~
          database='db1'
          namespace='dbo'
          name='bar'
          alias=~
          ==
++  adoptions
  :*  %qualified-table
          ship=~
          database='db1'
          namespace='dbo'
          name='adoptions'
          alias=[~ 'T1']
          ==
++  adoptions-t2
  :*  %qualified-table
          ship=~
          database='db1'
          namespace='dbo'
          name='adoptions'
          alias=[~ 'T2']
          ==
::
::  test binary operators, varying spacing
++  test-predicate-01
  =/  query
        "FROM adoptions AS T1 JOIN adoptions AS T2 ON T1.foo = T2.bar SELECT *"
  =/  pred=(tree predicate-component:ast)  [%eq t1-foo t2-bar]
  =/  expected
        :+  %crud-txn
            ctes=~
            :-  %query
                :*  %query
                    :-  ~
                        :^  %from
                            relation-id=adoptions
                            as-of=~
                            :~  :*  %joined-relation
                                    join=%join
                                    relation-id=adoptions-t2
                                    as-of=~
                                    predicate=pred
                                    ==
                                ==
                    scalars=~
                    ~
                    group-by=~
                    having=~
                    select-all-columns
                    ~
                    ==
  %+  expect-eq
    !>  ~[expected]
    !>  (parse:parse(default-database 'db1') query)
::
::  ON with <> and no whitespace
++  test-predicate-02
  =/  query  "FROM adoptions AS T1 JOIN adoptions AS T2 ON foo<>bar SELECT *"
  =/  pred=(tree predicate-component:ast)  [%neq foo bar]
  =/  expected
        :+  %crud-txn
            ctes=~
            :-  %query
                :*  %query
                    :-  ~
                        :^  %from
                            relation-id=adoptions
                            as-of=~
                            :~  :*  %joined-relation
                                    join=%join
                                    relation-id=adoptions-t2
                                    as-of=~
                                    predicate=pred
                                    ==
                                ==
                    scalars=~
                    ~
                    group-by=~
                    having=~
                    select-all-columns
                    ~
                    ==
  %+  expect-eq
    !>  ~[expected]
    !>  (parse:parse(default-database 'db1') query)
::
::  ON with != and whitespace after
++  test-predicate-03
  =/  query  "FROM adoptions AS T1 JOIN adoptions AS T2 ON foo!= bar SELECT *"
  =/  pred=(tree predicate-component:ast)  [%neq foo bar]
  =/  expected
        :+  %crud-txn
            ctes=~
            :-  %query
                :*  %query
                    :-  ~
                        :^  %from
                            relation-id=adoptions
                            as-of=~
                            :~  :*  %joined-relation
                                    join=%join
                                    relation-id=adoptions-t2
                                    as-of=~
                                    predicate=pred
                                    ==
                                ==
                    scalars=~
                    ~
                    group-by=~
                    having=~
                    select-all-columns
                    ~
                    ==
  %+  expect-eq
    !>  ~[expected]
    !>  (parse:parse(default-database 'db1') query)
::
::  ON with > and whitespace before
++  test-predicate-04
  =/  query  "FROM adoptions AS T1 JOIN adoptions AS T2 ON foo >bar SELECT *"
  =/  pred=(tree predicate-component:ast)  [%gt foo bar]
  =/  expected
        :+  %crud-txn
            ctes=~
            :-  %query
                :*  %query
                    :-  ~
                        :^  %from
                            relation-id=adoptions
                            as-of=~
                            :~  :*  %joined-relation
                                    join=%join
                                    relation-id=adoptions-t2
                                    as-of=~
                                    predicate=pred
                                    ==
                                ==
                    scalars=~
                    ~
                    group-by=~
                    having=~
                    select-all-columns
                    order-by=~
                    ==
  %+  expect-eq
    !>  ~[expected]
    !>  (parse:parse(default-database 'db1') query)
::
::  ON with < and whitespace before
++  test-predicate-05
  =/  query  "FROM adoptions AS T1 JOIN adoptions AS T2 ON foo <bar SELECT *"
  =/  pred=(tree predicate-component:ast)  [%lt foo bar]
  =/  expected
        :+  %crud-txn
            ctes=~
            :-  %query
                :*  %query
                    :-  ~
                        :^  %from
                            relation-id=adoptions
                            as-of=~
                            :~  :*  %joined-relation
                                    join=%join
                                    relation-id=adoptions-t2
                                    as-of=~
                                    predicate=pred
                                    ==
                                ==
                    scalars=~
                    ~
                    group-by=~
                    having=~
                    select-all-columns
                    order-by=~
                    ==
  %+  expect-eq
    !>  ~[expected]
    !>  (parse:parse(default-database 'db1') query)
::
::  ON with >= and whitespace after
++  test-predicate-06
  =/  query  "FROM adoptions AS T1 JOIN adoptions AS T2 ON foo>= bar SELECT *"
  =/  pred=(tree predicate-component:ast)  [%gte foo bar]
  =/  expected
        :+  %crud-txn
            ctes=~
            :-  %query
                :*  %query
                    :-  ~
                        :^  %from
                            relation-id=adoptions
                            as-of=~
                            :~  :*  %joined-relation
                                    join=%join
                                    relation-id=adoptions-t2
                                    as-of=~
                                    predicate=pred
                                    ==
                                ==
                    scalars=~
                    ~
                    group-by=~
                    having=~
                    select-all-columns
                    order-by=~
                    ==
  %+  expect-eq
    !>  ~[expected]
    !>  (parse:parse(default-database 'db1') query)
::
::  ON with !< and whitespace after
++  test-predicate-07
  =/  query  "FROM adoptions AS T1 JOIN adoptions AS T2 ON foo!< bar SELECT *"
  =/  pred=(tree predicate-component:ast)  [%gte foo bar]
  =/  expected
        :+  %crud-txn
            ctes=~
            :-  %query
                :*  %query
                    :-  ~
                        :^  %from
                            relation-id=adoptions
                            as-of=~
                            :~  :*  %joined-relation
                                    join=%join
                                    relation-id=adoptions-t2
                                    as-of=~
                                    predicate=pred
                                    ==
                                ==
                    scalars=~
                    ~
                    group-by=~
                    having=~
                    select-all-columns
                    order-by=~
                    ==
  %+  expect-eq
    !>  ~[expected]
    !>  (parse:parse(default-database 'db1') query)
::
::  ON with <= and whitespace around
++  test-predicate-08
  =/  query  "FROM adoptions AS T1 JOIN adoptions AS T2 ON foo <= bar SELECT *"
  =/  pred=(tree predicate-component:ast)  [%lte foo bar]
  =/  expected
        :+  %crud-txn
            ctes=~
            :-  %query
                :*  %query
                    :-  ~
                        :^  %from
                            relation-id=adoptions
                            as-of=~
                            :~  :*  %joined-relation
                                    join=%join
                                    relation-id=adoptions-t2
                                    as-of=~
                                    predicate=pred
                                    ==
                                ==
                    scalars=~
                    ~
                    group-by=~
                    having=~
                    select-all-columns
                    order-by=~
                    ==
  %+  expect-eq
    !>  ~[expected]
    !>  (parse:parse(default-database 'db1') query)
::
::  ON with !> and whitespace around
++  test-predicate-09
  =/  query  "FROM adoptions AS T1 JOIN adoptions AS T2 ON foo !> bar SELECT *"
  =/  pred=(tree predicate-component:ast)  [%lte foo bar]
  =/  expected
        :+  %crud-txn
            ctes=~
            :-  %query
                :*  %query
                    :-  ~
                        :^  %from
                            relation-id=adoptions
                            as-of=~
                            :~  :*  %joined-relation
                                    join=%join
                                    relation-id=adoptions-t2
                                    as-of=~
                                    predicate=pred
                                    ==
                                ==
                    scalars=~
                    ~
                    group-by=~
                    having=~
                    select-all-columns
                    order-by=~
                    ==
  %+  expect-eq
    !>  ~[expected]
    !>  (parse:parse(default-database 'db1') query)
::
::  WHERE with EQUIV
++  test-predicate-10
  =/  query  "FROM foo WHERE foobar EQUIV bar SELECT *"
  =/  pred=(tree predicate-component:ast)  [%equiv foobar bar]
  =/  expected
        :+  %crud-txn
            ctes=~
            :-  %query
                :*  %query
                    from-foo
                    scalars=~
                    pred
                    group-by=~
                    having=~
                    [%select top=~ columns=~[[%all %all]]]
                    ~
                    ==
  %+  expect-eq
    !>  ~[expected]
    !>  (parse:parse(default-database 'db1') query)
::
::  @ta and @tas literals in predicates
++  test-predicate-ta-tas-literals-00
  =/  query
    "FROM foo WHERE path=~.foo-bar AND term=%foo SELECT *"
  =/  pred=(tree predicate-component:ast)
    [%and [%eq path [[%ta ~.foo-bar] ~ ~]] [%eq term [[%tas %foo] ~ ~]]]
  =/  expected
    :+  %crud-txn
        ctes=~
        :-  %query
            :*  %query
                from-foo
                scalars=~
                pred
                group-by=~
                having=~
                select-all-columns
                order-by=~
                ==
  %+  expect-eq
    !>  ~[expected]
    !>  (parse:parse(default-database 'db1') query)
::
::  @t-style column names with @ta and @tas predicate literals
++  test-predicate-ta-tas-literals-01
  =/  query
    "FROM foo WHERE foo3=~.tuxedo AND foo4=%row3 SELECT *"
  =/  pred=(tree predicate-component:ast)
    [%and [%eq foo3 [[%ta ~.tuxedo] ~ ~]] [%eq foo4 [[%tas %row3] ~ ~]]]
  =/  expected
    :+  %crud-txn
        ctes=~
        :-  %query
            :*  %query
                from-foo
                scalars=~
                pred
                group-by=~
                having=~
                select-all-columns
                order-by=~
                ==
  %+  expect-eq
    !>  ~[expected]
    !>  (parse:parse(default-database 'db1') query)
::
::  WHERE with NOT EQUIV
++  test-predicate-11
  =/  query  "FROM foo WHERE foobar NOT EQUIV bar SELECT *"
  =/  pred=(tree predicate-component:ast)  [%not-equiv foobar bar]
  =/  expected
        :+  %crud-txn
            ctes=~
            :-  %query
                :*  %query
                    from-foo
                    scalars=~
                    pred
                    group-by=~
                    having=~
                    select-all-columns
                    order-by=~
                    ==
  %+  expect-eq
    !>  ~[expected]
    !>  (parse:parse(default-database 'db1') query)
::
::  remaining simple predicates, varying spacing and keywork casing
++  test-predicate-12
  =/  query  "FROM adoptions AS T1 JOIN adoptions AS T2 ON T1.foo = T2.bar ".
    " WHERE foobar  Not  Between foo  And bar ".
    " SELECT *"
  =/  joinpred=(tree predicate-component:ast)  [%eq t1-foo t2-bar]
  =/  pred=(tree predicate-component:ast)
        [%not-between foobar-gte-foo foobar-lte-bar]
  =/  expected
        :+  %crud-txn
            ctes=~
            :-  %query
                :*  %query
                    :-  ~
                        :^  %from
                            relation-id=adoptions
                            as-of=~
                            :~  :*  %joined-relation
                                    join=%join
                                    relation-id=adoptions-t2
                                    as-of=~
                                    predicate=joinpred
                                    ==
                                ==
                    scalars=~
                    pred
                    group-by=~
                    having=~
                    select-all-columns
                    order-by=~
                    ==
  %+  expect-eq
    !>  ~[expected]
    !>  (parse:parse(default-database 'db1') query)
::
::  WHERE NOT BETWEEN without AND, mixed case
++  test-predicate-13
  =/  query  "FROM adoptions AS T1 JOIN adoptions AS T2 ON T1.foo = T2.bar ".
    " WHERE foobar  Not  Between foo   bar ".
    " SELECT *"
  =/  joinpred=(tree predicate-component:ast)  [%eq t1-foo t2-bar]
  =/  pred=(tree predicate-component:ast)
        [%not-between foobar-gte-foo foobar-lte-bar]
  =/  expected
        :+  %crud-txn
            ctes=~
            :-  %query
                :*  %query
                    :-  ~
                        :^  %from
                            relation-id=adoptions
                            as-of=~
                            :~  :*  %joined-relation
                                    join=%join
                                    relation-id=adoptions-t2
                                    as-of=~
                                    predicate=joinpred
                                    ==
                                ==
                    scalars=~
                    pred
                    group-by=~
                    having=~
                    select-all-columns
                    order-by=~
                    ==
  %+  expect-eq
    !>  ~[expected]
    !>  (parse:parse(default-database 'db1') query)
::
::  WHERE BETWEEN with AND, mixed case
++  test-predicate-14
  =/  query  "FROM adoptions AS T1 JOIN adoptions AS T2 ON T1.foo = T2.bar ".
    " WHERE foobar  Between foo  And bar ".
    " SELECT *"
  =/  joinpred=(tree predicate-component:ast)  [%eq t1-foo t2-bar]
  =/  pred=(tree predicate-component:ast)
        [%between foobar-gte-foo foobar-lte-bar]
  =/  expected
        :+  %crud-txn
            ctes=~
            :-  %query
                :*  %query
                    :-  ~
                        :^  %from
                            relation-id=adoptions
                            as-of=~
                            :~  :*  %joined-relation
                                    join=%join
                                    relation-id=adoptions-t2
                                    as-of=~
                                    predicate=joinpred
                                    ==
                                ==
                    scalars=~
                    pred
                    group-by=~
                    having=~
                    select-all-columns
                    order-by=~
                    ==
  %+  expect-eq
    !>  ~[expected]
    !>  (parse:parse(default-database 'db1') query)
::
::  WHERE between with AND, lower case
++  test-predicate-15
  =/  query  "FROM adoptions AS T1 JOIN adoptions AS T2 ON T1.foo = T2.bar ".
    " WHERE foobar between foo  And bar ".
    " SELECT *"
  =/  joinpred=(tree predicate-component:ast)  [%eq t1-foo t2-bar]
  =/  pred=(tree predicate-component:ast)
        [%between foobar-gte-foo foobar-lte-bar]
  =/  expected
        :+  %crud-txn
            ctes=~
            :-  %query
                :*  %query
                    :-  ~
                        :^  %from
                            relation-id=adoptions
                            as-of=~
                            :~  :*  %joined-relation
                                    join=%join
                                    relation-id=adoptions-t2
                                    as-of=~
                                    predicate=joinpred
                                    ==
                                ==
                    scalars=~
                    pred
                    group-by=~
                    having=~
                    select-all-columns
                    order-by=~
                    ==
  %+  expect-eq
    !>  ~[expected]
    !>  (parse:parse(default-database 'db1') query)
::
::  WHERE >= ALL of a column, mixed case
++  test-predicate-16
  =/  query  "FROM adoptions AS T1 JOIN adoptions AS T2 ON T1.foo = T2.bar ".
    " WHERE T1.foo>=aLl bar ".
    " SELECT *"
  =/  joinpred=(tree predicate-component:ast)  [%eq t1-foo t2-bar]
  =/  pred=(tree predicate-component:ast)      [%gte t1-foo [%all bar ~]]
  =/  expected
        :+  %crud-txn
            ctes=~
            :-  %query
                :*  %query
                    :-  ~
                        :^  %from
                            relation-id=adoptions
                            as-of=~
                            :~  :*  %joined-relation
                                    join=%join
                                    relation-id=adoptions-t2
                                    as-of=~
                                    predicate=joinpred
                                    ==
                                ==
                    scalars=~
                    pred
                    group-by=~
                    having=~
                    select-all-columns
                    order-by=~
                    ==
  %+  expect-eq
    !>  ~[expected]
    !>  (parse:parse(default-database 'db1') query)
::
::  WHERE NOT IN a column, mixed case
++  test-predicate-17
  =/  query  "FROM adoptions AS T1 JOIN adoptions AS T2 ON T1.foo = T2.bar ".
    " WHERE T1.foo nOt In bar ".
    " SELECT *"
  =/  joinpred=(tree predicate-component:ast)  [%eq t1-foo t2-bar]
  =/  pred=(tree predicate-component:ast)      [%not-in t1-foo bar]
  =/  expected
        :+  %crud-txn
            ctes=~
            :-  %query
                :*  %query
                    :-  ~
                        :^  %from
                            relation-id=adoptions
                            as-of=~
                            :~  :*  %joined-relation
                                    join=%join
                                    relation-id=adoptions-t2
                                    as-of=~
                                    predicate=joinpred
                                    ==
                                ==
                    scalars=~
                    pred
                    group-by=~
                    having=~
                    select-all-columns
                    order-by=~
                    ==
  %+  expect-eq
    !>  ~[expected]
    !>  (parse:parse(default-database 'db1') query)
::
::  WHERE NOT IN a literal list
++  test-predicate-18
  =/  query  "FROM adoptions AS T1 JOIN adoptions AS T2 ON T1.foo = T2.bar ".
    " WHERE T1.foo not in (1,2,3) ".
    " SELECT *"
  =/  joinpred=(tree predicate-component:ast)  [%eq t1-foo t2-bar]
  =/  pred=(tree predicate-component:ast)      [%not-in t1-foo value-literals]
  =/  expected
        :+  %crud-txn
            ctes=~
            :-  %query
                :*  %query
                    :-  ~
                        :^  %from
                            relation-id=adoptions
                            as-of=~
                            :~  :*  %joined-relation
                                    join=%join
                                    relation-id=adoptions-t2
                                    as-of=~
                                    predicate=joinpred
                                    ==
                                ==
                    scalars=~
                    pred
                    group-by=~
                    having=~
                    select-all-columns
                    order-by=~
                    ==
  %+  expect-eq
    !>  ~[expected]
    !>  (parse:parse(default-database 'db1') query)
::
::  WHERE IN a column
++  test-predicate-19
  =/  query  "FROM adoptions AS T1 JOIN adoptions AS T2 ON T1.foo = T2.bar ".
    " WHERE T1.foo in bar ".
    " SELECT *"
  =/  joinpred=(tree predicate-component:ast)  [%eq t1-foo t2-bar]
  =/  pred=(tree predicate-component:ast)      [%in t1-foo bar]
  =/  expected
        :+  %crud-txn
            ctes=~
            :-  %query
                :*  %query
                    :-  ~
                        :^  %from
                            relation-id=adoptions
                            as-of=~
                            :~  :*  %joined-relation
                                    join=%join
                                    relation-id=adoptions-t2
                                    as-of=~
                                    predicate=joinpred
                                    ==
                                ==
                    scalars=~
                    pred
                    group-by=~
                    having=~
                    select-all-columns
                    order-by=~
                    ==
  %+  expect-eq
    !>  ~[expected]
    !>  (parse:parse(default-database 'db1') query)
::
::  WHERE IN a literal list
++  test-predicate-20
  =/  query  "FROM adoptions AS T1 JOIN adoptions AS T2 ON T1.foo = T2.bar ".
    " WHERE T1.foo in (1,2,3) ".
    " SELECT *"
  =/  joinpred=(tree predicate-component:ast)  [%eq t1-foo t2-bar]
  =/  pred=(tree predicate-component:ast)      [%in t1-foo value-literals]
  =/  expected
        :+  %crud-txn
            ctes=~
            :-  %query
                :*  %query
                    :-  ~
                        :^  %from
                            relation-id=adoptions
                            as-of=~
                            :~  :*  %joined-relation
                                    join=%join
                                    relation-id=adoptions-t2
                                    as-of=~
                                    predicate=joinpred
                                    ==
                                ==
                    scalars=~
                    pred
                    group-by=~
                    having=~
                    select-all-columns
                    order-by=~
                    ==
  %+  expect-eq
    !>  ~[expected]
    !>  (parse:parse(default-database 'db1') query)
::
::  WHERE NOT EXISTS of a qualified column
++  test-predicate-21
  =/  query  "FROM adoptions AS T1 JOIN adoptions AS T2 ON T1.foo = T2.bar ".
    " WHERE NOT  EXISTS  T1.foo ".
    " SELECT *"
  =/  joinpred=(tree predicate-component:ast)  [%eq t1-foo t2-bar]
  =/  pred=(tree predicate-component:ast)      [%not-exists t1-foo ~]
  =/  expected
        :+  %crud-txn
            ctes=~
            :-  %query
                :*  %query
                    :-  ~
                        :^  %from
                            relation-id=adoptions
                            as-of=~
                            :~  :*  %joined-relation
                                    join=%join
                                    relation-id=adoptions-t2
                                    as-of=~
                                    predicate=joinpred
                                    ==
                                ==
                    scalars=~
                    pred
                    group-by=~
                    having=~
                    select-all-columns
                    order-by=~
                    ==
  %+  expect-eq
    !>  ~[expected]
    !>  (parse:parse(default-database 'db1') query)
::
::  WHERE NOT EXISTS of an unqualified column
++  test-predicate-22
  =/  query  "FROM adoptions AS T1 JOIN adoptions AS T2 ON T1.foo = T2.bar ".
    " WHERE NOT  exists  foo ".
    " SELECT *"
  =/  joinpred=(tree predicate-component:ast)  [%eq t1-foo t2-bar]
  =/  pred=(tree predicate-component:ast)      [%not-exists foo ~]
  =/  expected
        :+  %crud-txn
            ctes=~
            :-  %query
                :*  %query
                    :-  ~
                        :^  %from
                            relation-id=adoptions
                            as-of=~
                            :~  :*  %joined-relation
                                    join=%join
                                    relation-id=adoptions-t2
                                    as-of=~
                                    predicate=joinpred
                                    ==
                                ==
                    scalars=~
                    pred
                    group-by=~
                    having=~
                    select-all-columns
                    order-by=~
                    ==
  %+  expect-eq
    !>  ~[expected]
    !>  (parse:parse(default-database 'db1') query)
::
::  WHERE EXISTS of a qualified column
++  test-predicate-23
  =/  query  "FROM adoptions AS T1 JOIN adoptions AS T2 ON T1.foo = T2.bar ".
    " WHERE EXISTS T1.foo ".
    " SELECT *"
  =/  joinpred=(tree predicate-component:ast)  [%eq t1-foo t2-bar]
  =/  pred=(tree predicate-component:ast)      [%exists t1-foo ~]
  =/  expected
        :+  %crud-txn
            ctes=~
            :-  %query
                :*  %query
                    :-  ~
                        :^  %from
                            relation-id=adoptions
                            as-of=~
                            :~  :*  %joined-relation
                                    join=%join
                                    relation-id=adoptions-t2
                                    as-of=~
                                    predicate=joinpred
                                    ==
                                ==
                    scalars=~
                    pred
                    group-by=~
                    having=~
                    select-all-columns
                    order-by=~
                    ==
  %+  expect-eq
    !>  ~[expected]
    !>  (parse:parse(default-database 'db1') query)
::
::  WHERE EXISTS of an unqualified column
++  test-predicate-24
  =/  query  "FROM adoptions AS T1 JOIN adoptions AS T2 ON T1.foo = T2.bar ".
    " WHERE EXISTS  foo ".
    " SELECT *"
  =/  joinpred=(tree predicate-component:ast)  [%eq t1-foo t2-bar]
  =/  pred=(tree predicate-component:ast)      [%exists foo ~]
  =/  expected
        :+  %crud-txn
            ctes=~
            :-  %query
                :*  %query
                    :-  ~
                        :^  %from
                            relation-id=adoptions
                            as-of=~
                            :~  :*  %joined-relation
                                    join=%join
                                    relation-id=adoptions-t2
                                    as-of=~
                                    predicate=joinpred
                                    ==
                                ==
                    scalars=~
                    pred
                    group-by=~
                    having=~
                    select-all-columns
                    order-by=~
                    ==
  %+  expect-eq
    !>  ~[expected]
    !>  (parse:parse(default-database 'db1') query)
::
::  test conjunctions, varying spacing and keyword casing
++  test-predicate-25
  =/  query  "FROM adoptions AS T1 JOIN adoptions AS T2 ON T1.foo = T2.bar ".
    " WHERE foobar >=foo And foobar<=bar ".
    " SELECT *"
  =/  joinpred=(tree predicate-component:ast)  [%eq t1-foo t2-bar]
  =/  pred=(tree predicate-component:ast)      and-fb-gte-f--fb-lte-b
  =/  expected
        :+  %crud-txn
            ctes=~
            :-  %query
                :*  %query
                    :-  ~
                        :^  %from
                            relation-id=adoptions
                            as-of=~
                            :~  :*  %joined-relation
                                    join=%join
                                    relation-id=adoptions-t2
                                    as-of=~
                                    predicate=joinpred
                                    ==
                                ==
                    scalars=~
                    pred
                    group-by=~
                    having=~
                    select-all-columns
                    order-by=~
                    ==
  %+  expect-eq
    !>  ~[expected]
    !>  (parse:parse(default-database 'db1') query)
::
::  expected/actual match
++  test-predicate-26
  =/  query  "FROM adoptions AS T1 JOIN adoptions AS T2 ON T1.foo = T2.bar ".
    " WHERE foobar >=foo And foobar<=bar ".
    " and T1.foo2 = ~zod ".
    " SELECT *"
  =/  joinpred=(tree predicate-component:ast)  [%eq t1-foo t2-bar]
  =/  pred=(tree predicate-component:ast)
        :+  %and
            :+  %and
                [%gte foobar foo]
                [%lte foobar bar]
            :+  %eq
                t1-foo2
                [[%p 0] ~ ~]
  =/  expected
        :+  %crud-txn
            ctes=~
            :-  %query
                :*  %query
                    :-  ~
                        :^  %from
                            relation-id=adoptions
                            as-of=~
                            :~  :*  %joined-relation
                                    join=%join
                                    relation-id=adoptions-t2
                                    as-of=~
                                    predicate=joinpred
                                    ==
                                ==
                    scalars=~
                    pred
                    group-by=~
                    having=~
                    select-all-columns
                    order-by=~
                    ==
  %+  expect-eq
    !>  ~[expected]
    !>  (parse:parse(default-database 'db1') query)
::
::  expected/actual match
++  test-predicate-27
  =/  query  "FROM adoptions AS T1 JOIN adoptions AS T2 ON T1.foo = T2.bar ".
    " WHERE foobar >=foo And foobar<=bar ".
    " and T1.foo2 = ~zod ".
    " or T2.bar in (1,2,3)".
    " SELECT *"
  =/  joinpred=(tree predicate-component:ast)  [%eq t1-foo t2-bar]
  =/  pred=(tree predicate-component:ast)      and-and-or
  =/  expected
        :+  %crud-txn
            ctes=~
            :-  %query
                :*  %query
                    :-  ~
                        :^  %from
                            relation-id=adoptions
                            as-of=~
                            :~  :*  %joined-relation
                                    join=%join
                                    relation-id=adoptions-t2
                                    as-of=~
                                    predicate=joinpred
                                    ==
                                ==
                    scalars=~
                    pred
                    group-by=~
                    having=~
                    select-all-columns
                    order-by=~
                    ==
  %+  expect-eq
    !>  ~[expected]
    !>  (parse:parse(default-database 'db1') query)
::
::  expected/actual match
++  test-predicate-28
  =/  query  "FROM adoptions AS T1 JOIN adoptions AS T2 ON T1.foo = T2.bar ".
    " WHERE foobar >=foo And foobar<=bar ".
    " and T1.foo2 = ~zod ".
    " or  ".
    " foobar>=foo ".
    " AND   T1.foo2=~zod ".
    " SELECT *"
  =/  joinpred=(tree predicate-component:ast)  [%eq t1-foo t2-bar]
  =/  pred=(tree predicate-component:ast)      and-and-or-and
  =/  expected
        :+  %crud-txn
            ctes=~
            :-  %query
                :*  %query
                    :-  ~
                        :^  %from
                            relation-id=adoptions
                            as-of=~
                            :~  :*  %joined-relation
                                    join=%join
                                    relation-id=adoptions-t2
                                    as-of=~
                                    predicate=joinpred
                                    ==
                                ==
                    scalars=~
                    pred
                    group-by=~
                    having=~
                    select-all-columns
                    order-by=~
                    ==
  %+  expect-eq
    !>  ~[expected]
    !>  (parse:parse(default-database 'db1') query)
::
::  expected/actual match
++  test-predicate-29
  =/  query  "FROM adoptions AS T1 JOIN adoptions AS T2 ON T1.foo = T2.bar ".
    " WHERE foobar >=foo And foobar<=bar ".
    " and T1.foo2 = ~zod ".
    " or  ".
    " foobar>=foo ".
    " AND   T1.foo2=~zod ".
    "  OR ".
    " foo = 1 ".
    " AND T1.foo3 < any (1,2,3) ".
    " SELECT *"
  =/  joinpred=(tree predicate-component:ast)  [%eq t1-foo t2-bar]
  =/  pred=(tree predicate-component:ast)      and-and-or-and-or-and
  =/  expected
        :+  %crud-txn
            ctes=~
            :-  %query
                :*  %query
                    :-  ~
                        :^  %from
                            relation-id=adoptions
                            as-of=~
                            :~  :*  %joined-relation
                                    join=%join
                                    relation-id=adoptions-t2
                                    as-of=~
                                    predicate=joinpred
                                    ==
                                ==
                    scalars=~
                    pred
                    group-by=~
                    having=~
                    select-all-columns
                    order-by=~
                    ==
  %+  expect-eq
    !>  ~[expected]
    !>  (parse:parse(default-database 'db1') query)
::
::  simple nesting
++  test-predicate-30
  =/  query  "FROM adoptions AS T1 JOIN adoptions AS T2 ON T1.foo = T2.bar ".
    " WHERE (foobar > foo OR foobar < bar) ".
    " AND T1.foo>foo2 ".
    " AND T2.bar IN (1,2,3) ".
    " AND (T1.foo3< any (1,2,3) OR T1.foo2=~zod AND foo=1 ) ".
    " SELECT *"
  =/  joinpred=(tree predicate-component:ast)  [%eq t1-foo t2-bar]
  =/  pred=(tree predicate-component:ast)
        :+  %and
            :+  %and
                :+  %and
                    first-or
                    t1-foo-gt-foo2
                :+  %in
                    t2-bar
                    value-literals
            :+  %or
                t1-foo3-lt-any-list
                :+  %and
                    t1-foo2-eq-zod
                    foo-eq-1
  =/  expected
        :+  %crud-txn
            ctes=~
            :-  %query
                :*  %query
                    :-  ~
                        :^  %from
                            relation-id=adoptions
                            as-of=~
                            :~  :*  %joined-relation
                                    join=%join
                                    relation-id=adoptions-t2
                                    as-of=~
                                    predicate=joinpred
                                    ==
                                ==
                    scalars=~
                    pred
                    group-by=~
                    having=~
                    select-all-columns
                    order-by=~
                    ==
  %+  expect-eq
    !>  ~[expected]
    !>  (parse:parse(default-database 'db1') query)
::
::  nesting
++  test-predicate-31
  =/  query  "FROM adoptions AS T1 JOIN adoptions AS T2 ON T1.foo = T2.bar ".
    " WHERE foobar > foo AND foobar < bar ".
    " AND ( T1.foo>foo2 AND T2.bar IN (1,2,3) ".
    "       OR (T1.foo3< any (1,2,3) AND T1.foo2=~zod AND foo=1 ) ".
    "       OR (foo3=foo4 AND foo5=foo6) ".
    "       OR foo4=foo5 ".
    "      ) ".
    " AND foo6=foo7".
    " SELECT *"
  =/  joinpred=(tree predicate-component:ast)  [%eq t1-foo t2-bar]
  =/  pred=(tree predicate-component:ast)      a-a-l-a-o-l-a-a-r-o-r-a-l-o-r-a
  =/  expected
        :+  %crud-txn
            ctes=~
            :-  %query
                :*  %query
                    :-  ~
                        :^  %from
                            relation-id=adoptions
                            as-of=~
                            :~  :*  %joined-relation
                                    join=%join
                                    relation-id=adoptions-t2
                                    as-of=~
                                    predicate=joinpred
                                    ==
                                ==
                    scalars=~
                    pred
                    group-by=~
                    having=~
                    select-all-columns
                    order-by=~
                    ==
  %+  expect-eq
    !>  ~[expected]
    !>  (parse:parse(default-database 'db1') query)
::
::  simple nesting, superfluous () around entire predicate
++  test-predicate-32
  =/  query  "FROM adoptions AS T1 JOIN adoptions AS T2 ON T1.foo = T2.bar ".
    " WHERE ((foobar > foo OR foobar < bar) ".
    " AND T1.foo>foo2 ".
    " AND T2.bar IN (1,2,3) ".
    " AND (T1.foo3< any (1,2,3) OR T1.foo2=~zod AND foo=1 )) ".
    " SELECT *"
  =/  joinpred=(tree predicate-component:ast)  [%eq t1-foo t2-bar]
  =/  pred=(tree predicate-component:ast)      king-and
  =/  expected
        :+  %crud-txn
            ctes=~
            :-  %query
                :*  %query
                    :-  ~
                        :^  %from
                            relation-id=adoptions
                            as-of=~
                            :~  :*  %joined-relation
                                    join=%join
                                    relation-id=adoptions-t2
                                    as-of=~
                                    predicate=joinpred
                                    ==
                                ==
                    scalars=~
                    pred
                    group-by=~
                    having=~
                    select-all-columns
                    order-by=~
                    ==
  %+  expect-eq
    !>  ~[expected]
    !>  (parse:parse(default-database 'db1') query)
::
::  aggregates are not allowed in WHERE
++  test-fail-predicate-33
  %+  expect-fail-message
    'aggregate functions are only allowed in SELECT and HAVING'
  |.  %-  parse:parse(default-database 'db1')
          "from foo where  count( foobar )  > 10 select * "
::
::  rejects an aggregate in WHERE
++  test-fail-predicate-34
  %+  expect-fail-message
    'aggregate functions are only allowed in SELECT and HAVING'
  |.  %-  parse:parse(default-database 'db1')
          "from foo where count(foobar) > 10 select *"
::
::  an aggregate in an inline scalar of WHERE
++  test-fail-predicate-35
  %+  expect-fail-message
    'aggregate functions are only allowed in SELECT and HAVING'
  |.  %-  parse:parse(default-database 'db1')
          "from foo where bar = ABS(SUM(foobar)) select *"
::
::  complext predicate, bug test
++  test-predicate-36
  =/  query  "FROM adoptions AS A1 JOIN adoptions AS A2 ON A1.foo = A2.bar ".
    " WHERE  A1.adoption-email = A2.adoption-email  ".
    "  AND     A1.adoption-date = A2.adoption-date  ".
    "  AND    foo = bar  ".
    "  AND ((A1.name = A2.name AND A1.species > A2.species) ".
    "       OR ".
    "       (A1.name > A2.name AND A1.species = A2.species) ".
    "       OR ".
    "      (A1.name > A2.name AND A1.species > A2.species) ".
    "     ) ".
    " SELECT *"
  =/  joinpred=(tree predicate-component:ast)  [%eq a1-foo a2-bar]
  =/  pred=(tree predicate-component:ast)
        :+  %and
            :+  %and
                :+  %and
                    [%eq a1-adoption-email a2-adoption-email]
                    [%eq a1-adoption-date a2-adoption-date]
                [%eq foo bar]
            :+  %or
                :+  %or
                    [%and [%eq a1-name a2-name] [%gt a1-species a2-species]]
                    [%and [%gt a1-name a2-name] [%eq a1-species a2-species]]
                [%and [%gt a1-name a2-name] [%gt a1-species a2-species]]
  =/  expected
        :+  %crud-txn
            ctes=~
            :-  %query
                :*  %query
                    :-  ~
                        :^  %from
                            :*  %qualified-table
                                ship=~
                                database='db1'
                                namespace='dbo'
                                name='adoptions'
                                alias=[~ 'A1']
                                ==
                            as-of=~
                            :~  :*  %joined-relation
                                    join=%join
                                            :*  %qualified-table
                                            ship=~
                                            database='db1'
                                            namespace='dbo'
                                            name='adoptions'
                                            alias=[~ 'A2']
                                            ==
                                    as-of=~
                                    predicate=joinpred
                                    ==
                                ==
                    scalars=~
                    pred
                    group-by=~
                    having=~
                    select-all-columns
                    order-by=~
                    ==
  %+  expect-eq
    !>  ~[expected]
    !>  (parse:parse(default-database 'db1') query)
::
::  outer parens
++  test-predicate-37
  =/  query
        "FROM adoptions AS T1 JOIN adoptions AS T2 ON (T1.foo = T2.bar) ".
        "SELECT *"
  =/  pred=(tree predicate-component:ast)  [%eq t1-foo t2-bar]
  =/  expected
        :+  %crud-txn
            ctes=~
            :-  %query
                :*  %query
                    :-  ~
                        :^  %from
                            relation-id=adoptions
                            as-of=~
                            :~  :*  %joined-relation
                                    join=%join
                                    relation-id=adoptions-t2
                                    as-of=~
                                    predicate=pred
                                    ==
                                ==
                    scalars=~
                    ~
                    group-by=~
                    having=~
                    select-all-columns
                    order-by=~
                    ==
  %+  expect-eq
    !>  ~[expected]
    !>  (parse:parse(default-database 'db1') query)
::
::  NOT unary operator
::
::  NOT before a comparison
++  test-predicate-38
  =/  query
        "FROM adoptions T1 WHERE NOT foo = bar SELECT *"
  =/  pred=(tree predicate-component:ast)
        :+  %not
            :+  %eq
                :+  [%unqualified-column name=%foo alias=~]
                    ~
                    ~
                :+  [%unqualified-column name=%bar alias=~]
                    ~
                    ~
            ~
  =/  expected
        :+  %crud-txn
            ctes=~
            :-  %query
                :*  %query
                    :-  ~
                        :^  %from
                            relation-id=adoptions
                            as-of=~
                            ~
                    scalars=~
                    pred
                    group-by=~
                    having=~
                    select-all-columns
                    ~
                    ==
  %+  expect-eq
    !>  ~[expected]
    !>  (parse:parse(default-database 'db1') query)
::
::  NOT before a parenthesized comparison
++  test-predicate-39
  =/  query
        "FROM adoptions T1 WHERE NOT (foo = bar) SELECT *"
  =/  pred=(tree predicate-component:ast)
        :+  %not
            :+  %eq
                :+  [%unqualified-column name=%foo alias=~]
                    ~
                    ~
                :+  [%unqualified-column name=%bar alias=~]
                    ~
                    ~
            ~
  =/  expected
        :+  %crud-txn
            ctes=~
            :-  %query
                :*  %query
                    :-  ~
                        :^  %from
                            relation-id=adoptions
                            as-of=~
                            ~
                    scalars=~
                    pred
                    group-by=~
                    having=~
                    select-all-columns
                    ~
                    ==
  %+  expect-eq
    !>  ~[expected]
    !>  (parse:parse(default-database 'db1') query)
::
::  double NOT before a comparison
++  test-predicate-40
  =/  query
        "FROM adoptions T1 WHERE NOT NOT foo = bar SELECT *"
  =/  pred=(tree predicate-component:ast)
        :+  %not
            :+  %not
                :+  %eq
                    :+  [%unqualified-column name=%foo alias=~]
                        ~
                        ~
                    :+  [%unqualified-column name=%bar alias=~]
                        ~
                        ~
                ~
            ~
  =/  expected
        :+  %crud-txn
            ctes=~
            :-  %query
                :*  %query
                    :-  ~
                        :^  %from
                            relation-id=adoptions
                            as-of=~
                            ~
                    scalars=~
                    pred
                    group-by=~
                    having=~
                    select-all-columns
                    ~
                    ==
  %+  expect-eq
    !>  ~[expected]
    !>  (parse:parse(default-database 'db1') query)
::
::  double NOT before a parenthesized comparison
++  test-predicate-41
  =/  query
        "FROM adoptions T1 WHERE NOT NOT (foo = bar) SELECT *"
  =/  pred=(tree predicate-component:ast)
        :+  %not
            :+  %not
                :+  %eq
                    :+  [%unqualified-column name=%foo alias=~]
                        ~
                        ~
                    :+  [%unqualified-column name=%bar alias=~]
                        ~
                        ~
                ~
            ~
  =/  expected
        :+  %crud-txn
            ctes=~
            :-  %query
                :*  %query
                    :-  ~
                        :^  %from
                            relation-id=adoptions
                            as-of=~
                            ~
                    scalars=~
                    pred
                    group-by=~
                    having=~
                    select-all-columns
                    ~
                    ==
  %+  expect-eq
    !>  ~[expected]
    !>  (parse:parse(default-database 'db1') query)
::
::  NOT before NOT EXISTS
++  test-predicate-42
  =/  query  "FROM adoptions AS T1 ".
    " WHERE not NOT  EXISTS  T1.foo ".
    " SELECT *"
  =/  pred=(tree predicate-component:ast)  [%not [%not-exists t1-foo ~] ~]
  =/  expected
        :+  %crud-txn
            ctes=~
            :-  %query
                :*  %query
                    :-  ~
                        :^  %from
                            relation-id=adoptions
                            as-of=~
                            ~
                    scalars=~
                    pred
                    group-by=~
                    having=~
                    select-all-columns
                    order-by=~
                    ==
  %+  expect-eq
    !>  ~[expected]
    !>  (parse:parse(default-database 'db1') query)
::
::  complext predicate with NOT
++  test-predicate-43
  =/  query  "FROM adoptions AS A1 JOIN adoptions AS A2 ON A1.foo = A2.bar ".
    " WHERE  A1.adoption-email = A2.adoption-email  ".
    "  AND     A1.adoption-date = A2.adoption-date  ".
    "  AND    foo = bar  ".
    "  AND NOT ( NOT (A1.name = A2.name AND NOT A1.species > A2.species) ".
    "       OR ".
    "       (A1.name > A2.name AND A1.species = A2.species) ".
    "       OR ".
    "      (A1.name > A2.name AND A1.species > A2.species) ".
    "     ) ".
    " SELECT *"
  =/  joinpred=(tree predicate-component:ast)  [%eq a1-foo a2-bar]
  =/  pred=(tree predicate-component:ast)
        :+  %and
            :+  %and
                :+  %and
                    [%eq a1-adoption-email a2-adoption-email]
                    [%eq a1-adoption-date a2-adoption-date]
                [%eq foo bar]
            :+  %not
                :+  %or
                    :+  %or
                        :+  %not
                            :+  %and
                                [%eq a1-name a2-name]
                                [%not [%gt a1-species a2-species] ~]
                            ~
                        :+  %and
                            [%gt a1-name a2-name]
                            [%eq a1-species a2-species]
                    [%and [%gt a1-name a2-name] [%gt a1-species a2-species]]
                ~
  =/  expected
        :+  %crud-txn
            ctes=~
            :-  %query
                :*  %query
                    :-  ~
                        :^  %from
                            :*  %qualified-table
                                ship=~
                                database='db1'
                                namespace='dbo'
                                name='adoptions'
                                alias=[~ 'A1']
                                ==
                            as-of=~
                            :~  :*  %joined-relation
                                    join=%join
                                    :*  %qualified-table
                                        ship=~
                                        database='db1'
                                        namespace='dbo'
                                        name='adoptions'
                                        alias=[~ 'A2']
                                        ==
                                    as-of=~
                                    predicate=joinpred
                                    ==
                                ==
                    scalars=~
                    pred
                    group-by=~
                    having=~
                    select-all-columns
                    order-by=~
                    ==
  %+  expect-eq
    !>  ~[expected]
    !>  (parse:parse(default-database 'db1') query)
::
::  cte column predicate helpers
::
++  my-cte-col1  [[%cte-column 'my-cte' 'col1'] ~ ~]
++  my-cte-col2  [[%cte-column 'my-cte' 'col2'] ~ ~]
++  cte1-col1    [[%cte-column 'cte1' 'col1'] ~ ~]
++  cte2-col1    [[%cte-column 'cte2' 'col1'] ~ ~]
++  cte2-col2    [[%cte-column 'cte2' 'col2'] ~ ~]
++  unq-col1     [[%unqualified-column 'col1' ~] ~ ~]
++  unq-col2     [[%unqualified-column 'col2' ~] ~ ~]
++  my-cte-table
  [%cte-name name='my-cte' alias=~]
++  cte1-table
  [%cte-name name='cte1' alias=~]
++  cte2-table
  [%cte-name name='cte2' alias=~]
++  cte-my-cte
  =/  from-clause  [%from relation-id=foo-unaliased as-of=~ joins=~]
  :*  %cte  name='my-cte'
      :-  %query
          :*  %query  [~ from-clause]  scalars=~  ~
              group-by=~  having=~  select-all-columns  ~
              ==
      ==
++  cte-cte1
  =/  from-clause  [%from relation-id=foo-unaliased as-of=~ joins=~]
  :*  %cte  name='cte1'
      :-  %query
          :*  %query  [~ from-clause]  scalars=~  ~
              group-by=~  having=~  select-all-columns  ~
              ==
      ==
++  cte-cte2
  =/  from-clause  [%from relation-id=bar-unaliased as-of=~ joins=~]
  :*  %cte  name='cte2'
      :-  %query
          :*  %query  [~ from-clause]  scalars=~  ~
              group-by=~  having=~  select-all-columns  ~
              ==
      ==
++  from-my-cte-outer
  [~ [%from relation-id=my-cte-table as-of=~ joins=~]]
++  from-cte1-join-cte2
  :-  ~
  :^  %from
      relation-id=cte1-table
      as-of=~
      :~  :*  %joined-relation
              join=%join
              relation-id=cte2-table
              as-of=~
              predicate=[%eq cte1-col1 cte2-col1]
              ==
          ==
::
::  test cte column in predicate, single table
::
::  1: <cte>.<col> = <cte>.<col>
++  test-predicate-44
  =/  query
        "WITH (FROM foo SELECT *) AS my-cte ".
        "FROM my-cte WHERE my-cte.col1 = my-cte.col2 SELECT *"
  =/  pred=(tree predicate-component:ast)
        [%eq my-cte-col1 my-cte-col2]
  =/  expected
        :+  %crud-txn
            ctes=~[cte-my-cte]
            :-  %query
                :*  %query
                    from-my-cte-outer
                    scalars=~
                    pred
                    group-by=~
                    having=~
                    select-all-columns
                    order-by=~
                    ==
  %+  expect-eq
    !>  ~[expected]
    !>  (parse:parse(default-database 'db1') query)
::
::  2: <cte>.<col> = <literal>
++  test-predicate-45
  =/  query
        "WITH (FROM foo SELECT *) AS my-cte ".
        "FROM my-cte WHERE my-cte.col1 = 10 SELECT *"
  =/  pred=(tree predicate-component:ast)
        [%eq my-cte-col1 literal-10]
  =/  expected
        :+  %crud-txn
            ctes=~[cte-my-cte]
            :-  %query
                :*  %query
                    from-my-cte-outer
                    scalars=~
                    pred
                    group-by=~
                    having=~
                    select-all-columns
                    order-by=~
                    ==
  %+  expect-eq
    !>  ~[expected]
    !>  (parse:parse(default-database 'db1') query)
::
::  3: <literal> = <cte>.<col>
++  test-predicate-46
  =/  query
        "WITH (FROM foo SELECT *) AS my-cte ".
        "FROM my-cte WHERE 10 = my-cte.col1 SELECT *"
  =/  pred=(tree predicate-component:ast)
        [%eq literal-10 my-cte-col1]
  =/  expected
        :+  %crud-txn
            ctes=~[cte-my-cte]
            :-  %query
                :*  %query
                    from-my-cte-outer
                    scalars=~
                    pred
                    group-by=~
                    having=~
                    select-all-columns
                    order-by=~
                    ==
  %+  expect-eq
    !>  ~[expected]
    !>  (parse:parse(default-database 'db1') query)
::
::  4: <cte>.<col> = <column>
++  test-predicate-47
  =/  query
        "WITH (FROM foo SELECT *) AS my-cte ".
        "FROM my-cte WHERE my-cte.col1 = col2 SELECT *"
  =/  pred=(tree predicate-component:ast)
        [%eq my-cte-col1 unq-col2]
  =/  expected
        :+  %crud-txn
            ctes=~[cte-my-cte]
            :-  %query
                :*  %query
                    from-my-cte-outer
                    scalars=~
                    pred
                    group-by=~
                    having=~
                    select-all-columns
                    order-by=~
                    ==
  %+  expect-eq
    !>  ~[expected]
    !>  (parse:parse(default-database 'db1') query)
::
::  5: <column> = <cte>.<col>
++  test-predicate-48
  =/  query
        "WITH (FROM foo SELECT *) AS my-cte ".
        "FROM my-cte WHERE col1 = my-cte.col2 SELECT *"
  =/  pred=(tree predicate-component:ast)
        [%eq unq-col1 my-cte-col2]
  =/  expected
        :+  %crud-txn
            ctes=~[cte-my-cte]
            :-  %query
                :*  %query
                    from-my-cte-outer
                    scalars=~
                    pred
                    group-by=~
                    having=~
                    select-all-columns
                    order-by=~
                    ==
  %+  expect-eq
    !>  ~[expected]
    !>  (parse:parse(default-database 'db1') query)
::
::  6: <literal> in <cte>.<col>
++  test-predicate-49
  =/  query
        "WITH (FROM foo SELECT *) AS my-cte ".
        "FROM my-cte WHERE 10 in my-cte.col1 SELECT *"
  =/  pred=(tree predicate-component:ast)
        [%in literal-10 my-cte-col1]
  =/  expected
        :+  %crud-txn
            ctes=~[cte-my-cte]
            :-  %query
                :*  %query
                    from-my-cte-outer
                    scalars=~
                    pred
                    group-by=~
                    having=~
                    select-all-columns
                    order-by=~
                    ==
  %+  expect-eq
    !>  ~[expected]
    !>  (parse:parse(default-database 'db1') query)
::
::  7: <column> in <cte>.<col>
++  test-predicate-50
  =/  query
        "WITH (FROM foo SELECT *) AS my-cte ".
        "FROM my-cte WHERE col1 in my-cte.col2 SELECT *"
  =/  pred=(tree predicate-component:ast)
        [%in unq-col1 my-cte-col2]
  =/  expected
        :+  %crud-txn
            ctes=~[cte-my-cte]
            :-  %query
                :*  %query
                    from-my-cte-outer
                    scalars=~
                    pred
                    group-by=~
                    having=~
                    select-all-columns
                    order-by=~
                    ==
  %+  expect-eq
    !>  ~[expected]
    !>  (parse:parse(default-database 'db1') query)
::
::  test cte column in predicate, joined tables
::
::  1: <cte1>.<col> = <cte2>.<col>
++  test-predicate-51
  =/  query
        "WITH (FROM foo SELECT *) AS cte1, ".
        "(FROM bar SELECT *) AS cte2 ".
        "FROM cte1 JOIN cte2 ON cte1.col1 = cte2.col1 ".
        "WHERE cte1.col1 = cte2.col2 SELECT *"
  =/  pred=(tree predicate-component:ast)
        [%eq cte1-col1 cte2-col2]
  =/  expected
        :+  %crud-txn
            ctes=~[cte-cte1 cte-cte2]
            :-  %query
                :*  %query
                    from-cte1-join-cte2
                    scalars=~
                    pred
                    group-by=~
                    having=~
                    select-all-columns
                    order-by=~
                    ==
  %+  expect-eq
    !>  ~[expected]
    !>  (parse:parse(default-database 'db1') query)
::
::  2: <cte1>.<col> = <literal>
++  test-predicate-52
  =/  query
        "WITH (FROM foo SELECT *) AS cte1, ".
        "(FROM bar SELECT *) AS cte2 ".
        "FROM cte1 JOIN cte2 ON cte1.col1 = cte2.col1 ".
        "WHERE cte1.col1 = 10 SELECT *"
  =/  pred=(tree predicate-component:ast)
        [%eq cte1-col1 literal-10]
  =/  expected
        :+  %crud-txn
            ctes=~[cte-cte1 cte-cte2]
            :-  %query
                :*  %query
                    from-cte1-join-cte2
                    scalars=~
                    pred
                    group-by=~
                    having=~
                    select-all-columns
                    order-by=~
                    ==
  %+  expect-eq
    !>  ~[expected]
    !>  (parse:parse(default-database 'db1') query)
::
::  3: <literal> = <cte1>.<col>
++  test-predicate-53
  =/  query
        "WITH (FROM foo SELECT *) AS cte1, ".
        "(FROM bar SELECT *) AS cte2 ".
        "FROM cte1 JOIN cte2 ON cte1.col1 = cte2.col1 ".
        "WHERE 10 = cte1.col1 SELECT *"
  =/  pred=(tree predicate-component:ast)
        [%eq literal-10 cte1-col1]
  =/  expected
        :+  %crud-txn
            ctes=~[cte-cte1 cte-cte2]
            :-  %query
                :*  %query
                    from-cte1-join-cte2
                    scalars=~
                    pred
                    group-by=~
                    having=~
                    select-all-columns
                    order-by=~
                    ==
  %+  expect-eq
    !>  ~[expected]
    !>  (parse:parse(default-database 'db1') query)
::
::  4: <cte1>.<col> = <column>
++  test-predicate-54
  =/  query
        "WITH (FROM foo SELECT *) AS cte1, ".
        "(FROM bar SELECT *) AS cte2 ".
        "FROM cte1 JOIN cte2 ON cte1.col1 = cte2.col1 ".
        "WHERE cte1.col1 = col2 SELECT *"
  =/  pred=(tree predicate-component:ast)
        [%eq cte1-col1 unq-col2]
  =/  expected
        :+  %crud-txn
            ctes=~[cte-cte1 cte-cte2]
            :-  %query
                :*  %query
                    from-cte1-join-cte2
                    scalars=~
                    pred
                    group-by=~
                    having=~
                    select-all-columns
                    order-by=~
                    ==
  %+  expect-eq
    !>  ~[expected]
    !>  (parse:parse(default-database 'db1') query)
::
::  5: <column> = <cte2>.<col>
++  test-predicate-55
  =/  query
        "WITH (FROM foo SELECT *) AS cte1, ".
        "(FROM bar SELECT *) AS cte2 ".
        "FROM cte1 JOIN cte2 ON cte1.col1 = cte2.col1 ".
        "WHERE col1 = cte2.col2 SELECT *"
  =/  pred=(tree predicate-component:ast)
        [%eq unq-col1 cte2-col2]
  =/  expected
        :+  %crud-txn
            ctes=~[cte-cte1 cte-cte2]
            :-  %query
                :*  %query
                    from-cte1-join-cte2
                    scalars=~
                    pred
                    group-by=~
                    having=~
                    select-all-columns
                    order-by=~
                    ==
  %+  expect-eq
    !>  ~[expected]
    !>  (parse:parse(default-database 'db1') query)
::
::  6: <literal> in <cte1>.<col>
++  test-predicate-56
  =/  query
        "WITH (FROM foo SELECT *) AS cte1, ".
        "(FROM bar SELECT *) AS cte2 ".
        "FROM cte1 JOIN cte2 ON cte1.col1 = cte2.col1 ".
        "WHERE 10 in cte1.col1 SELECT *"
  =/  pred=(tree predicate-component:ast)
        [%in literal-10 cte1-col1]
  =/  expected
        :+  %crud-txn
            ctes=~[cte-cte1 cte-cte2]
            :-  %query
                :*  %query
                    from-cte1-join-cte2
                    scalars=~
                    pred
                    group-by=~
                    having=~
                    select-all-columns
                    order-by=~
                    ==
  %+  expect-eq
    !>  ~[expected]
    !>  (parse:parse(default-database 'db1') query)
::
::  7: <column> in <cte2>.<col>
++  test-predicate-57
  =/  query
        "WITH (FROM foo SELECT *) AS cte1, ".
        "(FROM bar SELECT *) AS cte2 ".
        "FROM cte1 JOIN cte2 ON cte1.col1 = cte2.col1 ".
        "WHERE col1 in cte2.col2 SELECT *"
  =/  pred=(tree predicate-component:ast)
        [%in unq-col1 cte2-col2]
  =/  expected
        :+  %crud-txn
            ctes=~[cte-cte1 cte-cte2]
            :-  %query
                :*  %query
                    from-cte1-join-cte2
                    scalars=~
                    pred
                    group-by=~
                    having=~
                    select-all-columns
                    order-by=~
                    ==
  %+  expect-eq
    !>  ~[expected]
    !>  (parse:parse(default-database 'db1') query)
::
::  cte with named columns helpers
::
++  select-col1-col2
  [%select top=~ columns=~[[%unqualified-column 'col1' ~] [%unqualified-column 'col2' ~]]]
++  cte-my-cte-cols
  =/  from-clause  [%from relation-id=foo-unaliased as-of=~ joins=~]
  :*  %cte  name='my-cte'
      :-  %query
          :*  %query  [~ from-clause]  scalars=~  ~
              group-by=~  having=~  select-col1-col2  ~
              ==
      ==
++  cte-cte1-cols
  =/  from-clause  [%from relation-id=foo-unaliased as-of=~ joins=~]
  :*  %cte  name='cte1'
      :-  %query
          :*  %query  [~ from-clause]  scalars=~  ~
              group-by=~  having=~  select-col1-col2  ~
              ==
      ==
++  cte-cte2-cols
  =/  from-clause  [%from relation-id=bar-unaliased as-of=~ joins=~]
  :*  %cte  name='cte2'
      :-  %query
          :*  %query  [~ from-clause]  scalars=~  ~
              group-by=~  having=~  select-col1-col2  ~
              ==
      ==
::
::  test cte column in predicate, single table, named cte columns
::
::  1: <cte>.<col> = <cte>.<col>
++  test-predicate-58
  =/  query
        "WITH (FROM foo SELECT col1, col2) AS my-cte ".
        "FROM my-cte WHERE my-cte.col1 = my-cte.col2 SELECT *"
  =/  pred=(tree predicate-component:ast)
        [%eq my-cte-col1 my-cte-col2]
  =/  expected
        :+  %crud-txn
            ctes=~[cte-my-cte-cols]
            :-  %query
                :*  %query
                    from-my-cte-outer
                    scalars=~
                    pred
                    group-by=~
                    having=~
                    select-all-columns
                    order-by=~
                    ==
  %+  expect-eq
    !>  ~[expected]
    !>  (parse:parse(default-database 'db1') query)
::
::  2: <cte>.<col> = <literal>
++  test-predicate-59
  =/  query
        "WITH (FROM foo SELECT col1, col2) AS my-cte ".
        "FROM my-cte WHERE my-cte.col1 = 10 SELECT *"
  =/  pred=(tree predicate-component:ast)
        [%eq my-cte-col1 literal-10]
  =/  expected
        :+  %crud-txn
            ctes=~[cte-my-cte-cols]
            :-  %query
                :*  %query
                    from-my-cte-outer
                    scalars=~
                    pred
                    group-by=~
                    having=~
                    select-all-columns
                    order-by=~
                    ==
  %+  expect-eq
    !>  ~[expected]
    !>  (parse:parse(default-database 'db1') query)
::
::  3: <literal> = <cte>.<col>
++  test-predicate-60
  =/  query
        "WITH (FROM foo SELECT col1, col2) AS my-cte ".
        "FROM my-cte WHERE 10 = my-cte.col1 SELECT *"
  =/  pred=(tree predicate-component:ast)
        [%eq literal-10 my-cte-col1]
  =/  expected
        :+  %crud-txn
            ctes=~[cte-my-cte-cols]
            :-  %query
                :*  %query
                    from-my-cte-outer
                    scalars=~
                    pred
                    group-by=~
                    having=~
                    select-all-columns
                    order-by=~
                    ==
  %+  expect-eq
    !>  ~[expected]
    !>  (parse:parse(default-database 'db1') query)
::
::  4: <cte>.<col> = <column>
++  test-predicate-61
  =/  query
        "WITH (FROM foo SELECT col1, col2) AS my-cte ".
        "FROM my-cte WHERE my-cte.col1 = col2 SELECT *"
  =/  pred=(tree predicate-component:ast)
        [%eq my-cte-col1 unq-col2]
  =/  expected
        :+  %crud-txn
            ctes=~[cte-my-cte-cols]
            :-  %query
                :*  %query
                    from-my-cte-outer
                    scalars=~
                    pred
                    group-by=~
                    having=~
                    select-all-columns
                    order-by=~
                    ==
  %+  expect-eq
    !>  ~[expected]
    !>  (parse:parse(default-database 'db1') query)
::
::  5: <column> = <cte>.<col>
++  test-predicate-62
  =/  query
        "WITH (FROM foo SELECT col1, col2) AS my-cte ".
        "FROM my-cte WHERE col1 = my-cte.col2 SELECT *"
  =/  pred=(tree predicate-component:ast)
        [%eq unq-col1 my-cte-col2]
  =/  expected
        :+  %crud-txn
            ctes=~[cte-my-cte-cols]
            :-  %query
                :*  %query
                    from-my-cte-outer
                    scalars=~
                    pred
                    group-by=~
                    having=~
                    select-all-columns
                    order-by=~
                    ==
  %+  expect-eq
    !>  ~[expected]
    !>  (parse:parse(default-database 'db1') query)
::
::  6: <literal> in <cte>.<col>
++  test-predicate-63
  =/  query
        "WITH (FROM foo SELECT col1, col2) AS my-cte ".
        "FROM my-cte WHERE 10 in my-cte.col1 SELECT *"
  =/  pred=(tree predicate-component:ast)
        [%in literal-10 my-cte-col1]
  =/  expected
        :+  %crud-txn
            ctes=~[cte-my-cte-cols]
            :-  %query
                :*  %query
                    from-my-cte-outer
                    scalars=~
                    pred
                    group-by=~
                    having=~
                    select-all-columns
                    order-by=~
                    ==
  %+  expect-eq
    !>  ~[expected]
    !>  (parse:parse(default-database 'db1') query)
::
::  7: <column> in <cte>.<col>
++  test-predicate-64
  =/  query
        "WITH (FROM foo SELECT col1, col2) AS my-cte ".
        "FROM my-cte WHERE col1 in my-cte.col2 SELECT *"
  =/  pred=(tree predicate-component:ast)
        [%in unq-col1 my-cte-col2]
  =/  expected
        :+  %crud-txn
            ctes=~[cte-my-cte-cols]
            :-  %query
                :*  %query
                    from-my-cte-outer
                    scalars=~
                    pred
                    group-by=~
                    having=~
                    select-all-columns
                    order-by=~
                    ==
  %+  expect-eq
    !>  ~[expected]
    !>  (parse:parse(default-database 'db1') query)
::
::  test cte column in predicate, joined tables, named cte columns
::
::  1: <cte1>.<col> = <cte2>.<col>
++  test-predicate-65
  =/  query
        "WITH (FROM foo SELECT col1, col2) AS cte1, ".
        "(FROM bar SELECT col1, col2) AS cte2 ".
        "FROM cte1 JOIN cte2 ON cte1.col1 = cte2.col1 ".
        "WHERE cte1.col1 = cte2.col2 SELECT *"
  =/  pred=(tree predicate-component:ast)
        [%eq cte1-col1 cte2-col2]
  =/  expected
        :+  %crud-txn
            ctes=~[cte-cte1-cols cte-cte2-cols]
            :-  %query
                :*  %query
                    from-cte1-join-cte2
                    scalars=~
                    pred
                    group-by=~
                    having=~
                    select-all-columns
                    order-by=~
                    ==
  %+  expect-eq
    !>  ~[expected]
    !>  (parse:parse(default-database 'db1') query)
::
::  2: <cte1>.<col> = <literal>
++  test-predicate-66
  =/  query
        "WITH (FROM foo SELECT col1, col2) AS cte1, ".
        "(FROM bar SELECT col1, col2) AS cte2 ".
        "FROM cte1 JOIN cte2 ON cte1.col1 = cte2.col1 ".
        "WHERE cte1.col1 = 10 SELECT *"
  =/  pred=(tree predicate-component:ast)
        [%eq cte1-col1 literal-10]
  =/  expected
        :+  %crud-txn
            ctes=~[cte-cte1-cols cte-cte2-cols]
            :-  %query
                :*  %query
                    from-cte1-join-cte2
                    scalars=~
                    pred
                    group-by=~
                    having=~
                    select-all-columns
                    order-by=~
                    ==
  %+  expect-eq
    !>  ~[expected]
    !>  (parse:parse(default-database 'db1') query)
::
::  3: <literal> = <cte1>.<col>
++  test-predicate-67
  =/  query
        "WITH (FROM foo SELECT col1, col2) AS cte1, ".
        "(FROM bar SELECT col1, col2) AS cte2 ".
        "FROM cte1 JOIN cte2 ON cte1.col1 = cte2.col1 ".
        "WHERE 10 = cte1.col1 SELECT *"
  =/  pred=(tree predicate-component:ast)
        [%eq literal-10 cte1-col1]
  =/  expected
        :+  %crud-txn
            ctes=~[cte-cte1-cols cte-cte2-cols]
            :-  %query
                :*  %query
                    from-cte1-join-cte2
                    scalars=~
                    pred
                    group-by=~
                    having=~
                    select-all-columns
                    order-by=~
                    ==
  %+  expect-eq
    !>  ~[expected]
    !>  (parse:parse(default-database 'db1') query)
::
::  4: <cte1>.<col> = <column>
++  test-predicate-68
  =/  query
        "WITH (FROM foo SELECT col1, col2) AS cte1, ".
        "(FROM bar SELECT col1, col2) AS cte2 ".
        "FROM cte1 JOIN cte2 ON cte1.col1 = cte2.col1 ".
        "WHERE cte1.col1 = col2 SELECT *"
  =/  pred=(tree predicate-component:ast)
        [%eq cte1-col1 unq-col2]
  =/  expected
        :+  %crud-txn
            ctes=~[cte-cte1-cols cte-cte2-cols]
            :-  %query
                :*  %query
                    from-cte1-join-cte2
                    scalars=~
                    pred
                    group-by=~
                    having=~
                    select-all-columns
                    order-by=~
                    ==
  %+  expect-eq
    !>  ~[expected]
    !>  (parse:parse(default-database 'db1') query)
::
::  5: <column> = <cte2>.<col>
++  test-predicate-69
  =/  query
        "WITH (FROM foo SELECT col1, col2) AS cte1, ".
        "(FROM bar SELECT col1, col2) AS cte2 ".
        "FROM cte1 JOIN cte2 ON cte1.col1 = cte2.col1 ".
        "WHERE col1 = cte2.col2 SELECT *"
  =/  pred=(tree predicate-component:ast)
        [%eq unq-col1 cte2-col2]
  =/  expected
        :+  %crud-txn
            ctes=~[cte-cte1-cols cte-cte2-cols]
            :-  %query
                :*  %query
                    from-cte1-join-cte2
                    scalars=~
                    pred
                    group-by=~
                    having=~
                    select-all-columns
                    order-by=~
                    ==
  %+  expect-eq
    !>  ~[expected]
    !>  (parse:parse(default-database 'db1') query)
::
::  6: <literal> in <cte1>.<col>
++  test-predicate-70
  =/  query
        "WITH (FROM foo SELECT col1, col2) AS cte1, ".
        "(FROM bar SELECT col1, col2) AS cte2 ".
        "FROM cte1 JOIN cte2 ON cte1.col1 = cte2.col1 ".
        "WHERE 10 in cte1.col1 SELECT *"
  =/  pred=(tree predicate-component:ast)
        [%in literal-10 cte1-col1]
  =/  expected
        :+  %crud-txn
            ctes=~[cte-cte1-cols cte-cte2-cols]
            :-  %query
                :*  %query
                    from-cte1-join-cte2
                    scalars=~
                    pred
                    group-by=~
                    having=~
                    select-all-columns
                    order-by=~
                    ==
  %+  expect-eq
    !>  ~[expected]
    !>  (parse:parse(default-database 'db1') query)
::
::  7: <column> in <cte2>.<col>
++  test-predicate-71
  =/  query
        "WITH (FROM foo SELECT col1, col2) AS cte1, ".
        "(FROM bar SELECT col1, col2) AS cte2 ".
        "FROM cte1 JOIN cte2 ON cte1.col1 = cte2.col1 ".
        "WHERE col1 in cte2.col2 SELECT *"
  =/  pred=(tree predicate-component:ast)
        [%in unq-col1 cte2-col2]
  =/  expected
        :+  %crud-txn
            ctes=~[cte-cte1-cols cte-cte2-cols]
            :-  %query
                :*  %query
                    from-cte1-join-cte2
                    scalars=~
                    pred
                    group-by=~
                    having=~
                    select-all-columns
                    order-by=~
                    ==
  %+  expect-eq
    !>  ~[expected]
    !>  (parse:parse(default-database 'db1') query)
::
::  bare hyphenated unqualified column in predicate
++  test-predicate-72
  =/  query
        "FROM foo WHERE left-scalar = 10 SELECT *"
  =/  pred=(tree predicate-component:ast)
        [%eq left-scalar literal-10]
  =/  expected
        :+  %crud-txn
            ctes=~
            :-  %query
                :*  %query
                    from-foo
                    scalars=~
                    pred
                    group-by=~
                    having=~
                    select-all-columns
                    order-by=~
                    ==
  %+  expect-eq
    !>  ~[expected]
    !>  (parse:parse(default-database 'db1') query)
::
::  @da predicate literals, leading zeros and no leading zeros
::
++  date-1        [[%da ~2024.1.5] ~ ~]
++  date-2        [[%da ~2024.2.6] ~ ~]
++  date-time-1   [[%da ~2024.1.5..7.5.9] ~ ~]
++  from-foo-where
  |=  pred=(tree predicate-component:ast)
  :+  %crud-txn
      ctes=~
      :-  %query
          :*  %query
              from-foo
              scalars=~
              pred
              group-by=~
              having=~
              select-all-columns
              order-by=~
              ==
::
::  the legacy Y and N alone are loobean literals, before a same-named column
++  test-predicate-loobean-00
  =/  expected
    %-  from-foo-where
    :+  %or
      [%eq foo [[%f %.y] ~ ~]]
    [%neq [[%f %.n] ~ ~] foo]
  %+  expect-eq
    !>  ~[expected]
    !>  %-  parse:parse(default-database 'db1')
            "FROM foo WHERE foo = Y OR n <> foo SELECT *"
::
::  %.y and %.n are loobean literals
++  test-predicate-loobean-02
  =/  expected
    %-  from-foo-where
    :+  %or
      [%eq foo [[%f %.y] ~ ~]]
    [%neq [[%f %.n] ~ ~] foo]
  %+  expect-eq
    !>  ~[expected]
    !>  %-  parse:parse(default-database 'db1')
            "FROM foo WHERE foo = %.y OR %.n <> foo SELECT *"
::
::  Y.foo is the column foo of the relation aliased Y
++  test-predicate-loobean-01
  =/  qt=qualified-table:ast
    [%qualified-table ship=~ database='db1' namespace='dbo' name='foo' `'Y']
  =/  pred=(tree predicate-component:ast)
    [%eq [[%qualified-column qt 'foo' ~] ~ ~] [[%f %.y] ~ ~]]
  =/  expected
    :+  %crud-txn
        ctes=~
        :-  %query
            :*  %query
                [~ [%from relation-id=qt as-of=~ joins=~]]
                scalars=~
                pred
                group-by=~
                having=~
                select-all-columns
                order-by=~
                ==
  %+  expect-eq
    !>  ~[expected]
    !>  %-  parse:parse(default-database 'db1')
            "FROM foo Y WHERE Y.foo = Y SELECT *"
::
::  <column> = <date>
++  test-predicate-da-00
  =/  expected  (from-foo-where [%eq foo date-1])
  %+  expect-eq
    !>  ~[expected expected]
    !>  %-  parse:parse(default-database 'db1')
            "FROM foo WHERE foo = ~2024.01.05 SELECT *; ".
            "FROM foo WHERE foo = ~2024.1.5 SELECT *"
::
::  <date-time> < <column>
++  test-predicate-da-01
  =/  expected  (from-foo-where [%lt date-time-1 foo])
  %+  expect-eq
    !>  ~[expected expected]
    !>  %-  parse:parse(default-database 'db1')
            "FROM foo WHERE ~2024.01.05..07.05.09 < foo SELECT *; ".
            "FROM foo WHERE ~2024.1.5..7.5.9 < foo SELECT *"
::
::  <column> > <date-time>
++  test-predicate-da-02
  =/  expected  (from-foo-where [%gt foo date-time-1])
  %+  expect-eq
    !>  ~[expected expected]
    !>  %-  parse:parse(default-database 'db1')
            "FROM foo WHERE foo > ~2024.01.05..07.05.09 SELECT *; ".
            "FROM foo WHERE foo > ~2024.1.5..7.5.9 SELECT *"
::
::  <column> BETWEEN <date> AND <date>
++  test-predicate-da-03
  =/  expected
    (from-foo-where [%between [%gte foo date-1] [%lte foo date-2]])
  %+  expect-eq
    !>  ~[expected expected]
    !>  %-  parse:parse(default-database 'db1')
            "FROM foo WHERE foo BETWEEN ~2024.01.05 AND ~2024.02.06 ".
            "SELECT *; ".
            "FROM foo WHERE foo BETWEEN ~2024.1.5 AND ~2024.2.6 SELECT *"
::
::  <column> IN (<date>, <date>)
++  test-predicate-da-04
  =/  literals
    %-  crip
    (weld (weld (a-co:co ~2024.2.6) ";") (a-co:co ~2024.1.5))
  =/  expected
    (from-foo-where [%in foo [[%value-literals %da literals] ~ ~]])
  %+  expect-eq
    !>  ~[expected expected]
    !>  %-  parse:parse(default-database 'db1')
            "FROM foo WHERE foo IN (~2024.01.05, ~2024.02.06) SELECT *; ".
            "FROM foo WHERE foo IN (~2024.1.5, ~2024.2.6) SELECT *"
::
::  fail on invalid month and day forms
++  test-fail-predicate-da-00
  %-  expect-fail
  |.  %-  parse:parse(default-database 'db1')
          "FROM foo WHERE foo = ~2024.00.5 SELECT *"
::
::  rejects a WHERE date with day 00
++  test-fail-predicate-da-01
  %-  expect-fail
  |.  %-  parse:parse(default-database 'db1')
          "FROM foo WHERE foo = ~2024.1.00 SELECT *"
::
::  rejects a WHERE date with month 13
++  test-fail-predicate-da-02
  %-  expect-fail
  |.  %-  parse:parse(default-database 'db1')
          "FROM foo WHERE foo = ~2024.13.5 SELECT *"
::
::  rejects a WHERE date with a zero-padded three-digit month
++  test-fail-predicate-da-03
  %-  expect-fail
  |.  %-  parse:parse(default-database 'db1')
          "FROM foo WHERE foo = ~2024.012.5 SELECT *"
::
::  EXISTS <cte-column>
++  cte-c1-col1
  :*  %query
      [~ [%from relation-id=[%qualified-table ~ 'db1' 'dbo' 'bar' ~] ~ ~]]
      scalars=~
      predicate=~
      group-by=~
      having=~
      [%select top=~ columns=~[[%unqualified-column name='col1' alias=~]]]
      order-by=~
      ==
::
::  WHERE EXISTS of a CTE column
++  test-predicate-73
  =/  pred=(tree predicate-component:ast)
    [%exists [[%cte-column 'c1' 'col1'] ~ ~] ~]
  =/  query
    :*  %query
        from-foo
        scalars=~
        pred
        group-by=~
        having=~
        select-all-columns
        order-by=~
        ==
  %+  expect-eq
    !>  :~  :+  %crud-txn
                ctes=~[[%cte name='c1' body=[%query cte-c1-col1]]]
                body=[%query query]
            ==
    !>  %-  parse:parse(default-database 'db1')
            "WITH (FROM bar SELECT col1) AS c1 ".
            "FROM foo WHERE EXISTS c1.col1 SELECT *"
::
::  NOT EXISTS <cte-column>
++  test-predicate-74
  =/  pred=(tree predicate-component:ast)
    [%not-exists [[%cte-column 'c1' 'col1'] ~ ~] ~]
  =/  query
    :*  %query
        from-foo
        scalars=~
        pred
        group-by=~
        having=~
        select-all-columns
        order-by=~
        ==
  %+  expect-eq
    !>  :~  :+  %crud-txn
                ctes=~[[%cte name='c1' body=[%query cte-c1-col1]]]
                body=[%query query]
            ==
    !>  %-  parse:parse(default-database 'db1')
            "WITH (FROM bar SELECT col1) AS c1 ".
            "FROM foo WHERE NOT EXISTS c1.col1 SELECT *"
--
