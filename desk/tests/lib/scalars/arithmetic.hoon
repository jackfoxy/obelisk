/-  ast=obelisk-ast, *obelisk
/+  *scalars,  *test,  *main,  *test-helpers
::
|%
::
::  helper-objects
::
++  default-db           'db1'
++  default-namespace    %dbo
::
::  @p.<database>.<namespace>.<table-or-view>
::  ~sampel-palnet.db2.dba.table1
++  qualified-table-1  :*  %qualified-table
                           ship=(some ~sampel-palnet)
                           database=%db2
                           namespace=%dba
                           name=%table1
                           alias=~
                       ==
::  <column-name>
::  bar
::
++  true-predicate         [n=%eq [n=literal-1 ~ ~] [n=literal-1 ~ ~]]
++  false-predicate         [n=%eq [n=literal-1 ~ ~] [n=[~.ud 0] ~ ~]]
::
++  literal-value-1             literal-1
++  literal-value-2             literal-2
::
++  literal-1             [~.ud 1]
++  literal-2             [~.ud 2]
::  helper gates
::
::  make a qualified column
++  mk-qualified-col
  |=  [tbl=qualified-table name=@tas alias=(unit @t)]
  [%qualified-column tbl name alias]
::
::  make an indexed row
++  mk-indexed-row
  |=  [kvp=(lest [@tas @])]
  :*  %indexed-row
    key=(turn kvp |=(e=[@tas @] +.e))
    data=(malt (limo kvp))
  ==
::
::  make a CTE map-meta keyed by cte name + column name
++  mk-cte-map-meta
  |=  [cte=@tas columns=(list column:ast)]
  ^-  qualified-map-meta
  %+  roll  columns
  |=  [col=column:ast map-meta=qualified-map-meta]
  ^-  qualified-map-meta
  :-  %qualified-map-meta
  %^  ~(put bi:mip +.map-meta)
      [%cte-name cte ~]
      name.col
      [type.col addr.col]
::
::  wrap a single indexed row as a one-row CTE relation
++  mk-single-row-cte
  |=  [cte=@tas columns=(list column:ast) row=indexed-row]
  ^-  full-relation
  :*  %full-relation
      [%cte-name cte ~]
      :~  :*  %set-table
              join=~
              relation-id=~
              schema-tmsp=~
              data-tmsp=~
              columns=columns
              predicate=~
              rowcount=1
              map-meta=[%unqualified-map-meta (mk-unqualified-typ-addr-lookup columns)]
              pri-indx=~
              ordered=%.n
              pri-indexed=*(tree [(list @) (map @tas @)])
              indexed-rows=~[row]
              joined-rows=~
              ==
      ==
      (mk-cte-map-meta cte columns)
      ~
      ==
::
::  table testing harness
::
++  qual-map-meta  %-  mk-qualified-map-meta
                  :~  :-  qualified-table-1
                          %-  addr-columns
                              :~  [%column %col0 ~.ud 0]
                                  [%column %col1 ~.ud 0]
                                  [%column %col2 ~.ud 0]
                                  [%column %col3 ~.ud 0]
                                  ==
                      ==
::
++  unqual-map-meta  :-  %unqualified-map-meta
                         %-  mk-unqualified-typ-addr-lookup
                             %-  addr-columns  :~  [%column %col4 ~.ud 0]
                                                   [%column %col5 ~.ud 0]
                                                   [%column %col6 ~.ud 0]
                                                   [%column %col7 ~.ud 0]
                                                   ==
::
++  qual-lookup  %-  malt
                           %-  limo
                           :~
                             [%col4 ~[qualified-table-1]]
                             [%col5 ~[qualified-table-1]]
                             [%col6 ~[qualified-table-1]]
                             [%col7 ~[qualified-table-1]]
                           ==
::
++  arithmetic-cte-columns
  %-  addr-columns
  :~  [%column %value ~.ud 0]
      ==
::
++  arithmetic-cte-row
  %-  mk-indexed-row
  :~  [%value 3]
      ==
::
++  arithmetic-cte-value  [%cte-column %arithmetic-cte %value]
::
++  ctes
  %-  malt
  %-  limo
  :~  [%arithmetic-cte (mk-single-row-cte %arithmetic-cte arithmetic-cte-columns arithmetic-cte-row)]
  ==
::
++  table-row               %-  mk-indexed-row
                           :~
                             [%col0 0]
                             [%col1 1]
                             [%col2 2]
                             [%col3 3]
                             [%col4 4]
                             [%col5 5]
                             [%col6 6]
                             [%col7 0]
                           ==
::
++  resolved-scalars
  ^-  (map @tas resolved-scalar)
  %-  malt  %-  limo  :~  :-  %scalar1
                              =<  +
                              %:  prepare-scalar
                                    :: evals to 3
                                    ^-  scalar-function:ast
                                    :*  %if-then-else
                                      if=true-predicate
                                      then=arithmetic-q-col-3
                                      else=arithmetic-q-col-2
                                    ==
                                    ctes
                                    qual-lookup
                                    qual-map-meta
                                    *(map @tas resolved-scalar)
                                    (bowl [0 ~2026.4.21])
                                    eny:(bowl [0 ~2026.4.21])
                                    ==
                          ==
::
::
::  tests
::  - DONE:             %eq %neq %gte %gt %lte %lt %in %not-in %between
::                      %not-between %and %or
::  - MISSING:
::  - ???:              %not (doesn't work for qualified/unqualified col)
::  - NOT IMPLEMENTED:  %equiv %not-equiv %exists %not-%exists %all %any
::
::  set up some costant context for tests
::
++  arithmetic-q-col-1  [%qualified-column qualified-table-1 %col1 ~]
++  arithmetic-q-col-2  [%qualified-column qualified-table-1 %col2 ~]
++  arithmetic-q-col-3  [%qualified-column qualified-table-1 %col3 ~]
:: zero-valued qualified column for runtime failure tests
++  arithmetic-q-col-0  [%qualified-column qualified-table-1 %col0 ~]
::
++  arithmetic-u-col-4  [%unqualified-column %col4 ~]
++  arithmetic-u-col-5  [%unqualified-column %col5 ~]
++  arithmetic-u-col-6  [%unqualified-column %col6 ~]
++  arithmetic-u-col-7  [%unqualified-column %col7 ~]
::
::
::
::  @rd test values
::
++  rd-literal-1  [~.rd .~1]  :: .~1
++  rd-literal-2  [~.rd .~2]  :: .~2
::
++  rd-qual-map-meta
  %-  mk-qualified-map-meta
  :~  :-  qualified-table-1
          %-  addr-columns
              :~  [%column %col0 ~.rd 0]
                  [%column %col1 ~.rd 0]
                  [%column %col2 ~.rd 0]
                  [%column %col3 ~.rd 0]
                  ==
      ==
::
++  rd-table-row
  %-  mk-indexed-row
  :~  [%col0 .~0]
      [%col1 .~1]
      [%col2 .~2]
      [%col3 .~3]
      [%col4 .~4]
      [%col5 .~5]
      [%col6 .~6]
      [%col7 .~0]
      ==
::
++  rd-resolved-scalars
  ^-  (map @tas resolved-scalar)
  %-  malt  %-  limo  :~  :-  %scalar1
                              =<  +
                              %:  prepare-scalar
                                    ^-  scalar-function:ast
                                    :*  %if-then-else
                                      if=true-predicate
                                      then=arithmetic-q-col-3
                                      else=arithmetic-q-col-2
                                    ==
                                    ctes
                                    qual-lookup
                                    rd-qual-map-meta
                                    *(map @tas resolved-scalar)
                                    (bowl [0 ~2026.4.21])
                                    eny:(bowl [0 ~2026.4.21])
                                    ==
                          ==
::
++  rd-unqual-map-meta
  :-  %unqualified-map-meta
      %-  mk-unqualified-typ-addr-lookup
          %-  addr-columns  :~  [%column %col4 ~.rd 0]
                                [%column %col5 ~.rd 0]
                                [%column %col6 ~.rd 0]
                                [%column %col7 ~.rd 0]
                                ==
::
::  @sd test values
::
++  sd-literal-1  [~.sd --1]  :: --1
++  sd-literal-2  [~.sd --2]  :: --2
::
++  sd-qual-map-meta
  %-  mk-qualified-map-meta
  :~  :-  qualified-table-1
          %-  addr-columns
              :~  [%column %col0 ~.sd 0]
                  [%column %col1 ~.sd 0]
                  [%column %col2 ~.sd 0]
                  [%column %col3 ~.sd 0]
                  ==
      ==
::
++  sd-table-row
  %-  mk-indexed-row
  :~  [%col0 0]   :: --0
      [%col1 2]   :: --1
      [%col2 4]   :: --2
      [%col3 6]   :: --3
      [%col4 8]   :: --4
      [%col5 10]  :: --5
      [%col6 12]  :: --6
      [%col7 0]   :: --0
      ==
::
++  sd-resolved-scalars
  ^-  (map @tas resolved-scalar)
  %-  malt  %-  limo  :~  :-  %scalar1
                              =<  +
                              %:  prepare-scalar
                                    ^-  scalar-function:ast
                                    :*  %if-then-else
                                      if=true-predicate
                                      then=arithmetic-q-col-3
                                      else=arithmetic-q-col-2
                                    ==
                                    ctes
                                    qual-lookup
                                    sd-qual-map-meta
                                    *(map @tas resolved-scalar)
                                    (bowl [0 ~2026.4.21])
                                    eny:(bowl [0 ~2026.4.21])
                                    ==
                          ==
::
++  sd-unqual-map-meta
  :-  %unqualified-map-meta
      %-  mk-unqualified-typ-addr-lookup
          %-  addr-columns  :~  [%column %col4 ~.sd 0]
                                [%column %col5 ~.sd 0]
                                [%column %col6 ~.sd 0]
                                [%column %col7 ~.sd 0]
                                ==
::
::  tests
::
::  @rd addition (+) of literals, qualified columns and scalar names
++  test-addition-qual-rd
  %:  run-scalar-tests
    ctes
    qual-lookup
    rd-qual-map-meta
    rd-resolved-scalars
    rd-table-row
    :~
    :-  %addition-literal-literal
        :-  :*  %arithmetic
              %lus
              rd-literal-1
              rd-literal-1
              ==
            [~.rd .~2]  :: .~2
    :-  %addition-qualified-col-literal
        :-  :*  %arithmetic
              %lus
              arithmetic-q-col-1
              rd-literal-1
              ==
            [~.rd .~2]  :: .~1+.~1=.~2
    :-  %addition-scalar-name-literal
        :-  :*  %arithmetic
              %lus
              [%scalar-name %scalar1]
              rd-literal-1
              ==
            [~.rd .~4]  :: .~3+.~1=.~4
    :-  %addition-literal-qualified-col
        :-  :*  %arithmetic
              %lus
              rd-literal-1
              arithmetic-q-col-1
              ==
            [~.rd .~2]  :: .~1+.~1=.~2
    :-  %addition-literal-scalar-name
        :-  :*  %arithmetic
              %lus
              rd-literal-1
              [%scalar-name %scalar1]
              ==
            [~.rd .~4]  :: .~1+.~3=.~4
  ==
  ==
::
::  @sd addition (+) of literals, qualified columns and scalar names
++  test-addition-qual-sd
  %:  run-scalar-tests
    ctes
    qual-lookup
    sd-qual-map-meta
    sd-resolved-scalars
    sd-table-row
    :~
    :-  %addition-literal-literal
        :-  :*  %arithmetic
              %lus
              sd-literal-1
              sd-literal-1
              ==
            [~.sd --2]  :: --1+--1=--2
    :-  %addition-qualified-col-literal
        :-  :*  %arithmetic
              %lus
              arithmetic-q-col-1
              sd-literal-1
              ==
            [~.sd --2]  :: --1+--1=--2
    :-  %addition-scalar-name-literal
        :-  :*  %arithmetic
              %lus
              [%scalar-name %scalar1]
              sd-literal-1
              ==
            [~.sd --4]  :: --3+--1=--4
    :-  %addition-literal-qualified-col
        :-  :*  %arithmetic
              %lus
              sd-literal-1
              arithmetic-q-col-1
              ==
            [~.sd --2]  :: --1+--1=--2
    :-  %addition-literal-scalar-name
        :-  :*  %arithmetic
              %lus
              sd-literal-1
              [%scalar-name %scalar1]
              ==
            [~.sd --4]  :: --1+--3=--4
  ==
  ==
::
::  @ud addition (+) of literals, qualified columns and scalar names
++  test-addition-qual-ud
  %:  run-scalar-tests
    ctes
    qual-lookup
    qual-map-meta
    resolved-scalars
    table-row
    :~
    :-  %addition-literal-literal
        :-  :*  %arithmetic
              %lus
              literal-value-1
              literal-value-1
              ==
            [~.ud 2]
    :-  %addition-qualified-col-literal
        :-  :*  %arithmetic
              %lus
              arithmetic-q-col-1
              literal-value-1
              ==
            [~.ud 2]
    :-  %addition-scalar-name-literal
        :-  :*  %arithmetic
              %lus
              [%scalar-name %scalar1]
              literal-value-1
              ==
            [~.ud 4]
    :-  %addition-literal-qualified-col
        :-  :*  %arithmetic
              %lus
              literal-value-1
              arithmetic-q-col-1
              ==
            [~.ud 2]
    :-  %addition-literal-scalar-name
        :-  :*  %arithmetic
              %lus
              literal-value-1
              [%scalar-name %scalar1]
              ==
            [~.ud 4]
  ==
  ==
::
::  @rd subtraction (-) of literals, qualified columns and scalar names
++  test-subtraction-qual-rd
  %:  run-scalar-tests
    ctes
    qual-lookup
    rd-qual-map-meta
    rd-resolved-scalars
    rd-table-row
    :~
    :-  %subtraction-literal-literal
        :-  :*  %arithmetic
              %hep
              rd-literal-2
              rd-literal-1
              ==
            [~.rd .~1]  :: .~2-.~1=.~1
    :-  %subtraction-qualified-col-literal
        :-  :*  %arithmetic
              %hep
              arithmetic-q-col-1
              rd-literal-1
              ==
            [~.rd .~0]  :: .~1-.~1=.~0
    :-  %subtraction-scalar-name-literal
        :-  :*  %arithmetic
              %hep
              [%scalar-name %scalar1]
              rd-literal-1
              ==
            [~.rd .~2]  :: .~3-.~1=.~2
    :-  %subtraction-literal-qualified-col
        :-  :*  %arithmetic
              %hep
              rd-literal-1
              arithmetic-q-col-1
              ==
            [~.rd .~0]  :: .~1-.~1=.~0
    :-  %subtraction-literal-scalar-name
        :-  :*  %arithmetic
              %hep
              [~.rd .~5]
              [%scalar-name %scalar1]
              ==
            [~.rd .~2]  :: .~5-.~3=.~2
  ==
  ==
::
::  @sd subtraction (-) of literals, qualified columns and scalar names
++  test-subtraction-qual-sd
  %:  run-scalar-tests
    ctes
    qual-lookup
    sd-qual-map-meta
    sd-resolved-scalars
    sd-table-row
    :~
    :-  %subtraction-literal-literal
        :-  :*  %arithmetic
              %hep
              sd-literal-2
              sd-literal-1
              ==
            [~.sd --1]  :: --2---1=--1
    :-  %subtraction-qualified-col-literal
        :-  :*  %arithmetic
              %hep
              arithmetic-q-col-1
              sd-literal-1
              ==
            [~.sd --0]  :: --1---1=--0
    :-  %subtraction-scalar-name-literal
        :-  :*  %arithmetic
              %hep
              [%scalar-name %scalar1]
              sd-literal-1
              ==
            [~.sd --2]  :: --3---1=--2
    :-  %subtraction-literal-qualified-col
        :-  :*  %arithmetic
              %hep
              sd-literal-1
              arithmetic-q-col-1
              ==
            [~.sd --0]  :: --1---1=--0
    :-  %subtraction-literal-scalar-name
        :-  :*  %arithmetic
              %hep
              [~.sd --5]
              [%scalar-name %scalar1]
              ==
            [~.sd --2]  :: --5---3=--2
  ==
  ==
::
::  @ud subtraction (-) of literals, qualified columns and scalar names
++  test-subtraction-qual-ud
  %:  run-scalar-tests
    ctes
    qual-lookup
    qual-map-meta
    resolved-scalars
    table-row
    :~
    :-  %subtraction-literal-literal
        :-  :*  %arithmetic
              %hep
              literal-value-2
              literal-value-1
              ==
            [~.ud 1]
    :-  %subtraction-qualified-col-literal
        :-  :*  %arithmetic
              %hep
              arithmetic-q-col-1
              literal-value-1
              ==
            [~.ud 0]
    :-  %subtraction-scalar-name-literal
        :-  :*  %arithmetic
              %hep
              [%scalar-name %scalar1]
              literal-value-1
              ==
            [~.ud 2]
    :-  %subtraction-literal-qualified-col
        :-  :*  %arithmetic
              %hep
              literal-value-1
              arithmetic-q-col-1
              ==
            [~.ud 0]
    :-  %subtraction-literal-scalar-name
        :-  :*  %arithmetic
              %hep
              [~.ud 5]
              [%scalar-name %scalar1]
              ==
            [~.ud 2]
  ==
  ==
::
::  @rd multiplication (*) of literals, qualified columns and scalar names
++  test-multiplication-qual-rd
  %:  run-scalar-tests
    ctes
    qual-lookup
    rd-qual-map-meta
    rd-resolved-scalars
    rd-table-row
    :~
    :-  %multiplication-literal-literal
        :-  :*  %arithmetic
              %tar
              rd-literal-2
              rd-literal-2
              ==
            [~.rd .~4]  :: .~2×.~2=.~4
    :-  %multiplication-qualified-col-literal
        :-  :*  %arithmetic
              %tar
              arithmetic-q-col-2
              rd-literal-1
              ==
            [~.rd .~2]  :: .~2×.~1=.~2
    :-  %multiplication-scalar-name-literal
        :-  :*  %arithmetic
              %tar
              [%scalar-name %scalar1]
              rd-literal-1
              ==
            [~.rd .~3]  :: .~3×.~1=.~3
    :-  %multiplication-literal-qualified-col
        :-  :*  %arithmetic
              %tar
              rd-literal-1
              arithmetic-q-col-2
              ==
            [~.rd .~2]  :: .~1×.~2=.~2
    :-  %multiplication-literal-scalar-name
        :-  :*  %arithmetic
              %tar
              rd-literal-1
              [%scalar-name %scalar1]
              ==
            [~.rd .~3]  :: .~1×.~3=.~3
  ==
  ==
::
::  @sd multiplication (*) of literals, qualified columns and scalar names
++  test-multiplication-qual-sd
  %:  run-scalar-tests
    ctes
    qual-lookup
    sd-qual-map-meta
    sd-resolved-scalars
    sd-table-row
    :~
    :-  %multiplication-literal-literal
        :-  :*  %arithmetic
              %tar
              sd-literal-2
              sd-literal-2
              ==
            [~.sd --4]  :: --2×--2=--4
    :-  %multiplication-qualified-col-literal
        :-  :*  %arithmetic
              %tar
              arithmetic-q-col-2
              sd-literal-1
              ==
            [~.sd --2]  :: --2×--1=--2
    :-  %multiplication-scalar-name-literal
        :-  :*  %arithmetic
              %tar
              [%scalar-name %scalar1]
              sd-literal-1
              ==
            [~.sd --3]  :: --3×--1=--3
    :-  %multiplication-literal-qualified-col
        :-  :*  %arithmetic
              %tar
              sd-literal-1
              arithmetic-q-col-2
              ==
            [~.sd --2]  :: --1×--2=--2
    :-  %multiplication-literal-scalar-name
        :-  :*  %arithmetic
              %tar
              sd-literal-1
              [%scalar-name %scalar1]
              ==
            [~.sd --3]  :: --1×--3=--3
  ==
  ==
::
::  @ud multiplication (*) of literals, qualified columns and scalar names
++  test-multiplication-qual-ud
  %:  run-scalar-tests
    ctes
    qual-lookup
    qual-map-meta
    resolved-scalars
    table-row
    :~
    :-  %multiplication-literal-literal
        :-  :*  %arithmetic
              %tar
              literal-value-2
              literal-value-2
              ==
            [~.ud 4]
    :-  %multiplication-qualified-col-literal
        :-  :*  %arithmetic
              %tar
              arithmetic-q-col-2
              literal-value-1
              ==
            [~.ud 2]
    :-  %multiplication-scalar-name-literal
        :-  :*  %arithmetic
              %tar
              [%scalar-name %scalar1]
              literal-value-1
              ==
            [~.ud 3]
    :-  %multiplication-literal-qualified-col
        :-  :*  %arithmetic
              %tar
              literal-value-1
              arithmetic-q-col-2
              ==
            [~.ud 2]
    :-  %multiplication-literal-scalar-name
        :-  :*  %arithmetic
              %tar
              literal-value-1
              [%scalar-name %scalar1]
              ==
            [~.ud 3]
  ==
  ==
::
::  @rd division (/) of literals, qualified columns and scalar names
++  test-division-qual-rd
  %:  run-scalar-tests
    ctes
    qual-lookup
    rd-qual-map-meta
    rd-resolved-scalars
    rd-table-row
    :~
    :-  %division-literal-literal
        :-  :*  %arithmetic
              %fas
              rd-literal-2
              rd-literal-2
              ==
            [~.rd .~1]  :: .~2÷.~2=.~1
    :-  %division-qualified-col-literal
        :-  :*  %arithmetic
              %fas
              arithmetic-q-col-2
              rd-literal-1
              ==
            [~.rd .~2]  :: .~2÷.~1=.~2
    :-  %division-scalar-name-literal
        :-  :*  %arithmetic
              %fas
              [%scalar-name %scalar1]
              rd-literal-1
              ==
            [~.rd .~3]  :: .~3÷.~1=.~3
    :-  %division-literal-qualified-col
        :-  :*  %arithmetic
              %fas
              rd-literal-1
              arithmetic-q-col-2
              ==
            [~.rd .~0.5]  :: .~1÷.~2=.~0.5
    :-  %division-literal-scalar-name
        :-  :*  %arithmetic
              %fas
              rd-literal-1
              [%scalar-name %scalar1]
              ==
            [~.rd .~0.33333333333333331]  :: .~1÷.~3=0.333...
  ==
  ==
::
::  @sd division (/) of literals, qualified columns and scalar names
++  test-division-qual-sd
  %:  run-scalar-tests
    ctes
    qual-lookup
    sd-qual-map-meta
    sd-resolved-scalars
    sd-table-row
    :~
    :-  %division-literal-literal
        :-  :*  %arithmetic
              %fas
              sd-literal-2
              sd-literal-2
              ==
            [~.sd --1]  :: --2÷--2=--1
    :-  %division-qualified-col-literal
        :-  :*  %arithmetic
              %fas
              arithmetic-q-col-2
              sd-literal-1
              ==
            [~.sd --2]  :: --2÷--1=--2
    :-  %division-scalar-name-literal
        :-  :*  %arithmetic
              %fas
              [%scalar-name %scalar1]
              sd-literal-1
              ==
            [~.sd --3]  :: --3÷--1=--3
    :-  %division-literal-qualified-col
        :-  :*  %arithmetic
              %fas
              sd-literal-1
              arithmetic-q-col-2
              ==
            [~.sd --0]  :: --1÷--2=--0
    :-  %division-literal-scalar-name
        :-  :*  %arithmetic
              %fas
              sd-literal-1
              [%scalar-name %scalar1]
              ==
            [~.sd --0]  :: --1÷--3=--0
  ==
  ==
::
::  @ud division (/) of literals, qualified columns and scalar names
++  test-division-qual-ud
  %:  run-scalar-tests
    ctes
    qual-lookup
    qual-map-meta
    resolved-scalars
    table-row
    :~
    :-  %division-literal-literal
        :-  :*  %arithmetic
              %fas
              literal-value-2
              literal-value-2
              ==
            [~.ud 1]
    :-  %division-qualified-col-literal
        :-  :*  %arithmetic
              %fas
              arithmetic-q-col-2
              literal-value-1
              ==
            [~.ud 2]
    :-  %division-scalar-name-literal
        :-  :*  %arithmetic
              %fas
              [%scalar-name %scalar1]
              literal-value-1
              ==
            [~.ud 3]
    :-  %division-literal-qualified-col
        :-  :*  %arithmetic
              %fas
              literal-value-1
              arithmetic-q-col-2
              ==
            [~.ud 0]
    :-  %division-literal-scalar-name
        :-  :*  %arithmetic
              %fas
              literal-value-1
              [%scalar-name %scalar1]
              ==
            [~.ud 0]
  ==
  ==
::
::  @rd exponentiation (^) of literals, qualified columns and scalar names
++  test-exponentiation-qual-rd
  %:  run-scalar-tests
    ctes
    qual-lookup
    rd-qual-map-meta
    rd-resolved-scalars
    rd-table-row
    :~
    :-  %exponentiation-literal-literal
        :-  :*  %arithmetic
              %ket
              rd-literal-2
              rd-literal-2
              ==
            [~.rd .~4]  :: .~2^.~2=.~4
    :-  %exponentiation-qualified-col-literal
        :-  :*  %arithmetic
              %ket
              arithmetic-q-col-2
              rd-literal-2
              ==
            [~.rd .~4]  :: .~2^.~2=.~4
    :-  %exponentiation-literal-qualified-col
        :-  :*  %arithmetic
              %ket
              rd-literal-2
              arithmetic-q-col-3
              ==
            [~.rd .~8]  :: .~2^.~3=.~8
    :-  %exponentiation-qualified-col-qualified-col
        :-  :*  %arithmetic
              %ket
              arithmetic-q-col-3
              arithmetic-q-col-2
              ==
            [~.rd .~9]  :: .~3^.~2=.~9
    :-  %exponentiation-literal-ud-exponent
        :-  :*  %arithmetic
              %ket
              rd-literal-2
              [~.ud 3]
              ==
            [~.rd .~8]  :: .~2^3=.~8
    :-  %exponentiation-literal-sd-exponent
        :-  :*  %arithmetic
              %ket
              rd-literal-2
              [~.sd --3]
              ==
            [~.rd .~8]  :: .~2^--3=.~8
    :-  %exponentiation-qualified-col-ud-exponent
        :-  :*  %arithmetic
              %ket
              arithmetic-q-col-3
              [~.ud 2]
              ==
            [~.rd .~9]  :: .~3^2=.~9
    :-  %exponentiation-negative-numerand-literal
        :-  :*  %arithmetic
              %ket
              [~.rd .~-2]
              rd-literal-2
              ==
            [~.rd .~4]  :: .~-2^.~2=.~4
    :-  %exponentiation-negative-numerand-ud-exponent
        :-  :*  %arithmetic
              %ket
              [~.rd .~-2]
              [~.ud 3]
              ==
            [~.rd .~-8]  :: .~-2^3=.~-8
  ==
  ==
::
::  @ud exponentiation (^) of literals, qualified columns and scalar names
++  test-exponentiation-qual-ud
  %:  run-scalar-tests
    ctes
    qual-lookup
    qual-map-meta
    resolved-scalars
    table-row
    :~
    :-  %exponentiation-literal-literal
        :-  :*  %arithmetic
              %ket
              [~.ud 3]
              literal-value-2
              ==
            [~.ud 9]
    :-  %exponentiation-qualified-col-literal
        :-  :*  %arithmetic
              %ket
              arithmetic-q-col-2
              literal-value-1
              ==
            [~.ud 2]
    :-  %exponentiation-scalar-name-literal
        :-  :*  %arithmetic
              %ket
              [%scalar-name %scalar1]
              literal-value-2
              ==
            [~.ud 9]
    :-  %exponentiation-literal-qualified-col
        :-  :*  %arithmetic
              %ket
              literal-value-2
              arithmetic-q-col-2
              ==
            [~.ud 4]
    :-  %exponentiation-literal-scalar-name
        :-  :*  %arithmetic
              %ket
              literal-value-2
              [%scalar-name %scalar1]
              ==
            [~.ud 8]
    :-  %exponentiation-literal-sd-exponent
        :-  :*  %arithmetic
              %ket
              [~.ud 3]
              [~.sd --2]
              ==
            [~.sd --9]  :: 3^--2=--9, a signed exponent makes the base signed
    :-  %exponentiation-literal-rd-exponent
        :-  :*  %arithmetic
              %ket
              literal-value-2
              rd-literal-2
              ==
            [~.rd .~4]  :: 2^.~2=.~4, a float exponent gives the float
    :-  %exponentiation-qualified-col-sd-exponent
        :-  :*  %arithmetic
              %ket
              arithmetic-q-col-3
              [~.sd --2]
              ==
            [~.sd --9]  :: 3^--2=--9
    :-  %exponentiation-qualified-col-rd-exponent
        :-  :*  %arithmetic
              %ket
              arithmetic-q-col-3
              rd-literal-2
              ==
            [~.rd .~9]  :: 3^.~2=.~9
  ==
  ==
::
::  @sd exponentiation (^) of literals, qualified columns and scalar names
++  test-exponentiation-qual-sd
  %:  run-scalar-tests
    ctes
    qual-lookup
    sd-qual-map-meta
    sd-resolved-scalars
    sd-table-row
    :~
    :-  %exponentiation-literal-literal
        :-  :*  %arithmetic
              %ket
              sd-literal-2
              sd-literal-2
              ==
            [~.sd --4]  :: --2^--2=--4
    :-  %exponentiation-qualified-col-literal
        :-  :*  %arithmetic
              %ket
              arithmetic-q-col-3
              sd-literal-2
              ==
            [~.sd --9]  :: --3^--2=--9
    :-  %exponentiation-literal-qualified-col
        :-  :*  %arithmetic
              %ket
              sd-literal-2
              arithmetic-q-col-3
              ==
            [~.rd .~8]  :: --2^--3=.~8, a column exponent gives @rd
    :-  %exponentiation-qualified-col-qualified-col
        :-  :*  %arithmetic
              %ket
              arithmetic-q-col-3
              arithmetic-q-col-2
              ==
            [~.rd .~9]  :: --3^--2=.~9
    :-  %exponentiation-negative-numerand-literal
        :-  :*  %arithmetic
              %ket
              [~.sd -3]
              arithmetic-q-col-2
              ==
            [~.rd .~9]  :: -3^--2=.~9
    :-  %exponentiation-literal-ud-exponent
        :-  :*  %arithmetic
              %ket
              sd-literal-2
              [~.ud 3]
              ==
            [~.sd --8]  :: --2^3=--8
    :-  %exponentiation-literal-rd-exponent
        :-  :*  %arithmetic
              %ket
              sd-literal-2
              rd-literal-2
              ==
            [~.rd .~4]  :: --2^.~2=.~4
    :-  %exponentiation-qualified-col-ud-exponent
        :-  :*  %arithmetic
              %ket
              arithmetic-q-col-3
              [~.ud 2]
              ==
            [~.sd --9]  :: --3^2=--9
    :-  %exponentiation-qualified-col-rd-exponent
        :-  :*  %arithmetic
              %ket
              arithmetic-q-col-3
              rd-literal-2
              ==
            [~.rd .~9]  :: --3^.~2=.~9
    :-  %exponentiation-negative-numerand-ud-exponent
        :-  :*  %arithmetic
              %ket
              [~.sd -3]
              [~.ud 2]
              ==
            [~.sd --9]  :: -3^2=--9
    :-  %exponentiation-negative-numerand-rd-exponent
        :-  :*  %arithmetic
              %ket
              [~.sd -3]
              rd-literal-2
              ==
            [~.rd .~9]  :: -3^.~2=.~9
  ==
  ==
::
::  @sd remainder (%) of literals, qualified columns and scalar names
++  test-remainder-qual-sd
  %:  run-scalar-tests
    ctes
    qual-lookup
    sd-qual-map-meta
    sd-resolved-scalars
    sd-table-row
    :~
    :-  %remainder-literal-literal
        :-  :*  %arithmetic
              %cen
              [~.sd --5]
              sd-literal-2
              ==
            [~.sd --1]  :: --5 rem --2 = --1
    :-  %remainder-qualified-col-literal
        :-  :*  %arithmetic
              %cen
              arithmetic-q-col-3
              sd-literal-2
              ==
            [~.sd --1]  :: --3 rem --2 = --1
    :-  %remainder-literal-qualified-col
        :-  :*  %arithmetic
              %cen
              [~.sd --5]
              arithmetic-q-col-3
              ==
            [~.sd --2]  :: --5 rem --3 = --2
    :-  %remainder-qualified-col-qualified-col
        :-  :*  %arithmetic
              %cen
              arithmetic-q-col-3
              arithmetic-q-col-2
              ==
            [~.sd --1]  :: --3 rem --2 = --1
  ==
  ==
::
::  @ud remainder (%) of literals, qualified columns and scalar names
++  test-remainder-qual-ud
  %:  run-scalar-tests
    ctes
    qual-lookup
    qual-map-meta
    resolved-scalars
    table-row
    :~
    :-  %remainder-literal-literal
        :-  :*  %arithmetic
              %cen
              [~.ud 5]
              literal-value-2
              ==
            [~.ud 1]
    :-  %remainder-qualified-col-literal
        :-  :*  %arithmetic
              %cen
              arithmetic-q-col-3
              literal-value-2
              ==
            [~.ud 1]
    :-  %remainder-literal-qualified-col
        :-  :*  %arithmetic
              %cen
              [~.ud 5]
              arithmetic-q-col-3
              ==
            [~.ud 2]
    :-  %remainder-qualified-col-qualified-col
        :-  :*  %arithmetic
              %cen
              arithmetic-q-col-3
              arithmetic-q-col-2
              ==
            [~.ud 1]
  ==
  ==
::
::  @rd addition (+) of literals, unqualified columns and scalar names
++  test-addition-unqual-rd
  %:  run-scalar-tests
    ctes
    qual-lookup
    rd-unqual-map-meta
    rd-resolved-scalars
    rd-table-row
    :~
    :-  %addition-unqualified-col-literal
        :-  :*  %arithmetic
              %lus
              arithmetic-u-col-4
              rd-literal-1
              ==
            [~.rd .~5]  :: .~4+.~1=.~5
    :-  %addition-literal-unqualified-col
        :-  :*  %arithmetic
              %lus
              rd-literal-1
              arithmetic-u-col-4
              ==
            [~.rd .~5]  :: .~1+.~4=.~5
  ==
  ==
::
::  @sd addition (+) of literals, unqualified columns and scalar names
++  test-addition-unqual-sd
  %:  run-scalar-tests
    ctes
    qual-lookup
    sd-unqual-map-meta
    sd-resolved-scalars
    sd-table-row
    :~
    :-  %addition-unqualified-col-literal
        :-  :*  %arithmetic
              %lus
              arithmetic-u-col-4
              sd-literal-1
              ==
            [~.sd --5]  :: --4+--1=--5
    :-  %addition-literal-unqualified-col
        :-  :*  %arithmetic
              %lus
              sd-literal-1
              arithmetic-u-col-4
              ==
            [~.sd --5]  :: --1+--4=--5
  ==
  ==
::
::  @ud addition (+) of literals, unqualified columns and scalar names
++  test-addition-unqual-ud
  %:  run-scalar-tests
    ctes
    qual-lookup
    unqual-map-meta
    resolved-scalars
    table-row
    :~
    :-  %addition-unqualified-col-literal
        :-  :*  %arithmetic
              %lus
              arithmetic-u-col-4
              literal-value-1
              ==
            [~.ud 5]
    :-  %addition-literal-unqualified-col
        :-  :*  %arithmetic
              %lus
              literal-value-1
              arithmetic-u-col-4
              ==
            [~.ud 5]
  ==
  ==
::
::  @rd subtraction (-) of literals, unqualified columns and scalar names
++  test-subtraction-unqual-rd
  %:  run-scalar-tests
    ctes
    qual-lookup
    rd-unqual-map-meta
    rd-resolved-scalars
    rd-table-row
    :~
    :-  %subtraction-unqualified-col-literal
        :-  :*  %arithmetic
              %hep
              arithmetic-u-col-5
              rd-literal-1
              ==
            [~.rd .~4]  :: .~5-.~1=.~4
    :-  %subtraction-literal-unqualified-col
        :-  :*  %arithmetic
              %hep
              [~.rd .~9]
              arithmetic-u-col-5
              ==
            [~.rd .~4]  :: .~9-.~5=.~4
  ==
  ==
::
::  @sd subtraction (-) of literals, unqualified columns and scalar names
++  test-subtraction-unqual-sd
  %:  run-scalar-tests
    ctes
    qual-lookup
    sd-unqual-map-meta
    sd-resolved-scalars
    sd-table-row
    :~
    :-  %subtraction-unqualified-col-literal
        :-  :*  %arithmetic
              %hep
              arithmetic-u-col-5
              sd-literal-1
              ==
            [~.sd --4]  :: --5---1=--4
    :-  %subtraction-literal-unqualified-col
        :-  :*  %arithmetic
              %hep
              [~.sd --9]
              arithmetic-u-col-5
              ==
            [~.sd --4]  :: --9---5=--4
  ==
  ==
::
::  @ud subtraction (-) of literals, unqualified columns and scalar names
++  test-subtraction-unqual-ud
  %:  run-scalar-tests
    ctes
    qual-lookup
    unqual-map-meta
    resolved-scalars
    table-row
    :~
    :-  %subtraction-unqualified-col-literal
        :-  :*  %arithmetic
              %hep
              arithmetic-u-col-5
              literal-value-1
              ==
            [~.ud 4]
    :-  %subtraction-literal-unqualified-col
        :-  :*  %arithmetic
              %hep
              [~.ud 9]
              arithmetic-u-col-5
              ==
            [~.ud 4]
  ==
  ==
::
::  @rd multiplication (*) of literals, unqualified columns and scalar names
++  test-multiplication-unqual-rd
  %:  run-scalar-tests
    ctes
    qual-lookup
    rd-unqual-map-meta
    rd-resolved-scalars
    rd-table-row
    :~
    :-  %multiplication-unqualified-col-literal
        :-  :*  %arithmetic
              %tar
              arithmetic-u-col-5
              rd-literal-1
              ==
            [~.rd .~5]  :: .~5×.~1=.~5
    :-  %multiplication-literal-unqualified-col
        :-  :*  %arithmetic
              %tar
              rd-literal-1
              arithmetic-u-col-5
              ==
            [~.rd .~5]  :: .~1×.~5=.~5
  ==
  ==
::
::  @sd multiplication (*) of literals, unqualified columns and scalar names
++  test-multiplication-unqual-sd
  %:  run-scalar-tests
    ctes
    qual-lookup
    sd-unqual-map-meta
    sd-resolved-scalars
    sd-table-row
    :~
    :-  %multiplication-unqualified-col-literal
        :-  :*  %arithmetic
              %tar
              arithmetic-u-col-5
              sd-literal-1
              ==
            [~.sd --5]  :: --5×--1=--5
    :-  %multiplication-literal-unqualified-col
        :-  :*  %arithmetic
              %tar
              sd-literal-1
              arithmetic-u-col-5
              ==
            [~.sd --5]  :: --1×--5=--5
  ==
  ==
::
::  @ud multiplication (*) of literals, unqualified columns and scalar names
++  test-multiplication-unqual-ud
  %:  run-scalar-tests
    ctes
    qual-lookup
    unqual-map-meta
    resolved-scalars
    table-row
    :~
    :-  %multiplication-unqualified-col-literal
        :-  :*  %arithmetic
              %tar
              arithmetic-u-col-5
              literal-value-1
              ==
            [~.ud 5]
    :-  %multiplication-literal-unqualified-col
        :-  :*  %arithmetic
              %tar
              literal-value-1
              arithmetic-u-col-5
              ==
            [~.ud 5]
  ==
  ==
::
::  @rd division (/) of literals, unqualified columns and scalar names
++  test-division-unqual-rd
  %:  run-scalar-tests
    ctes
    qual-lookup
    rd-unqual-map-meta
    rd-resolved-scalars
    rd-table-row
    :~
    :-  %division-unqualified-col-literal
        :-  :*  %arithmetic
              %fas
              arithmetic-u-col-5
              rd-literal-1
              ==
            [~.rd .~5]  :: .~5÷.~1=.~5
    :-  %division-literal-unqualified-col
        :-  :*  %arithmetic
              %fas
              rd-literal-1
              arithmetic-u-col-5
              ==
            [~.rd .~0.19999999999999998]  :: .~1÷.~5=.~0.2
  ==
  ==
::
::  @sd division (/) of literals, unqualified columns and scalar names
++  test-division-unqual-sd
  %:  run-scalar-tests
    ctes
    qual-lookup
    sd-unqual-map-meta
    sd-resolved-scalars
    sd-table-row
    :~
    :-  %division-unqualified-col-literal
        :-  :*  %arithmetic
              %fas
              arithmetic-u-col-5
              sd-literal-1
              ==
            [~.sd --5]  :: --5÷--1=--5
    :-  %division-literal-unqualified-col
        :-  :*  %arithmetic
              %fas
              sd-literal-1
              arithmetic-u-col-5
              ==
            [~.sd --0]  :: --1÷--5=--0
  ==
  ==
::
::  @ud division (/) of literals, unqualified columns and scalar names
++  test-division-unqual-ud
  %:  run-scalar-tests
    ctes
    qual-lookup
    unqual-map-meta
    resolved-scalars
    table-row
    :~
    :-  %division-unqualified-col-literal
        :-  :*  %arithmetic
              %fas
              arithmetic-u-col-5
              literal-value-1
              ==
            [~.ud 5]
    :-  %division-literal-unqualified-col
        :-  :*  %arithmetic
              %fas
              literal-value-1
              arithmetic-u-col-5
              ==
            [~.ud 0]
  ==
  ==
::
::  @rd exponentiation (^) of literals, unqualified columns and scalar names
++  test-exponentiation-unqual-rd
  %:  run-scalar-tests
    ctes
    qual-lookup
    rd-unqual-map-meta
    rd-resolved-scalars
    rd-table-row
    :~
    :-  %exponentiation-literal-literal
        :-  :*  %arithmetic
              %ket
              rd-literal-2
              rd-literal-2
              ==
            [~.rd .~4]  :: .~2^.~2=.~4
    :-  %exponentiation-unqualified-col-literal
        :-  :*  %arithmetic
              %ket
              arithmetic-u-col-4
              rd-literal-2
              ==
            [~.rd .~16]  :: .~4^.~2=.~16
    :-  %exponentiation-literal-unqualified-col
        :-  :*  %arithmetic
              %ket
              rd-literal-2
              arithmetic-u-col-5
              ==
            [~.rd .~32]  :: .~2^.~5=.~32
    :-  %exponentiation-unqualified-col-unqualified-col
        :-  :*  %arithmetic
              %ket
              arithmetic-u-col-4
              arithmetic-u-col-5
              ==
            [~.rd .~1024]  :: .~4^.~5=.~1024
    :-  %exponentiation-literal-ud-exponent
        :-  :*  %arithmetic
              %ket
              rd-literal-2
              [~.ud 3]
              ==
            [~.rd .~8]  :: .~2^3=.~8
    :-  %exponentiation-literal-sd-exponent
        :-  :*  %arithmetic
              %ket
              rd-literal-2
              [~.sd --3]
              ==
            [~.rd .~8]  :: .~2^--3=.~8
    :-  %exponentiation-unqualified-col-ud-exponent
        :-  :*  %arithmetic
              %ket
              arithmetic-u-col-4
              [~.ud 2]
              ==
            [~.rd .~16]  :: .~4^2=.~16
    :-  %exponentiation-negative-numerand-literal
        :-  :*  %arithmetic
              %ket
              [~.rd .~-2]
              rd-literal-2
              ==
            [~.rd .~4]  :: .~-2^.~2=.~4
    :-  %exponentiation-negative-numerand-ud-exponent
        :-  :*  %arithmetic
              %ket
              [~.rd .~-2]
              [~.ud 3]
              ==
            [~.rd .~-8]  :: .~-2^3=.~-8
  ==
  ==
::
::  @ud exponentiation (^) of literals, unqualified columns and scalar names
++  test-exponentiation-unqual-ud
  %:  run-scalar-tests
    ctes
    qual-lookup
    unqual-map-meta
    resolved-scalars
    table-row
    :~
    :-  %exponentiation-unqualified-col-literal
        :-  :*  %arithmetic
              %ket
              arithmetic-u-col-5
              literal-value-2
              ==
            [~.ud 25]
    :-  %exponentiation-literal-unqualified-col
        :-  :*  %arithmetic
              %ket
              literal-value-2
              arithmetic-u-col-5
              ==
            [~.ud 32]
    :-  %exponentiation-literal-sd-exponent
        :-  :*  %arithmetic
              %ket
              literal-value-2
              [~.sd --3]
              ==
            [~.sd --8]  :: 2^--3=--8
    :-  %exponentiation-literal-rd-exponent
        :-  :*  %arithmetic
              %ket
              literal-value-2
              rd-literal-2
              ==
            [~.rd .~4]  :: 2^.~2=.~4
    :-  %exponentiation-unqualified-col-sd-exponent
        :-  :*  %arithmetic
              %ket
              arithmetic-u-col-5
              [~.sd --2]
              ==
            [~.sd --25]  :: 5^--2=--25
    :-  %exponentiation-unqualified-col-rd-exponent
        :-  :*  %arithmetic
              %ket
              arithmetic-u-col-5
              rd-literal-2
              ==
            [~.rd .~25]  :: 5^.~2=.~25
  ==
  ==
::
::  @sd exponentiation (^) of literals, unqualified columns and scalar names
++  test-exponentiation-unqual-sd
  %:  run-scalar-tests
    ctes
    qual-lookup
    sd-unqual-map-meta
    sd-resolved-scalars
    sd-table-row
    :~
    :-  %exponentiation-literal-literal
        :-  :*  %arithmetic
              %ket
              sd-literal-2
              sd-literal-2
              ==
            [~.sd --4]  :: --2^--2=--4
    :-  %exponentiation-unqualified-col-literal
        :-  :*  %arithmetic
              %ket
              arithmetic-u-col-4
              sd-literal-2
              ==
            [~.sd --16]  :: --4^--2=--16
    :-  %exponentiation-literal-unqualified-col
        :-  :*  %arithmetic
              %ket
              sd-literal-2
              arithmetic-u-col-5
              ==
            [~.rd .~32]  :: --2^--5=.~32, a column exponent gives @rd
    :-  %exponentiation-unqualified-col-unqualified-col
        :-  :*  %arithmetic
              %ket
              arithmetic-u-col-4
              arithmetic-u-col-5
              ==
            [~.rd .~1024]  :: --4^--5=.~1024
    :-  %exponentiation-negative-numerand-literal
        :-  :*  %arithmetic
              %ket
              [~.sd -2]
              arithmetic-u-col-5
              ==
            [~.rd .~-32]  :: -2^--5=.~-32
    :-  %exponentiation-literal-ud-exponent
        :-  :*  %arithmetic
              %ket
              sd-literal-2
              [~.ud 3]
              ==
            [~.sd --8]  :: --2^3=--8
    :-  %exponentiation-literal-rd-exponent
        :-  :*  %arithmetic
              %ket
              sd-literal-2
              rd-literal-2
              ==
            [~.rd .~4]  :: --2^.~2=.~4
    :-  %exponentiation-unqualified-col-ud-exponent
        :-  :*  %arithmetic
              %ket
              arithmetic-u-col-4
              [~.ud 2]
              ==
            [~.sd --16]  :: --4^2=--16
    :-  %exponentiation-unqualified-col-rd-exponent
        :-  :*  %arithmetic
              %ket
              arithmetic-u-col-4
              rd-literal-2
              ==
            [~.rd .~16]  :: --4^.~2=.~16
    :-  %exponentiation-negative-numerand-ud-exponent
        :-  :*  %arithmetic
              %ket
              [~.sd -2]
              [~.ud 3]
              ==
            [~.sd -8]  :: -2^3=-8
    :-  %exponentiation-negative-numerand-rd-exponent
        :-  :*  %arithmetic
              %ket
              [~.sd -2]
              rd-literal-2
              ==
            [~.rd .~4]  :: -2^.~2=.~4
  ==
  ==
::
::  @sd remainder (%) of literals, unqualified columns and scalar names
++  test-remainder-unqual-sd
  %:  run-scalar-tests
    ctes
    qual-lookup
    sd-unqual-map-meta
    sd-resolved-scalars
    sd-table-row
    :~
    :-  %remainder-literal-literal
        :-  :*  %arithmetic
              %cen
              [~.sd --5]
              sd-literal-2
              ==
            [~.sd --1]  :: --5 rem --2 = --1
    :-  %remainder-unqualified-col-literal
        :-  :*  %arithmetic
              %cen
              arithmetic-u-col-5
              sd-literal-2
              ==
            [~.sd --1]  :: --5 rem --2 = --1
    :-  %remainder-literal-unqualified-col
        :-  :*  %arithmetic
              %cen
              sd-literal-2
              arithmetic-u-col-4
              ==
            [~.sd --2]  :: --2 rem --4 = --2
    :-  %remainder-unqualified-col-unqualified-col
        :-  :*  %arithmetic
              %cen
              arithmetic-u-col-5
              arithmetic-u-col-4
              ==
            [~.sd --1]  :: --5 rem --4 = --1
  ==
  ==
::
::  @ud remainder (%) of literals, unqualified columns and scalar names
++  test-remainder-unqual-ud
  %:  run-scalar-tests
    ctes
    qual-lookup
    unqual-map-meta
    resolved-scalars
    table-row
    :~
    :-  %remainder-literal-literal
        :-  :*  %arithmetic
              %cen
              [~.ud 5]
              literal-value-2
              ==
            [~.ud 1]
    :-  %remainder-unqualified-col-literal
        :-  :*  %arithmetic
              %cen
              arithmetic-u-col-5
              literal-value-2
              ==
            [~.ud 1]
    :-  %remainder-literal-unqualified-col
        :-  :*  %arithmetic
              %cen
              literal-value-2
              arithmetic-u-col-4
              ==
            [~.ud 2]
    :-  %remainder-unqualified-col-unqualified-col
        :-  :*  %arithmetic
              %cen
              arithmetic-u-col-5
              arithmetic-u-col-4
              ==
            [~.ud 1]
  ==
  ==
::
::  arithmetic on a scalar referenced by name
++  test-embedded-by-name-arithmetic
  %:  run-scalar-tests
    ctes
    qual-lookup
    qual-map-meta
    resolved-scalars
    table-row
    :~
    ::  addition tests
    :-  %addition-embedded-scalar-literal
        :-  :*  %arithmetic
              %lus
              [%scalar-name %scalar1]
              literal-value-1
              ==
            [~.ud 4]
    :-  %addition-literal-embedded-scalar
        :-  :*  %arithmetic
              %lus
              literal-value-1
              [%scalar-name %scalar1]
              ==
            [~.ud 4]
    ::  subtraction tests
    :-  %subtraction-embedded-scalar-literal
        :-  :*  %arithmetic
              %hep
              [%scalar-name %scalar1]
              literal-value-1
              ==
            [~.ud 2]
    :-  %subtraction-literal-embedded-scalar
        :-  :*  %arithmetic
              %hep
              [~.ud 5]
              [%scalar-name %scalar1]
              ==
            [~.ud 2]
    ::  multiplication tests
    :-  %multiplication-embedded-scalar-literal
        :-  :*  %arithmetic
              %tar
              [%scalar-name %scalar1]
              literal-value-1
              ==
            [~.ud 3]
    :-  %multiplication-literal-embedded-scalar
        :-  :*  %arithmetic
              %tar
              literal-value-1
              [%scalar-name %scalar1]
              ==
            [~.ud 3]
    ::  division tests
    :-  %division-embedded-scalar-literal
        :-  :*  %arithmetic
              %fas
              [%scalar-name %scalar1]
              literal-value-1
              ==
            [~.ud 3]
    :-  %division-literal-embedded-scalar
        :-  :*  %arithmetic
              %fas
              literal-value-1
              [%scalar-name %scalar1]
              ==
            [~.ud 0]
    ::  exponentiation tests
    :-  %exponentiation-embedded-scalar-literal
        :-  :*  %arithmetic
              %ket
              [%scalar-name %scalar1]
              literal-value-2
              ==
            [~.ud 9]
    :-  %exponentiation-literal-embedded-scalar
        :-  :*  %arithmetic
              %ket
              literal-value-2
              [%scalar-name %scalar1]
              ==
            [~.ud 8]
  ==
  ==
::
::  arithmetic on an embedded IF scalar node
++  test-embedded-by-node-arithmetic
  %:  run-scalar-tests
    ctes
    qual-lookup
    qual-map-meta
    resolved-scalars
    table-row
    :~
    ::  addition tests
    :-  %addition-embedded-scalar-literal
        :-  :*  %arithmetic
              %lus
              :^  %if-then-else
                  if=[n=%eq [n=literal-1 ~ ~] [n=literal-1 ~ ~]]
                  :^  %qualified-column
                      :*  %qualified-table
                           ship=(some ~sampel-palnet)
                           database=%db2
                           namespace=%dba
                           name=%table1
                           alias=~
                           ==
                      %col3
                      ~
                  :^  %qualified-column
                      :*  %qualified-table
                           ship=(some ~sampel-palnet)
                           database=%db2
                           namespace=%dba
                           name=%table1
                           alias=~
                           ==
                      %col2
                      ~
              literal-value-1
              ==
            [~.ud 4]
    :-  %addition-literal-embedded-scalar
        :-  :*  %arithmetic
              %lus
              literal-value-1
              :^  %if-then-else
                  if=[n=%eq [n=literal-1 ~ ~] [n=literal-1 ~ ~]]
                  :^  %qualified-column
                      :*  %qualified-table
                           ship=(some ~sampel-palnet)
                           database=%db2
                           namespace=%dba
                           name=%table1
                           alias=~
                           ==
                      %col3
                      ~
                  :^  %qualified-column
                      :*  %qualified-table
                           ship=(some ~sampel-palnet)
                           database=%db2
                           namespace=%dba
                           name=%table1
                           alias=~
                           ==
                      %col2
                      ~
              ==
            [~.ud 4]
    ::  subtraction tests
    :-  %subtraction-embedded-scalar-literal
        :-  :*  %arithmetic
              %hep
              :^  %if-then-else
                  if=[n=%eq [n=literal-1 ~ ~] [n=literal-1 ~ ~]]
                  :^  %qualified-column
                      :*  %qualified-table
                           ship=(some ~sampel-palnet)
                           database=%db2
                           namespace=%dba
                           name=%table1
                           alias=~
                           ==
                      %col3
                      ~
                  :^  %qualified-column
                      :*  %qualified-table
                           ship=(some ~sampel-palnet)
                           database=%db2
                           namespace=%dba
                           name=%table1
                           alias=~
                           ==
                      %col2
                      ~
              literal-value-1
              ==
            [~.ud 2]
    :-  %subtraction-literal-embedded-scalar
        :-  :*  %arithmetic
              %hep
              [~.ud 5]
              :^  %if-then-else
                  if=[n=%eq [n=literal-1 ~ ~] [n=literal-1 ~ ~]]
                  :^  %qualified-column
                      :*  %qualified-table
                           ship=(some ~sampel-palnet)
                           database=%db2
                           namespace=%dba
                           name=%table1
                           alias=~
                           ==
                      %col3
                      ~
                  :^  %qualified-column
                      :*  %qualified-table
                           ship=(some ~sampel-palnet)
                           database=%db2
                           namespace=%dba
                           name=%table1
                           alias=~
                           ==
                      %col2
                      ~
              ==
            [~.ud 2]
    ::  multiplication tests
    :-  %multiplication-embedded-scalar-literal
        :-  :*  %arithmetic
              %tar
              :^  %if-then-else
                  if=[n=%eq [n=literal-1 ~ ~] [n=literal-1 ~ ~]]
                  :^  %qualified-column
                      :*  %qualified-table
                           ship=(some ~sampel-palnet)
                           database=%db2
                           namespace=%dba
                           name=%table1
                           alias=~
                           ==
                      %col3
                      ~
                  :^  %qualified-column
                      :*  %qualified-table
                           ship=(some ~sampel-palnet)
                           database=%db2
                           namespace=%dba
                           name=%table1
                           alias=~
                           ==
                      %col2
                      ~
              literal-value-1
              ==
            [~.ud 3]
    :-  %multiplication-literal-embedded-scalar
        :-  :*  %arithmetic
              %tar
              literal-value-1
              :^  %if-then-else
                  if=[n=%eq [n=literal-1 ~ ~] [n=literal-1 ~ ~]]
                  :^  %qualified-column
                      :*  %qualified-table
                           ship=(some ~sampel-palnet)
                           database=%db2
                           namespace=%dba
                           name=%table1
                           alias=~
                           ==
                      %col3
                      ~
                  :^  %qualified-column
                      :*  %qualified-table
                           ship=(some ~sampel-palnet)
                           database=%db2
                           namespace=%dba
                           name=%table1
                           alias=~
                           ==
                      %col2
                      ~
              ==
            [~.ud 3]
    ::  division tests
    :-  %division-embedded-scalar-literal
        :-  :*  %arithmetic
              %fas
              :^  %if-then-else
                  if=[n=%eq [n=literal-1 ~ ~] [n=literal-1 ~ ~]]
                  :^  %qualified-column
                      :*  %qualified-table
                           ship=(some ~sampel-palnet)
                           database=%db2
                           namespace=%dba
                           name=%table1
                           alias=~
                           ==
                      %col3
                      ~
                  :^  %qualified-column
                      :*  %qualified-table
                           ship=(some ~sampel-palnet)
                           database=%db2
                           namespace=%dba
                           name=%table1
                           alias=~
                           ==
                      %col2
                      ~
              literal-value-1
              ==
            [~.ud 3]
    :-  %division-literal-embedded-scalar
        :-  :*  %arithmetic
              %fas
              literal-value-1
              :^  %if-then-else
                  if=[n=%eq [n=literal-1 ~ ~] [n=literal-1 ~ ~]]
                  :^  %qualified-column
                      :*  %qualified-table
                           ship=(some ~sampel-palnet)
                           database=%db2
                           namespace=%dba
                           name=%table1
                           alias=~
                           ==
                      %col3
                      ~
                  :^  %qualified-column
                      :*  %qualified-table
                           ship=(some ~sampel-palnet)
                           database=%db2
                           namespace=%dba
                           name=%table1
                           alias=~
                           ==
                      %col2
                      ~
              ==
            [~.ud 0]
    ::  exponentiation tests
    :-  %exponentiation-embedded-scalar-literal
        :-  :*  %arithmetic
              %ket
              :^  %if-then-else
                  if=[n=%eq [n=literal-1 ~ ~] [n=literal-1 ~ ~]]
                  :^  %qualified-column
                      :*  %qualified-table
                           ship=(some ~sampel-palnet)
                           database=%db2
                           namespace=%dba
                           name=%table1
                           alias=~
                           ==
                      %col3
                      ~
                  :^  %qualified-column
                      :*  %qualified-table
                           ship=(some ~sampel-palnet)
                           database=%db2
                           namespace=%dba
                           name=%table1
                           alias=~
                           ==
                      %col2
                      ~
              literal-value-2
              ==
            [~.ud 9]
    :-  %exponentiation-literal-embedded-scalar
        :-  :*  %arithmetic
              %ket
              literal-value-2
              :^  %if-then-else
                  if=[n=%eq [n=literal-1 ~ ~] [n=literal-1 ~ ~]]
                  :^  %qualified-column
                      :*  %qualified-table
                           ship=(some ~sampel-palnet)
                           database=%db2
                           namespace=%dba
                           name=%table1
                           alias=~
                           ==
                      %col3
                      ~
                  :^  %qualified-column
                      :*  %qualified-table
                           ship=(some ~sampel-palnet)
                           database=%db2
                           namespace=%dba
                           name=%table1
                           alias=~
                           ==
                      %col2
                      ~
              ==
            [~.ud 8]
  ==
  ==
::
::  arithmetic on a CTE column value
++  test-embedded-by-cte-column-arithmetic
  %:  run-scalar-tests
    ctes
    qual-lookup
    qual-map-meta
    resolved-scalars
    table-row
    :~
    ::  addition tests
    :-  %addition-embedded-cte-column-literal
        :-  :*  %arithmetic
              %lus
              arithmetic-cte-value
              literal-value-1
              ==
            [~.ud 4]
    :-  %addition-literal-embedded-cte-column
        :-  :*  %arithmetic
              %lus
              literal-value-1
              arithmetic-cte-value
              ==
            [~.ud 4]
    ::  subtraction tests
    :-  %subtraction-embedded-cte-column-literal
        :-  :*  %arithmetic
              %hep
              arithmetic-cte-value
              literal-value-1
              ==
            [~.ud 2]
    :-  %subtraction-literal-embedded-cte-column
        :-  :*  %arithmetic
              %hep
              [~.ud 5]
              arithmetic-cte-value
              ==
            [~.ud 2]
    ::  multiplication tests
    :-  %multiplication-embedded-cte-column-literal
        :-  :*  %arithmetic
              %tar
              arithmetic-cte-value
              literal-value-1
              ==
            [~.ud 3]
    :-  %multiplication-literal-embedded-cte-column
        :-  :*  %arithmetic
              %tar
              literal-value-1
              arithmetic-cte-value
              ==
            [~.ud 3]
    ::  division tests
    :-  %division-embedded-cte-column-literal
        :-  :*  %arithmetic
              %fas
              arithmetic-cte-value
              literal-value-1
              ==
            [~.ud 3]
    :-  %division-literal-embedded-cte-column
        :-  :*  %arithmetic
              %fas
              literal-value-1
              arithmetic-cte-value
              ==
            [~.ud 0]
    ::  exponentiation tests
    :-  %exponentiation-embedded-cte-column-literal
        :-  :*  %arithmetic
              %ket
              arithmetic-cte-value
              literal-value-2
              ==
            [~.ud 9]
    :-  %exponentiation-literal-embedded-cte-column
        :-  :*  %arithmetic
              %ket
              literal-value-2
              arithmetic-cte-value
              ==
            [~.ud 8]
  ==
  ==
::
::  builtin scalar functions permitted as arithmetic operands
::
::  arithmetic on builtin function results
++  test-builtin-operands-arithmetic
  %:  run-scalar-tests
    ctes
    qual-lookup
    qual-map-meta
    resolved-scalars
    table-row
    :~
    :-  %abs-addition
        :-  [%arithmetic %lus [%abs [~.sd -5]] [~.sd --1]]
            [~.sd --6]
    :-  %ceiling-addition
        :-  [%arithmetic %lus [%ceiling [~.rd .~1.2]] [~.rd .~0]]
            [~.rd .~2]
    :-  %day-addition
        :-  [%arithmetic %lus [%day [~.da ~2023.6.20..10.30.45]] [~.ud 1]]
            [~.ud 21]
    :-  %degrees-addition
        :-  [%arithmetic %lus [%degrees [~.rd .~0]] [~.rd .~0]]
            [~.rd .~0]
    :-  %floor-sqrt-multiplication
        :-  [%arithmetic %tar [%floor [~.rd .~2.9]] [%sqrt [~.rd .~16]]]
            [~.rd .~8]
    :-  %hour-addition
        :-  [%arithmetic %lus [%hour [~.da ~2023.6.20..10.30.45]] [~.ud 1]]
            [~.ud 11]
    :-  %len-addition
        :-  [%arithmetic %lus [%len [~.t 'abc']] [~.ud 1]]
            [~.ud 4]
    :-  %log-addition
        :-  [%arithmetic %lus [%log [~.rd .~1] ~] [~.rd .~1]]
            [~.rd .~1]
    :-  %max-min-addition
        :-  [%arithmetic %lus [%max [~.ud 2] [~.ud 5]] [%min [~.ud 7] [~.ud 3]]]
            [~.ud 8]
    :-  %minute-addition
        :-  [%arithmetic %lus [%minute [~.da ~2023.6.20..10.30.45]] [~.ud 1]]
            [~.ud 31]
    :-  %month-addition
        :-  [%arithmetic %lus [%month [~.da ~2023.6.20..10.30.45]] [~.ud 1]]
            [~.ud 7]
    :-  %round-addition
        :-  [%arithmetic %lus [%round [~.ud 1.234] [~.sd -1]] [~.ud 1]]
            [~.ud 1.231]
    :-  %second-addition
        :-  [%arithmetic %lus [%second [~.da ~2023.6.20..10.30.45]] [~.ud 1]]
            [~.ud 46]
    :-  %sign-addition
        :-  [%arithmetic %lus [%sign [~.sd -5]] [~.sd --2]]
            [~.sd --1]
    :-  %sin-addition
        :-  [%arithmetic %lus [%sin [~.rd .~0]] [~.rd .~0]]
            [~.rd .~0]
    :-  %cos-multiplication
        :-  [%arithmetic %tar [%cos [~.rd .~0]] [~.rd .~1]]
            [~.rd .~1]
    :-  %tan-addition
        :-  [%arithmetic %lus [%tan [~.rd .~0]] [~.rd .~0]]
            [~.rd .~0]
    :-  %asin-addition
        :-  [%arithmetic %lus [%asin [~.rd .~0]] [~.rd .~0]]
            [~.rd .~0]
    :-  %acos-addition
        :-  [%arithmetic %lus [%acos [~.rd .~1]] [~.rd .~0]]
            [~.rd .~0]
    :-  %atan-addition
        :-  [%arithmetic %lus [%atan [~.rd .~0]] [~.rd .~0]]
            [~.rd .~0]
    :-  %atan2-addition
        :-  [%arithmetic %lus [%atan2 [~.rd .~0] [~.rd .~1]] [~.rd .~0]]
            [~.rd .~0]
    :-  %year-month-subtraction
        :-  :^  %arithmetic  %hep
                             [%year [~.da ~2023.6.20..10.30.45]]
                             [%month [~.da ~2023.6.20..10.30.45]]
            [~.ud 2.017]
    :-  %pi-multiplication
        :-  [%arithmetic %tar [%pi ~] [~.rd .~1]]
            [~.rd .~3.141592653589793]
    :-  %tau-multiplication
        :-  [%arithmetic %tar [%tau ~] [~.rd .~1]]
            [~.rd .~6.283185307179586]
    :-  %e-multiplication
        :-  [%arithmetic %tar [%e ~] [~.rd .~1]]
            [~.rd .~2.718281828459045]
    :-  %phi-multiplication
        :-  [%arithmetic %tar [%phi ~] [~.rd .~1]]
            [~.rd .~1.618033988749895]
  ==
  ==
::
::  parser-migrated arithmetic fail tests now belong at scalar preparation time
::
::  rejects arithmetic on a CONCAT result and a number
++  test-fail-arithmetic-00
  %+  expect-fail-message
    'number system conflict: ~.t %lus ~.ud'
    |.  %:  prepare-scalar
              ^-  scalar-function:ast
              :^  %arithmetic  %lus
                               [%concat ~[[~.t 'hello'] [~.t 'world']]]
                               [~.ud 1]
              ctes  qual-lookup  qual-map-meta
              *(map @tas resolved-scalar)
              (bowl [0 ~2026.4.21])
              eny:(bowl [0 ~2026.4.21])
              ==
::
::  rejects arithmetic on a LEFT result and a number
++  test-fail-arithmetic-01
  %+  expect-fail-message
    'number system conflict: ~.t %hep ~.ud'
    |.  %:  prepare-scalar
              ^-  scalar-function:ast
              [%arithmetic %hep [%left [~.t 'hello'] [~.ud 2]] [~.ud 5]]
              ctes  qual-lookup  qual-map-meta
              *(map @tas resolved-scalar)
              (bowl [0 ~2026.4.21])
              eny:(bowl [0 ~2026.4.21])
              ==
::
::  rejects arithmetic on a RIGHT result and a number
++  test-fail-arithmetic-02
  %+  expect-fail-message
    'number system conflict: ~.ud %tar ~.t'
    |.  %:  prepare-scalar
              ^-  scalar-function:ast
              [%arithmetic %tar [~.ud 10] [%right [~.t 'world'] [~.ud 3]]]
              ctes  qual-lookup  qual-map-meta
              *(map @tas resolved-scalar)
              (bowl [0 ~2026.4.21])
              eny:(bowl [0 ~2026.4.21])
              ==
::
::  rejects arithmetic on a SUBSTRING result and a number
++  test-fail-arithmetic-03
  %+  expect-fail-message
    'number system conflict: ~.t %fas ~.ud'
    |.  %:  prepare-scalar
              ^-  scalar-function:ast
              :^  %arithmetic  %fas
                               [%substring [~.t 'hello'] [~.ud 1] `[~.ud 3]]
                               [~.ud 2]
              ctes  qual-lookup  qual-map-meta
              *(map @tas resolved-scalar)
              (bowl [0 ~2026.4.21])
              eny:(bowl [0 ~2026.4.21])
              ==
::
::  rejects arithmetic on a TRIM result and a number
++  test-fail-arithmetic-04
  %+  expect-fail-message
    'number system conflict: ~.ud %ket ~.t'
    |.  %:  prepare-scalar
              ^-  scalar-function:ast
              [%arithmetic %ket [~.ud 2] [%trim [~.t '  hello  '] ~]]
              ctes  qual-lookup  qual-map-meta
              *(map @tas resolved-scalar)
              (bowl [0 ~2026.4.21])
              eny:(bowl [0 ~2026.4.21])
              ==
::
::  rejects arithmetic on a GETUTCDATE result and a number
++  test-fail-arithmetic-05
  %+  expect-fail-message
    'number system conflict: ~.getutcdate %lus ~.ud'
    |.  %:  prepare-scalar
              ^-  scalar-function:ast
              [%arithmetic %lus [%getutcdate ~] [~.ud 100]]
              ctes  qual-lookup  qual-map-meta
              *(map @tas resolved-scalar)
              (bowl [0 ~2026.4.21])
              eny:(bowl [0 ~2026.4.21])
              ==
::
::  rejects + of two @t function results
++  test-fail-arithmetic-06
  %+  expect-fail-message
    %-  crip  "~.t %lus ~.t : ~.t not a supported number system, ".
                "need ?(~.rh ~.rs ~.rd ~.rq ~.sb ~.sd ~.sv ~.sw ~.sx ".
                "~.ub ~.ud ~.uv ~.uw ~.ux)"
    |.  %:  prepare-scalar
              ^-  scalar-function:ast
              :^  %arithmetic  %lus
                               [%left [~.t 'abc'] [~.ud 1]]
                               [%right [~.t 'xyz'] [~.ud 1]]
              ctes  qual-lookup  qual-map-meta
              *(map @tas resolved-scalar)
              (bowl [0 ~2026.4.21])
              eny:(bowl [0 ~2026.4.21])
              ==
::
::  rejects nested arithmetic whose inner result is @t
++  test-fail-arithmetic-07
  %+  expect-fail-message
    'number system conflict: ~.ud %lus ~.t'
    |.  %:  prepare-scalar
              ^-  scalar-function:ast
              :^  %arithmetic  %tar
                               :^  %arithmetic  %lus
                                                [~.ud 5]
                                                [%concat ~[[~.t 'a'] [~.t 'b']]]
                               [~.ud 2]
              ctes  qual-lookup  qual-map-meta
              *(map @tas resolved-scalar)
              (bowl [0 ~2026.4.21])
              eny:(bowl [0 ~2026.4.21])
              ==
::
::  rejects arithmetic on a LOWER result and a number
++  test-fail-arithmetic-08
  %+  expect-fail-message
    'number system conflict: ~.t %lus ~.ud'
    |.  %:  prepare-scalar
              ^-  scalar-function:ast
              [%arithmetic %lus [%lower [~.t 'hello']] [~.ud 1]]
              ctes  qual-lookup  qual-map-meta
              *(map @tas resolved-scalar)
              (bowl [0 ~2026.4.21])
              eny:(bowl [0 ~2026.4.21])
              ==
::
::  rejects arithmetic on a UPPER result and a number
++  test-fail-arithmetic-09
  %+  expect-fail-message
    'number system conflict: ~.t %lus ~.ud'
    |.  %:  prepare-scalar
              ^-  scalar-function:ast
              [%arithmetic %lus [%upper [~.t 'hello']] [~.ud 1]]
              ctes  qual-lookup  qual-map-meta
              *(map @tas resolved-scalar)
              (bowl [0 ~2026.4.21])
              eny:(bowl [0 ~2026.4.21])
              ==
::
::  rejects arithmetic on a REVERSE result and a number
++  test-fail-arithmetic-10
  %+  expect-fail-message
    'number system conflict: ~.t %lus ~.ud'
    |.  %:  prepare-scalar
              ^-  scalar-function:ast
              [%arithmetic %lus [%reverse [~.t 'hello']] [~.ud 1]]
              ctes  qual-lookup  qual-map-meta
              *(map @tas resolved-scalar)
              (bowl [0 ~2026.4.21])
              eny:(bowl [0 ~2026.4.21])
              ==
::
::  rejects arithmetic on a LTRIM result and a number
++  test-fail-arithmetic-11
  %+  expect-fail-message
    'number system conflict: ~.t %lus ~.ud'
    |.  %:  prepare-scalar
              ^-  scalar-function:ast
              [%arithmetic %lus [%ltrim [~.t 'hello'] ~] [~.ud 1]]
              ctes  qual-lookup  qual-map-meta
              *(map @tas resolved-scalar)
              (bowl [0 ~2026.4.21])
              eny:(bowl [0 ~2026.4.21])
              ==
::
::  rejects arithmetic on a RTRIM result and a number
++  test-fail-arithmetic-12
  %+  expect-fail-message
    'number system conflict: ~.t %lus ~.ud'
    |.  %:  prepare-scalar
              ^-  scalar-function:ast
              [%arithmetic %lus [%rtrim [~.t 'hello'] ~] [~.ud 1]]
              ctes  qual-lookup  qual-map-meta
              *(map @tas resolved-scalar)
              (bowl [0 ~2026.4.21])
              eny:(bowl [0 ~2026.4.21])
              ==
::
::  rejects arithmetic on a REPLACE result and a number
++  test-fail-arithmetic-13
  %+  expect-fail-message
    'number system conflict: ~.t %lus ~.ud'
    |.  %:  prepare-scalar
              ^-  scalar-function:ast
              :^  %arithmetic  %lus
                               [%replace [~.t 'hello'] [~.t 'll'] [~.t 'LL']]
                               [~.ud 1]
              ctes  qual-lookup  qual-map-meta
              *(map @tas resolved-scalar)
              (bowl [0 ~2026.4.21])
              eny:(bowl [0 ~2026.4.21])
              ==
::
::  rejects arithmetic on a REPLICATE result and a number
++  test-fail-arithmetic-14
  %+  expect-fail-message
    'number system conflict: ~.t %lus ~.ud'
    |.  %:  prepare-scalar
              ^-  scalar-function:ast
              [%arithmetic %lus [%replicate [~.t 'hello'] [~.ud 3]] [~.ud 1]]
              ctes  qual-lookup  qual-map-meta
              *(map @tas resolved-scalar)
              (bowl [0 ~2026.4.21])
              eny:(bowl [0 ~2026.4.21])
              ==
::
::  rejects arithmetic on a QUOTESTRING result and a number
++  test-fail-arithmetic-15
  %+  expect-fail-message
    'number system conflict: ~.t %lus ~.ud'
    |.  %:  prepare-scalar
              ^-  scalar-function:ast
              [%arithmetic %lus [%quotestring [~.t 'hello'] ~] [~.ud 1]]
              ctes  qual-lookup  qual-map-meta
              *(map @tas resolved-scalar)
              (bowl [0 ~2026.4.21])
              eny:(bowl [0 ~2026.4.21])
              ==
::
::  rejects arithmetic on a STRING result and a number
++  test-fail-arithmetic-16
  %+  expect-fail-message
    'number system conflict: ~.t %lus ~.ud'
    |.  %:  prepare-scalar
              ^-  scalar-function:ast
              [%arithmetic %lus [%string [~.ud 3]] [~.ud 1]]
              ctes  qual-lookup  qual-map-meta
              *(map @tas resolved-scalar)
              (bowl [0 ~2026.4.21])
              eny:(bowl [0 ~2026.4.21])
              ==
::
::  rejects arithmetic on a STRING-CONCAT result and a number
++  test-fail-arithmetic-17
  %+  expect-fail-message
    'number system conflict: ~.t %lus ~.ud'
    |.  %:  prepare-scalar
              ^-  scalar-function:ast
              :^  %arithmetic  %lus
                               [%string-concat ~[[~.t 'a'] [~.t 'b']] [~.t ' ']]
                               [~.ud 1]
              ctes  qual-lookup  qual-map-meta
              *(map @tas resolved-scalar)
              (bowl [0 ~2026.4.21])
              eny:(bowl [0 ~2026.4.21])
              ==
::
::  rejects arithmetic on a STUFF result and a number
++  test-fail-arithmetic-18
  %+  expect-fail-message
    'number system conflict: ~.t %lus ~.ud'
    |.  %:  prepare-scalar
              ^-  scalar-function:ast
              :^  %arithmetic  %lus
                               :*  %stuff
                                 [~.t 'hello']
                                 [~.ud 2]
                                 [~.ud 3]
                                 [~.t 'xx']
                               ==
                               [~.ud 1]
              ctes  qual-lookup  qual-map-meta
              *(map @tas resolved-scalar)
              (bowl [0 ~2026.4.21])
              eny:(bowl [0 ~2026.4.21])
              ==
::
::  rejects + of an @rd and an @t literal
++  test-fail-arithmetic-ns-conflict
  %+  expect-fail-message
    'number system conflict: ~.rd %lus ~.t'
    |.  %:  prepare-scalar
              ^-  scalar-function:ast
              [%arithmetic %lus [~.rd .~1] [~.t 'a']]
              ctes  qual-lookup  qual-map-meta
              *(map @tas resolved-scalar)
              (bowl [0 ~2026.4.21])
              eny:(bowl [0 ~2026.4.21])
              ==
::
::  rejects + of two @t literals
++  test-fail-arithmetic-unsupported-ns
  %+  expect-fail-message
    %-  crip  "~.t %lus ~.t : ~.t not a supported number system, ".
                "need ?(~.rh ~.rs ~.rd ~.rq ~.sb ~.sd ~.sv ~.sw ~.sx ".
                "~.ub ~.ud ~.uv ~.uw ~.ux)"
    |.  %:  prepare-scalar
              ^-  scalar-function:ast
              [%arithmetic %lus [~.t 'foo'] [~.t 'bar']]
              ctes  qual-lookup  qual-map-meta
              *(map @tas resolved-scalar)
              (bowl [0 ~2026.4.21])
              eny:(bowl [0 ~2026.4.21])
              ==
::
::  x ^ -y is 1 / x ^ y
++  test-arithmetic-neg-exp-prepare
  %+  expect-eq
    !>  `dime`[~.rd .~0.5]
    !>  =<  +
        %:  prepare-scalar
              ^-  scalar-function:ast
              [%arithmetic %ket [~.rd .~2] [~.sd -1]]
              ctes  qual-lookup  rd-qual-map-meta
              *(map @tas resolved-scalar)
              (bowl [0 ~2026.4.21])
              eny:(bowl [0 ~2026.4.21])
              ==
::
::  a negative @sd exponent gives an @rd result
++  test-arithmetic-neg-exp-runtime
  =/  fn
    %:  prepare-scalar
          ^-  scalar-function:ast
          [%arithmetic %ket arithmetic-q-col-2 [~.sd -1]]
          ctes  qual-lookup  rd-qual-map-meta
          rd-resolved-scalars
          (bowl [0 ~2026.4.21])
          eny:(bowl [0 ~2026.4.21])
          ==
  %+  expect-eq
    !>  `dime`[~.rd .~0.5]
    !>  (apply-scalar rd-table-row +.fn)
::
::  0 ^ -1 fails as division by zero
++  test-fail-arithmetic-neg-exp-runtime
  =/  fn
    %:  prepare-scalar
          ^-  scalar-function:ast
          [%arithmetic %ket arithmetic-q-col-0 [~.sd -1]]
          ctes  qual-lookup  rd-qual-map-meta
          rd-resolved-scalars
          (bowl [0 ~2026.4.21])
          eny:(bowl [0 ~2026.4.21])
          ==
  ::  0 ^ -1 is 1 / 0
  %+  expect-fail-message
    'division by zero'
    |.  (apply-scalar rd-table-row +.fn)
::
::  rejects % of @rd literals when prepared
++  test-fail-arithmetic-remainder-rd-prepare
  %+  expect-fail-message
    'remainder not implemented for @rd'
    |.  %:  prepare-scalar
              ^-  scalar-function:ast
              [%arithmetic %cen [~.rd .~1] [~.rd .~2]]
              ctes  qual-lookup  rd-qual-map-meta
              *(map @tas resolved-scalar)
              (bowl [0 ~2026.4.21])
              eny:(bowl [0 ~2026.4.21])
              ==
::
::  rejects % of @rd columns when applied
++  test-fail-arithmetic-remainder-rd-runtime
  =/  fn
    %:  prepare-scalar
          ^-  scalar-function:ast
          [%arithmetic %cen arithmetic-q-col-1 arithmetic-q-col-2]
          ctes  qual-lookup  rd-qual-map-meta
          rd-resolved-scalars
          (bowl [0 ~2026.4.21])
          eny:(bowl [0 ~2026.4.21])
          ==
  %+  expect-fail-message
    'remainder not implemented for @rd'
    |.  (apply-scalar rd-table-row +.fn)
::
::  rejects @ud division by a zero literal
++  test-fail-arithmetic-div-zero-ud-literal
  %+  expect-fail-message
    'division by zero'
    |.  %:  prepare-scalar
              ^-  scalar-function:ast
              [%arithmetic %fas [~.ud 1] [~.ud 0]]
              ctes  qual-lookup  qual-map-meta
              *(map @tas resolved-scalar)
              (bowl [0 ~2026.4.21])
              eny:(bowl [0 ~2026.4.21])
              ==
::
::  rejects @rd division by a zero literal
++  test-fail-arithmetic-div-zero-rd-literal
  %+  expect-fail-message
    'division by zero'
    |.  %:  prepare-scalar
              ^-  scalar-function:ast
              [%arithmetic %fas [~.rd .~1] [~.rd .~0]]
              ctes  qual-lookup  rd-qual-map-meta
              *(map @tas resolved-scalar)
              (bowl [0 ~2026.4.21])
              eny:(bowl [0 ~2026.4.21])
              ==
::
::  rejects @sd division by a zero literal
++  test-fail-arithmetic-div-zero-sd-literal
  %+  expect-fail-message
    'division by zero'
    |.  %:  prepare-scalar
              ^-  scalar-function:ast
              [%arithmetic %fas [~.sd --1] [~.sd --0]]
              ctes  qual-lookup  sd-qual-map-meta
              *(map @tas resolved-scalar)
              (bowl [0 ~2026.4.21])
              eny:(bowl [0 ~2026.4.21])
              ==
::
::  rejects @ud division by a zero column
++  test-fail-arithmetic-div-zero-ud-column
  =/  fn
    %:  prepare-scalar
          ^-  scalar-function:ast
          [%arithmetic %fas arithmetic-q-col-1 arithmetic-q-col-0]
          ctes  qual-lookup  qual-map-meta
          resolved-scalars
          (bowl [0 ~2026.4.21])
          eny:(bowl [0 ~2026.4.21])
          ==
  %+  expect-fail-message
    'division by zero'
    |.  (apply-scalar table-row +.fn)
::
::  rejects @rd division by a zero column
++  test-fail-arithmetic-div-zero-rd-column
  =/  fn
    %:  prepare-scalar
          ^-  scalar-function:ast
          [%arithmetic %fas arithmetic-q-col-1 arithmetic-q-col-0]
          ctes  qual-lookup  rd-qual-map-meta
          rd-resolved-scalars
          (bowl [0 ~2026.4.21])
          eny:(bowl [0 ~2026.4.21])
          ==
  %+  expect-fail-message
    'division by zero'
    |.  (apply-scalar rd-table-row +.fn)
::
::  rejects @sd division by a zero column
++  test-fail-arithmetic-div-zero-sd-column
  =/  fn
    %:  prepare-scalar
          ^-  scalar-function:ast
          [%arithmetic %fas arithmetic-u-col-4 arithmetic-u-col-7]
          ctes  qual-lookup  sd-unqual-map-meta
          sd-resolved-scalars
          (bowl [0 ~2026.4.21])
          eny:(bowl [0 ~2026.4.21])
          ==
  %+  expect-fail-message
    'division by zero'
    |.  (apply-scalar sd-table-row +.fn)
::
::  rejects @ud literal subtraction below zero
++  test-fail-arithmetic-sub-underflow-literal
  %+  expect-fail-message
    'subtraction underflow'
    |.  %:  prepare-scalar
              ^-  scalar-function:ast
              [%arithmetic %hep [~.ud 1] [~.ud 2]]
              ctes  qual-lookup  qual-map-meta
              *(map @tas resolved-scalar)
              (bowl [0 ~2026.4.21])
              eny:(bowl [0 ~2026.4.21])
              ==
::
::  rejects @ud column subtraction below zero
++  test-fail-arithmetic-sub-underflow-column
  =/  fn
    %:  prepare-scalar
          ^-  scalar-function:ast
          [%arithmetic %hep arithmetic-q-col-1 arithmetic-q-col-2]
          ctes  qual-lookup  qual-map-meta
          resolved-scalars
          (bowl [0 ~2026.4.21])
          eny:(bowl [0 ~2026.4.21])
          ==
  %+  expect-fail-message
    'subtraction underflow'
    |.  (apply-scalar table-row +.fn)
--
