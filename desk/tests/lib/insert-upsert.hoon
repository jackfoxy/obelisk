::  Demonstrate unit testing queries on a Gall agent with %obelisk.
::
/+  *test-helpers
|%
::
++  expected-2-rows
        :~
          :-  %vector
              :~  [%col1 [~.t 'cord']]
                  [%col2 [~.p ~nomryg-nilref]]
                  [%col3 [~.ud 20]]
                  ==
          :-  %vector
              :~  [%col1 [~.t 'Default']]
                  [%col2 [~.p ~zod]]
                  [%col3 [~.ud 0]]
                  ==
          ==
::
::  INSERT
::
::  insert rows to table
::
::  insert rows to table
++  test-insert-01
  =|  run=@ud
  %-  exec-1-2
  :*  run
      [~2012.4.30 %sys "CREATE DATABASE db1"]
      ::
      :+  ~2012.5.1
          %db1
          "CREATE TABLE db1..my-table ".
          "(col1 @t, col2 @p, col3 @ud) ".
          "PRIMARY KEY (col1)"
      ::
      :+  ~2012.5.3
          %db1
          "INSERT INTO db1..my-table (col1, col2, col3)  ".
          "VALUES ('cord',~nomryg-nilref,20) ('Default',Default, 0)"
      ::
      [~2012.5.4 %db1 "FROM my-table SELECT *"]
      ::
      :-  %results
          :~  [%action 'INSERT INTO db1.dbo.my-table']
              [%server-time ~2012.5.3]
              [%schema-time ~2012.5.1]
              [%data-time ~2012.5.1]
              [%message 'inserted:']
              [%vector-count 2]
              [%message 'table data:']
              [%vector-count 2]
              ==
      ::
      :-  %results
          :~  [%action 'SELECT']
              [%result-set expected-2-rows]
              [%server-time ~2012.5.4]
              [%relation-name 'db1.dbo.my-table']
              [%schema-time ~2012.5.1]
              [%data-time ~2012.5.3]
              [%vector-count 2]
              ==
      ==
::
::  insert rows to table, cols not in cannonical order
++  test-insert-02
  =|  run=@ud
  %-  exec-1-2
  :*  run
      [~2012.4.30 %sys "CREATE DATABASE db1"]
      ::
      :+  ~2012.5.1
          %db1
          "CREATE TABLE db1..my-table ".
          "(col1 @t, col2 @p, col3 @ud) ".
          "PRIMARY KEY (col1)"
      ::
      :+  ~2012.5.3
          %db1
          "INSERT INTO db1..my-table (col1, col3, col2)  ".
          "VALUES ('cord',20,~nomryg-nilref) ('Default', 0,Default)"
      ::
      [~2012.5.4 %db1 "FROM my-table SELECT *"]
      ::
      :-  %results
          :~  [%action 'INSERT INTO db1.dbo.my-table']
              [%server-time ~2012.5.3]
              [%schema-time ~2012.5.1]
              [%data-time ~2012.5.1]
              [%message 'inserted:']
              [%vector-count 2]
              [%message 'table data:']
              [%vector-count 2]
              ==
      ::
      :-  %results
          :~  [%action 'SELECT']
              [%result-set expected-2-rows]
              [%server-time ~2012.5.4]
              [%relation-name 'db1.dbo.my-table']
              [%schema-time ~2012.5.1]
              [%data-time ~2012.5.3]
              [%vector-count 2]
              ==
      ==
::
::  insert rows to table, cols in inverse cannonical order
++  test-insert-03
  =|  run=@ud
  %-  exec-1-2
  :*  run
      [~2012.4.30 %sys "CREATE DATABASE db1"]
      ::
      :+  ~2012.5.1
          %db1
          "CREATE TABLE db1..my-table ".
          "(col1 @t, col2 @p, col3 @ud) ".
          "PRIMARY KEY (col1)"
      ::
      :+  ~2012.5.3
          %db1
          "INSERT INTO db1..my-table (col3, col2, col1)  ".
          "VALUES (20,~nomryg-nilref,'cord') (0,Default,'Default')"
      ::
      [~2012.5.4 %db1 "FROM my-table SELECT *"]
      ::
      :-  %results
          :~  [%action 'INSERT INTO db1.dbo.my-table']
              [%server-time ~2012.5.3]
              [%schema-time ~2012.5.1]
              [%data-time ~2012.5.1]
              [%message 'inserted:']
              [%vector-count 2]
              [%message 'table data:']
              [%vector-count 2]
              ==
      ::
      :-  %results
          :~  [%action 'SELECT']
              [%result-set expected-2-rows]
              [%server-time ~2012.5.4]
              [%relation-name 'db1.dbo.my-table']
              [%schema-time ~2012.5.1]
              [%data-time ~2012.5.3]
              [%vector-count 2]
              ==
      ==
::
::  insert rows to table, canonical order, columns not specified
++  test-insert-04
  =|  run=@ud
  %-  exec-1-2
  :*  run
      [~2012.4.30 %sys "CREATE DATABASE db1"]
      ::
      :+  ~2012.5.1
          %db1
          "CREATE TABLE db1..my-table ".
          "(col1 @t, col2 @p, col3 @ud) ".
          "PRIMARY KEY (col1)"
      ::
      :+  ~2012.5.3
          %db1
          "INSERT INTO db1..my-table ".
          "VALUES ('cord',~nomryg-nilref,20) ('Default',Default, 0)"
      ::
      [~2012.5.4 %db1 "FROM my-table SELECT *"]
      ::
      :-  %results
          :~  [%action 'INSERT INTO db1.dbo.my-table']
              [%server-time ~2012.5.3]
              [%schema-time ~2012.5.1]
              [%data-time ~2012.5.1]
              [%message 'inserted:']
              [%vector-count 2]
              [%message 'table data:']
              [%vector-count 2]
              ==
      ::
      :-  %results
          :~  [%action 'SELECT']
              [%result-set expected-2-rows]
              [%server-time ~2012.5.4]
              [%relation-name 'db1.dbo.my-table']
              [%schema-time ~2012.5.1]
              [%data-time ~2012.5.3]
              [%vector-count 2]
              ==
      ==
::
::  insert rows to table, table already populated
++  test-insert-05
  =|  run=@ud
  %-  exec-2-2
  :*  run
      [~2012.4.30 %sys "CREATE DATABASE db1"]
      ::
      :+  ~2012.5.1
          %db1
          "CREATE TABLE db1..my-table ".
          "(col1 @t, col2 @p, col3 @ud) ".
          "PRIMARY KEY (col1)"
      ::
      :+  ~2012.5.3
          %db1
          "INSERT INTO db1..my-table ".
          "VALUES ('cord',~nomryg-nilref,20) ('Default',Default, 0)"
      ::
      :+  ~2012.5.4
          %db1
          "INSERT INTO db1..my-table ".
          "VALUES ('cord-2',~sampel-palnet,40) ('Default-2',Default, 0)"
      ::
      [~2012.5.5 %db1 "FROM my-table SELECT *"]
      ::
      :-  %results
          :~  [%action 'INSERT INTO db1.dbo.my-table']
              [%server-time ~2012.5.4]
              [%schema-time ~2012.5.1]
              [%data-time ~2012.5.3]
              [%message 'inserted:']
              [%vector-count 2]
              [%message 'table data:']
              [%vector-count 4]
              ==
      ::
      :-  %results
          :~  [%action 'SELECT']
              :-  %result-set
                  :~  :-  %vector
                          :~  [%col1 [~.t 'cord']]
                              [%col2 [~.p ~nomryg-nilref]]
                              [%col3 [~.ud 20]]
                              ==
                      :-  %vector
                          :~  [%col1 [~.t 'cord-2']]
                              [%col2 [~.p ~sampel-palnet]]
                              [%col3 [~.ud 40]]
                              ==
                      :-  %vector
                          :~  [%col1 [~.t 'Default']]
                              [%col2 [~.p ~zod]]
                              [%col3 [~.ud 0]]
                              ==
                      :-  %vector
                          :~  [%col1 [~.t 'Default-2']]
                              [%col2 [~.p ~zod]]
                              [%col3 [~.ud 0]]
                              ==
                      ==
              [%server-time ~2012.5.5]
              [%relation-name 'db1.dbo.my-table']
              [%schema-time ~2012.5.1]
              [%data-time ~2012.5.4]
              [%vector-count 4]
              ==
      ==
::
::  insert rows to table, not default DB
++  test-insert-06
  =|  run=@ud
  %-  exec-2-2
  :*  run
      [~2012.4.29 %sys "CREATE DATABASE db1"]
      ::
      [~2012.4.30 %sys "CREATE DATABASE db2"]
      ::
      :+  ~2012.5.1
          %db2
          "CREATE TABLE db2..my-table ".
          "(col1 @t, col2 @p, col3 @ud) ".
          "PRIMARY KEY (col1)"
      ::
      :+  ~2012.5.3
          %db1
          "INSERT INTO db2..my-table (col1, col2, col3)  ".
          "VALUES ('cord',~nomryg-nilref,20) ('Default',Default, 0)"
      ::
      [~2012.5.4 %db2 "FROM my-table SELECT *"]
      ::
      :-  %results
          :~  [%action 'INSERT INTO db2.dbo.my-table']
              [%server-time ~2012.5.3]
              [%schema-time ~2012.5.1]
              [%data-time ~2012.5.1]
              [%message 'inserted:']
              [%vector-count 2]
              [%message 'table data:']
              [%vector-count 2]
              ==
      ::
      :-  %results
          :~  [%action 'SELECT']
              [%result-set expected-2-rows]
              [%server-time ~2012.5.4]
              [%relation-name 'db2.dbo.my-table']
              [%schema-time ~2012.5.1]
              [%data-time ~2012.5.3]
              [%vector-count 2]
              ==
      ==
::
::  insert followed by insert in same script, same time
++  test-insert-07
  =|  run=@ud
  %-  exec-1-l
  :*  run
      [~2000.1.1 %sys "CREATE DATABASE db1 AS OF ~2000.1.1"]
      ::
      :+  ~2000.1.2
          %db1
          "CREATE TABLE db1..my-table (col1 @t) PRIMARY KEY (col1)"
      ::
      :+  ~2000.1.3
          %db1
          "INSERT INTO db1..my-table (col1) VALUES ('cord'); ".
          "INSERT INTO db1..my-table VALUES ('cord2') "
      ::
      :~  :-  %results
              :~  [%action 'INSERT INTO db1.dbo.my-table']
                  [%server-time ~2000.1.3]
                  [%schema-time ~2000.1.2]
                  [%data-time ~2000.1.2]
                  [%message 'inserted:']
                  [%vector-count 1]
                  [%message 'table data:']
                  [%vector-count 1]
                  ==
          :-  %results
              :~  [%action 'INSERT INTO db1.dbo.my-table']
                  [%server-time ~2000.1.3]
                  [%schema-time ~2000.1.2]
                  [%data-time ~2000.1.3]
                  [%message 'inserted:']
                  [%vector-count 1]
                  [%message 'table data:']
                  [%vector-count 2]
                  ==
          ==
      ==
::
::  insert followed by insert in same script, next time
++  test-insert-08
  =|  run=@ud
  %-  exec-1-ll
  :*  run
      [~2000.1.1 %sys "CREATE DATABASE db1 AS OF ~2000.1.1"]
      ::
      :+  ~2000.1.2
          %db1
          "CREATE TABLE db1..my-table (col1 @t) PRIMARY KEY (col1)"
      ::
      :+  ~2000.1.3
          %db1
          "INSERT INTO db1..my-table (col1) VALUES ('cord'); ".
          "INSERT INTO db1..my-table AS OF ~2000.1.2..12.12.12 ".
          "VALUES ('cord2') "
      ::
      :+  ~2000.1.4
          %db1
          "FROM my-table AS OF ~2000.1.3 SELECT *; ".
          "FROM my-table SELECT *"
      ::
      :~  :-  %results
              :~  [%action 'INSERT INTO db1.dbo.my-table']
                  [%server-time ~2000.1.3]
                  [%schema-time ~2000.1.2]
                  [%data-time ~2000.1.2]
                  [%message 'inserted:']
                  [%vector-count 1]
                  [%message 'table data:']
                  [%vector-count 1]
                  ==
          :-  %results
              :~  [%action 'INSERT INTO db1.dbo.my-table']
                  [%server-time ~2000.1.3]
                  [%schema-time ~2000.1.2]
                  [%data-time ~2000.1.2]
                  [%message 'inserted:']
                  [%vector-count 1]
                  [%message 'table data:']
                  [%vector-count 1]
                  ==
          ==
      ::
      :~  :-  %results
              :~  [%action 'SELECT']
                  :-  %result-set
                      :~  :-  %vector
                              :~  [%col1 [~.t 'cord2']]
                                  ==
                          ==
                  [%server-time ~2000.1.4]
                  [%relation-name 'db1.dbo.my-table']
                  [%schema-time ~2000.1.2]
                  [%data-time ~2000.1.3]
                  [%vector-count 1]
                  ==
          :-  %results
              :~  [%action 'SELECT']
                  :-  %result-set
                      :~  :-  %vector
                              :~  [%col1 [~.t 'cord2']]
                                  ==
                          ==
                  [%server-time ~2000.1.4]
                  [%relation-name 'db1.dbo.my-table']
                  [%schema-time ~2000.1.2]
                  [%data-time ~2000.1.3]
                  [%vector-count 1]
                  ==
          ==
      ==
::
::  truncate followed by insert in same script, same time
++  test-insert-09
  =|  run=@ud
  %-  exec-1-ll
  :*  run
      [~2000.1.1 %sys "CREATE DATABASE db1 AS OF ~2000.1.1"]
      ::
      :+  ~2000.1.2
          %db1
          "CREATE TABLE db1..my-table (col1 @t) PRIMARY KEY (col1)"
      ::
      :+  ~2000.1.3
          %db1
          "INSERT INTO db1..my-table (col1) VALUES ('cord'); "
      ::
      :+  ~2000.1.4
          %db1
          "TRUNCATE TABLE my-table;  ".
          "INSERT INTO db1..my-table VALUES ('cord2') ('cord3') "
      ::
      :~  :-  %results
              :~  [%action 'INSERT INTO db1.dbo.my-table']
                  [%server-time ~2000.1.3]
                  [%schema-time ~2000.1.2]
                  [%data-time ~2000.1.2]
                  [%message 'inserted:']
                  [%vector-count 1]
                  [%message 'table data:']
                  [%vector-count 1]
                  ==
          ==
      ::
      :~  :-  %results
              :~  [%action 'TRUNCATE TABLE db1.dbo.my-table']
                  [%server-time date=~2000.1.4]
                  [%data-time date=~2000.1.4]
                  [%vector-count count=1]
                  ==
          :-  %results
              :~  [%action 'INSERT INTO db1.dbo.my-table']
                  [%server-time ~2000.1.4]
                  [%schema-time ~2000.1.2]
                  [%data-time ~2000.1.4]
                  [%message 'inserted:']
                  [%vector-count 2]
                  [%message 'table data:']
                  [%vector-count 2]
                  ==
          ==
      ==
::
::  truncate followed by insert in different script
++  test-insert-10
  =|  run=@ud
  %-  exec-3-1
  :*  run
      [~2000.1.1 %sys "CREATE DATABASE db1 AS OF ~2000.1.1"]
      ::
      :+  ~2000.1.2
          %db1
          "CREATE TABLE db1..my-table ".
          "(col1 @t, col2 @da) PRIMARY KEY (col1) ;"
      ::
      :+  ~2000.1.3
          %db1
          "INSERT INTO db1..my-table (col1, col2) ".
          "VALUES".
          "  ('today', ~2024.9.26)".
          "  ('tomorrow', ~2024.9.27)".
          "  ('next day', ~2024.9.28); "
      ::
      :+  ~2000.1.4..15.01.01
          %db1
          "TRUNCATE TABLE my-table;  "
      ::
      :+  ~2000.1.4..15.01.02
          %db1
          "INSERT INTO db1..my-table ".
          "VALUES".
          "  ('today', ~2024.9.26)".
          "  ('tomorrow', ~2024.9.27)"
      ::
      :-  %results
          :~  [%action 'INSERT INTO db1.dbo.my-table']
              [%server-time ~2000.1.4..15.01.02]
              [%schema-time ~2000.1.2]
              [%data-time ~2000.1.4..15.01.01]
              [%message 'inserted:']
              [%vector-count 2]
              [%message 'table data:']
              [%vector-count 2]
              ==
      ==
::
::  truncate followed by insert in same script, different time
++  test-insert-11
  =|  run=@ud
  %-  exec-2-ls
  :*  run
      [~2000.1.1 %sys "CREATE DATABASE db1 AS OF ~2000.1.1"]
      ::
      :+  ~2000.1.2
          %db1
          "CREATE TABLE db1..my-table (col1 @t) PRIMARY KEY (col1)"
      ::
      :+  ~2000.1.3
          %db1
          "INSERT INTO db1..my-table (col1) VALUES ('cord'); "
      ::
      :+  ~2000.1.4
          %db1
          "TRUNCATE TABLE my-table;  ".
          "INSERT INTO db1..my-table AS OF ~2000.1.3 ".
          "VALUES ('cord2') ('cord3') "
      ::
      [~2000.1.5 %db1 "FROM my-table SELECT *"]
      ::
      %-  limo
      :~  :-  %results
              :~  [%action 'TRUNCATE TABLE db1.dbo.my-table']
                  [%server-time date=~2000.1.4]
                  [%data-time date=~2000.1.4]
                  [%vector-count count=1]
                  ==
          :-  %results
              :~  [%action 'INSERT INTO db1.dbo.my-table']
                  [%server-time ~2000.1.4]
                  [%schema-time ~2000.1.2]
                  [%data-time ~2000.1.3]
                  [%message 'inserted:']
                  [%vector-count 2]
                  [%message 'table data:']
                  [%vector-count 3]
                  ==
          ==
      ::
      :-  %results
          :~  [%action 'SELECT']
              :-  %result-set
                  :~  :-  %vector
                          :~  [%col1 [~.t 'cord']]
                              ==
                      :-  %vector
                          :~  [%col1 [~.t 'cord2']]
                              ==
                      :-  %vector
                          :~  [%col1 [~.t 'cord3']]
                              ==
                      ==
              [%server-time ~2000.1.5]
              [%relation-name 'db1.dbo.my-table']
              [%schema-time ~2000.1.2]
              [%data-time ~2000.1.4]
              [%vector-count 3]
              ==
      ==
::
::  create db, create tbl, 2X insert with AS OF
++  test-insert-12
  =|  run=@ud
  %-  exec-0-l
  :*  run
      :+  ~2005.2.2
          %db1
          "CREATE DATABASE db2 AS OF ~2000.1.1;".
          "CREATE TABLE db2..my-table-1 (col1 @t, col2 @da) ".
          "       PRIMARY KEY (col1) AS OF ~2000.1.1; ".
          "INSERT INTO db2..my-table-1  AS OF ~2000.1.1".
          "  (col1, col2) ".
          "VALUES".
          "  ('today', ~2000.1.1)".
          "  ('tomorrow', ~2000.1.2)".
          "  ('next day', ~2000.1.3);".
          "INSERT INTO db2..my-table-1 ".
          "  (col1, col2) ".
          "VALUES".
          "  ('next-today', ~2000.1.1)".
          "  ('next-tomorrow', ~2000.1.2)".
          "  ('next-next day', ~2000.1.3);"
      ::
      :~  :-  %results
              :~  [%message 'created database %db2']
                  [%server-time ~2005.2.2]
                  [%schema-time ~2000.1.1]
                  ==
          :-  %results
              :~  [%action 'CREATE TABLE %my-table-1']
                  [%server-time ~2005.2.2]
                  [%schema-time ~2000.1.1]
                  ==
          :-  %results
              :~  [%action 'INSERT INTO db2.dbo.my-table-1']
                  [%server-time ~2005.2.2]
                  [%schema-time ~2000.1.1]
                  [%data-time ~2000.1.1]
                  [%message 'inserted:']
                  [%vector-count 3]
                  [%message 'table data:']
                  [%vector-count 3]
                  ==
          :-  %results
              :~  [%action 'INSERT INTO db2.dbo.my-table-1']
                  [%server-time ~2005.2.2]
                  [%schema-time ~2000.1.1]
                  [%data-time ~2005.2.2]
                  [%message 'inserted:']
                  [%vector-count 3]
                  [%message 'table data:']
                  [%vector-count 6]
                  ==
          ==
      ==
::
::  create db, create tbl, 2X insert
++  test-insert-13
  =|  run=@ud
  %-  exec-0-l
  :*  run
      :+  ~2000.1.1
          %db1
          "CREATE DATABASE db2;".
          "CREATE TABLE db2..my-table-1 (col1 @t, col2 @da) ".
          "       PRIMARY KEY (col1); ".
          "INSERT INTO db2..my-table-1 ".
          "  (col1, col2) ".
          "VALUES".
          "  ('today', ~2000.1.1)".
          "  ('tomorrow', ~2000.1.2)".
          "  ('next day', ~2000.1.3);".
          "INSERT INTO db2..my-table-1 ".
          "  (col1, col2) ".
          "VALUES".
          "  ('next-today', ~2000.1.1)".
          "  ('next-tomorrow', ~2000.1.2)".
          "  ('next-next day', ~2000.1.3);"
      ::
      :~  :-  %results
              :~  [%message 'created database %db2']
                  [%server-time ~2000.1.1]
                  [%schema-time ~2000.1.1]
                  ==
          :-  %results
              :~  [%action 'CREATE TABLE %my-table-1']
                  [%server-time ~2000.1.1]
                  [%schema-time ~2000.1.1]
                  ==
          :-  %results
              :~  [%action 'INSERT INTO db2.dbo.my-table-1']
                  [%server-time ~2000.1.1]
                  [%schema-time ~2000.1.1]
                  [%data-time ~2000.1.1]
                  [%message 'inserted:']
                  [%vector-count 3]
                  [%message 'table data:']
                  [%vector-count 3]
                  ==
          :-  %results
              :~  [%action 'INSERT INTO db2.dbo.my-table-1']
                  [%server-time ~2000.1.1]
                  [%schema-time ~2000.1.1]
                  [%data-time ~2000.1.1]
                  [%message 'inserted:']
                  [%vector-count 3]
                  [%message 'table data:']
                  [%vector-count 6]
                  ==
          ==
      ==
::
::  create db, create tbl, insert with AS OF; DROP Table, select
++  test-insert-14
  =|  run=@ud
  %-  exec-0-1
  :*  run
      :+  ~2005.2.2
          %db1
          "CREATE DATABASE db2 AS OF ~2000.1.1;".
          "CREATE TABLE db2..my-table-1 (col1 @t, col2 @da) ".
          "       PRIMARY KEY (col1) AS OF ~2000.1.1; ".
          "INSERT INTO db2..my-table-1  AS OF ~2000.1.1".
          "  (col1, col2) ".
          "VALUES".
          "  ('today', ~2000.1.1)".
          "  ('tomorrow', ~2000.1.2)".
          "  ('next day', ~2000.1.3);".
          "DROP TABLE FORCE db2..my-table-1;"
      ::
      :+  ~2012.5.1
          %db1
          "FROM db2..my-table-1 AS OF ~2000.1.1 ".
          "SELECT *"
      ::
      :-  %results
          :~  [%action 'SELECT']
              [%result-set ~]
              [%server-time ~2012.5.1]
              [%relation-name 'db2.dbo.my-table-1']
              [%schema-time ~2000.1.1]
              [%data-time ~2000.1.1]
              [%vector-count 0]
              ==
      ==
::
::  create db, create tbl, 2X insert with AS OF on second
++  test-insert-15
  =|  run=@ud
  %-  exec-0-1
  :*  run
      :+  ~2005.2.2
          %db1
          "CREATE DATABASE db2 AS OF ~2000.1.1;".
          "CREATE TABLE db2..my-table-1 (col1 @t, col2 @da) ".
          "       PRIMARY KEY (col1) AS OF ~2000.1.1; ".
          "INSERT INTO db2..my-table-1 ".
          "  (col1, col2) ".
          "VALUES".
          "  ('today', ~2000.1.1)".
          "  ('tomorrow', ~2000.1.2)".
          "  ('next day', ~2000.1.3);".
          "INSERT INTO db2..my-table-1  AS OF ~2000.1.1".
          "  (col1, col2) ".
          "VALUES".
          "  ('next-today', ~2000.1.1)".
          "  ('next-tomorrow', ~2000.1.2)".
          "  ('next-next day', ~2000.1.3);"
      ::
      :+  ~2012.5.1
          %db1
          "FROM db2..my-table-1 ".
          "SELECT *"
      ::
      :-  %results
          :~  [%action 'SELECT']
              :-  %result-set
                  :~  :-  %vector
                          :~  [%col1 [~.t 'next-today']]
                              [%col2 [~.da ~2000.1.1]]
                              ==
                      :-  %vector
                          :~  [%col1 [~.t 'next-tomorrow']]
                              [%col2 [~.da ~2000.1.2]]
                              ==
                      :-  %vector
                          :~  [%col1 [~.t 'next-next day']]
                              [%col2 [~.da ~2000.1.3]]
                              ==
                      ==
              [%server-time ~2012.5.1]
              [%relation-name 'db2.dbo.my-table-1']
              [%schema-time ~2000.1.1]
              [%data-time ~2005.2.2]
              [%vector-count 3]
              ==
      ==
::
::  2X insert with AS OF > second
++  test-insert-16
  =|  run=@ud
  %-  exec-1-1
  :*  run
      :+  ~2005.2.2
          %db1
          "CREATE DATABASE db2 AS OF ~2000.1.1;".
          "CREATE TABLE db2..my-table-1 (col1 @t, col2 @da) ".
          "       PRIMARY KEY (col1) AS OF ~2000.1.1; ".
          "INSERT INTO db2..my-table-1 ".
          "  (col1, col2) ".
          "VALUES".
          "  ('today', ~2000.1.1)".
          "  ('tomorrow', ~2000.1.2)".
          "  ('next day', ~2000.1.3);"
      ::
      :+  ~2012.5.1
          %db1
          "INSERT INTO db2..my-table-1  AS OF ~2001.1.1".
          "  (col1, col2) ".
          "VALUES".
          "  ('next-today', ~2000.1.1)".
          "  ('next-tomorrow', ~2000.1.2)".
          "  ('next-next day', ~2000.1.3);"
      ::
      :+  ~2012.5.2
          %db1
          "FROM db2..my-table-1 ".
          "SELECT *"
      ::
      :-  %results
          :~  [%action 'SELECT']
              :-  %result-set
                  :~  :-  %vector
                          :~  [%col1 [~.t 'next-today']]
                              [%col2 [~.da ~2000.1.1]]
                              ==
                      :-  %vector
                          :~  [%col1 [~.t 'next-tomorrow']]
                              [%col2 [~.da ~2000.1.2]]
                              ==
                      :-  %vector
                          :~  [%col1 [~.t 'next-next day']]
                              [%col2 [~.da ~2000.1.3]]
                              ==
                      ==
              [%server-time ~2012.5.2]
              [%relation-name 'db2.dbo.my-table-1']
              [%schema-time ~2000.1.1]
              [%data-time ~2012.5.1]
              [%vector-count 3]
              ==
      ==
::
::  insert then insert to previous AS OF time
++  test-insert-17
  =|  run=@ud
  %-  exec-3-1
  :*  run
      [~2012.4.30 %sys "CREATE DATABASE db1"]
      ::
      :+  ~2012.5.1
          %db1
          "CREATE TABLE db1..my-table ".
          "(col1 @t, col2 @p, col3 @ud) ".
          "PRIMARY KEY (col1)"
      ::
      :+  ~2012.5.2
          %db1
          "INSERT INTO db1..my-table (col1, col2, col3) ".
          "VALUES ('cord',~nomryg-nilref,20) ('Default',Default, 0) "
      ::
      :+  ~2012.5.2
          %db1
          "INSERT INTO db1..my-table AS OF ~2012.5.1 (col1, col2, col3) ".
          "VALUES ('cord2',~nomryg-nilref,20) ('Default2',Default, 0) "
      ::
      :+  ~2012.5.3
          %db1
          "FROM my-table ".
          "SELECT *"
      ::
      :-  %results
          :~  [%action 'SELECT']
              :-  %result-set
                  :~  :-  %vector
                          :~  [%col1 [~.t 'cord2']]
                              [%col2 [~.p ~nomryg-nilref]]
                              [%col3 [~.ud 20]]
                              ==
                      :-  %vector
                          :~  [%col1 [~.t 'Default2']]
                              [%col2 [~.p ~zod]]
                              [%col3 [~.ud 0]]
                              ==
                      ==
              [%server-time ~2012.5.3]
              [%relation-name 'db1.dbo.my-table']
              [%schema-time ~2012.5.1]
              [%data-time ~2012.5.2]
              [%vector-count 2]
              ==
      ==
::
::  create table, then insert AS OF
++  test-insert-18
  =|  run=@ud
  %-  exec-1-1
  :*  run
      [~2012.4.30 %sys "CREATE DATABASE db1"]
      ::
      :+  ~2012.5.1
          %db1
          "CREATE TABLE db1..my-table ".
          "(col1 @t, col2 @p, col3 @ud) ".
          "PRIMARY KEY (col1)"
      ::
      :+  ~2012.5.2
          %db1
          "INSERT INTO db1..my-table AS OF ~2012.5.1 ".
          "(col1, col2, col3) ".
          "VALUES ('cord',~nomryg-nilref,20) ('Default',Default, 0) "
      ::
      :-  %results
          :~  [%action 'INSERT INTO db1.dbo.my-table']
              [%server-time ~2012.5.2]
              [%schema-time ~2012.5.1]
              [%data-time ~2012.5.1]
              [%message 'inserted:']
              [%vector-count 2]
              [%message 'table data:']
              [%vector-count 2]
              ==
      ==
::
::  create db, create tbl, 2X insert more unordered rows
++  test-insert-19
  =|  run=@ud
  %-  exec-0-ls
  :*  run
      :+  ~2000.1.1
          %db1
          "CREATE DATABASE db2;".
          "CREATE TABLE db2..my-table-1 (col1 @t, col2 @da) ".
          "       PRIMARY KEY (col1); ".
          "INSERT INTO db2..my-table-1 ".
          "  (col1, col2) ".
          "VALUES".
          "  ('today', ~2000.1.1)".
          "  ('tomorrow', ~2000.1.2)".
          "  ('next day', ~2000.1.3);".
          "INSERT INTO db2..my-table-1 ".
          "  (col1, col2) ".
          "VALUES".
          "  ('next-next day2', ~2000.1.4)".
          "  ('next-today', ~2000.1.1)".
          "  ('next-next day', ~2000.1.3)".
          "  ('next-tomorrow', ~2000.1.2)".
          "  ('next-next day3', ~2000.1.5);"
      ::
      :+  ~2012.5.1
          %db1
          "FROM db2..my-table-1 SELECT *"
      ::
      :~  :-  %results
              :~  [%message 'created database %db2']
                  [%server-time ~2000.1.1]
                  [%schema-time ~2000.1.1]
                  ==
          :-  %results
              :~  [%action 'CREATE TABLE %my-table-1']
                  [%server-time ~2000.1.1]
                  [%schema-time ~2000.1.1]
                  ==
          :-  %results
              :~  [%action 'INSERT INTO db2.dbo.my-table-1']
                  [%server-time ~2000.1.1]
                  [%schema-time ~2000.1.1]
                  [%data-time ~2000.1.1]
                  [%message 'inserted:']
                  [%vector-count 3]
                  [%message 'table data:']
                  [%vector-count 3]
                  ==
          :-  %results
              :~  [%action 'INSERT INTO db2.dbo.my-table-1']
                  [%server-time ~2000.1.1]
                  [%schema-time ~2000.1.1]
                  [%data-time ~2000.1.1]
                  [%message 'inserted:']
                  [%vector-count 5]
                  [%message 'table data:']
                  [%vector-count 8]
                  ==
          ==
      ::
      :-  %results
          :~  [%action 'SELECT']
              :-  %result-set
                  :~  :-  %vector
                          :~  [%col1 [~.t 'next-next day2']]
                              [%col2 [~.da ~2000.1.4]]
                              ==
                      :-  %vector
                          :~  [%col1 [~.t 'next-today']]
                              [%col2 [~.da ~2000.1.1]]
                              ==
                      :-  %vector
                          :~  [%col1 [~.t 'next-next day']]
                              [%col2 [~.da ~2000.1.3]]
                              ==
                      :-  %vector
                          :~  [%col1 [~.t 'next-tomorrow']]
                              [%col2 [~.da ~2000.1.2]]
                              ==
                      :-  %vector
                          :~  [%col1 [~.t 'next-next day3']]
                              [%col2 [~.da ~2000.1.5]]
                              ==
                      :-  %vector
                          :~  [%col1 [~.t 'today']]
                              [%col2 [~.da ~2000.1.1]]
                              ==
                      :-  %vector
                          :~  [%col1 [~.t 'tomorrow']]
                              [%col2 [~.da ~2000.1.2]]
                              ==
                      :-  %vector
                          :~  [%col1 [~.t 'next day']]
                              [%col2 [~.da ~2000.1.3]]
                              ==
                      ==
              [%server-time ~2012.5.1]
              [%relation-name 'db2.dbo.my-table-1']
              [%schema-time ~2000.1.1]
              [%data-time ~2000.1.1]
              [%vector-count 8]
              ==
      ==
::
::  insert @ta and @tas values, with @tas primary-key text ordering
++  test-insert-ta-tas-00
  =|  run=@ud
  %-  exec-1-2
  :*  run
      [~2012.4.30 %sys "CREATE DATABASE db1"]
      ::
      :+  ~2012.5.1
          %db1
          "CREATE TABLE db1..text-keys ".
          "(term @tas, path @ta) ".
          "PRIMARY KEY (term)"
      ::
      :+  ~2012.5.3
          %db1
          "INSERT INTO db1..text-keys VALUES (%b, %b) (%aa, %aa)"
      ::
      [~2012.5.4 %db1 "FROM text-keys SELECT *"]
      ::
      :-  %results
          :~  [%action 'INSERT INTO db1.dbo.text-keys']
              [%server-time ~2012.5.3]
              [%schema-time ~2012.5.1]
              [%data-time ~2012.5.1]
              [%message 'inserted:']
              [%vector-count 2]
              [%message 'table data:']
              [%vector-count 2]
              ==
      ::
      :-  %results
          :~  [%action 'SELECT']
              :-  %result-set
                  :~  :-  %vector
                          :~  [%term [~.tas %aa]]
                              [%path [~.ta ~.aa]]
                              ==
                      :-  %vector
                          :~  [%term [~.tas %b]]
                              [%path [~.ta ~.b]]
                              ==
                      ==
              [%server-time ~2012.5.4]
              [%relation-name 'db1.dbo.text-keys']
              [%schema-time ~2012.5.1]
              [%data-time ~2012.5.3]
              [%vector-count 2]
              ==
      ==
::
::  insert @ta values, with @ta primary-key text ordering
++  test-insert-ta-order-00
  =|  run=@ud
  %-  exec-1-2
  :*  run
      [~2012.4.30 %sys "CREATE DATABASE db1"]
      ::
      :+  ~2012.5.1
          %db1
          "CREATE TABLE db1..path-keys ".
          "(path @ta, note @t) ".
          "PRIMARY KEY (path)"
      ::
      :+  ~2012.5.3
          %db1
          "INSERT INTO db1..path-keys VALUES (%b, 'b') (%aa, 'aa')"
      ::
      [~2012.5.4 %db1 "FROM path-keys SELECT *"]
      ::
      :-  %results
          :~  [%action 'INSERT INTO db1.dbo.path-keys']
              [%server-time ~2012.5.3]
              [%schema-time ~2012.5.1]
              [%data-time ~2012.5.1]
              [%message 'inserted:']
              [%vector-count 2]
              [%message 'table data:']
              [%vector-count 2]
              ==
      ::
      :-  %results
          :~  [%action 'SELECT']
              :-  %result-set
                  :~  :-  %vector
                          :~  [%path [~.ta ~.aa]]
                              [%note [~.t 'aa']]
                              ==
                      :-  %vector
                          :~  [%path [~.ta ~.b]]
                              [%note [~.t 'b']]
                              ==
                      ==
              [%server-time ~2012.5.4]
              [%relation-name 'db1.dbo.path-keys']
              [%schema-time ~2012.5.1]
              [%data-time ~2012.5.3]
              [%vector-count 2]
              ==
      ==
::
::  UPSERT
::
::  upsert inserts rows into an empty table
++  test-upsert-01
  =|  run=@ud
  %-  exec-1-2
  :*  run
      [~2012.4.30 %sys "CREATE DATABASE db1"]
      ::
      :+  ~2012.5.1
          %db1
          "CREATE TABLE db1..people ".
          "(id @ud, name @t, score @ud) ".
          "PRIMARY KEY (id)"
      ::
      :+  ~2012.5.3
          %db1
          "UPSERT INTO db1..people (id, name, score) ".
          "VALUES (1, 'alice', 10)"
      ::
      [~2012.5.4 %db1 "FROM people SELECT *"]
      ::
      :-  %results
          :~  [%action 'UPSERT INTO db1.dbo.people']
              [%server-time ~2012.5.3]
              [%schema-time ~2012.5.1]
              [%data-time ~2012.5.1]
              [%message 'upserted:']
              [%vector-count 1]
              [%message 'table data:']
              [%vector-count 1]
              ==
      ::
      :-  %results
          :~  [%action 'SELECT']
              :-  %result-set
                  :~  :-  %vector
                          :~  [%id [~.ud 1]]
                              [%name [~.t 'alice']]
                              [%score [~.ud 10]]
                              ==
                      ==
              [%server-time ~2012.5.4]
              [%relation-name 'db1.dbo.people']
              [%schema-time ~2012.5.1]
              [%data-time ~2012.5.3]
              [%vector-count 1]
              ==
      ==
::
::  upsert overwrites an existing primary-key row
++  test-upsert-02
  =|  run=@ud
  %-  exec-2-2
  :*  run
      [~2012.4.30 %sys "CREATE DATABASE db1"]
      ::
      :+  ~2012.5.1
          %db1
          "CREATE TABLE db1..people ".
          "(id @ud, name @t, score @ud) ".
          "PRIMARY KEY (id)"
      ::
      :+  ~2012.5.3
          %db1
          "INSERT INTO db1..people VALUES (1, 'alice', 10)"
      ::
      :+  ~2012.5.4
          %db1
          "UPSERT INTO db1..people VALUES (1, 'bob', 20)"
      ::
      [~2012.5.5 %db1 "FROM people SELECT *"]
      ::
      :-  %results
          :~  [%action 'UPSERT INTO db1.dbo.people']
              [%server-time ~2012.5.4]
              [%schema-time ~2012.5.1]
              [%data-time ~2012.5.3]
              [%message 'upserted:']
              [%vector-count 1]
              [%message 'table data:']
              [%vector-count 1]
              ==
      ::
      :-  %results
          :~  [%action 'SELECT']
              :-  %result-set
                  :~  :-  %vector
                          :~  [%id [~.ud 1]]
                              [%name [~.t 'bob']]
                              [%score [~.ud 20]]
                              ==
                      ==
              [%server-time ~2012.5.5]
              [%relation-name 'db1.dbo.people']
              [%schema-time ~2012.5.1]
              [%data-time ~2012.5.4]
              [%vector-count 1]
              ==
      ==
::
::  multi-row upsert with mixed new and existing keys
++  test-upsert-03
  =|  run=@ud
  %-  exec-2-2
  :*  run
      [~2012.4.30 %sys "CREATE DATABASE db1"]
      ::
      :+  ~2012.5.1
          %db1
          "CREATE TABLE db1..people ".
          "(id @ud, name @t, score @ud) ".
          "PRIMARY KEY (id)"
      ::
      :+  ~2012.5.3
          %db1
          "INSERT INTO db1..people VALUES (1, 'alice', 10)"
      ::
      :+  ~2012.5.4
          %db1
          "UPSERT INTO db1..people VALUES (1, 'alice-updated', 11) ".
          "(2, 'bob', 20)"
      ::
      [~2012.5.5 %db1 "FROM people SELECT *"]
      ::
      :-  %results
          :~  [%action 'UPSERT INTO db1.dbo.people']
              [%server-time ~2012.5.4]
              [%schema-time ~2012.5.1]
              [%data-time ~2012.5.3]
              [%message 'upserted:']
              [%vector-count 2]
              [%message 'table data:']
              [%vector-count 2]
              ==
      ::
      :-  %results
          :~  [%action 'SELECT']
              :-  %result-set
                  :~  :-  %vector
                          :~  [%id [~.ud 1]]
                              [%name [~.t 'alice-updated']]
                              [%score [~.ud 11]]
                              ==
                      :-  %vector
                          :~  [%id [~.ud 2]]
                              [%name [~.t 'bob']]
                              [%score [~.ud 20]]
                              ==
                      ==
              [%server-time ~2012.5.5]
              [%relation-name 'db1.dbo.people']
              [%schema-time ~2012.5.1]
              [%data-time ~2012.5.4]
              [%vector-count 2]
              ==
      ==
::
::  upsert with columns in non-canonical order
++  test-upsert-04
  =|  run=@ud
  %-  exec-1-2
  :*  run
      [~2012.4.30 %sys "CREATE DATABASE db1"]
      ::
      :+  ~2012.5.1
          %db1
          "CREATE TABLE db1..people ".
          "(id @ud, name @t, score @ud) ".
          "PRIMARY KEY (id)"
      ::
      :+  ~2012.5.3
          %db1
          "UPSERT INTO db1..people (score, name, id) ".
          "VALUES (30, 'carol', 3)"
      ::
      [~2012.5.4 %db1 "FROM people SELECT *"]
      ::
      :-  %results
          :~  [%action 'UPSERT INTO db1.dbo.people']
              [%server-time ~2012.5.3]
              [%schema-time ~2012.5.1]
              [%data-time ~2012.5.1]
              [%message 'upserted:']
              [%vector-count 1]
              [%message 'table data:']
              [%vector-count 1]
              ==
      ::
      :-  %results
          :~  [%action 'SELECT']
              :-  %result-set
                  :~  :-  %vector
                          :~  [%id [~.ud 3]]
                              [%name [~.t 'carol']]
                              [%score [~.ud 30]]
                              ==
                      ==
              [%server-time ~2012.5.4]
              [%relation-name 'db1.dbo.people']
              [%schema-time ~2012.5.1]
              [%data-time ~2012.5.3]
              [%vector-count 1]
              ==
      ==
::
::  upsert AS OF uses the selected content state
++  test-upsert-05
  =|  run=@ud
  %-  exec-2-2
  :*  run
      [~2000.1.1 %sys "CREATE DATABASE db1 AS OF ~2000.1.1"]
      ::
      :+  ~2000.1.2
          %db1
          "CREATE TABLE db1..people ".
          "(id @ud, name @t, score @ud) ".
          "PRIMARY KEY (id)"
      ::
      :+  ~2000.1.3
          %db1
          "INSERT INTO db1..people VALUES (1, 'alice', 10)"
      ::
      :+  ~2000.1.4
          %db1
          "UPSERT INTO db1..people AS OF ~2000.1.2 ".
          "VALUES (2, 'bob', 20)"
      ::
      [~2000.1.5 %db1 "FROM people SELECT *"]
      ::
      :-  %results
          :~  [%action 'UPSERT INTO db1.dbo.people']
              [%server-time ~2000.1.4]
              [%schema-time ~2000.1.2]
              [%data-time ~2000.1.2]
              [%message 'upserted:']
              [%vector-count 1]
              [%message 'table data:']
              [%vector-count 1]
              ==
      ::
      :-  %results
          :~  [%action 'SELECT']
              :-  %result-set
                  :~  :-  %vector
                          :~  [%id [~.ud 2]]
                              [%name [~.t 'bob']]
                              [%score [~.ud 20]]
                              ==
                      ==
              [%server-time ~2000.1.5]
              [%relation-name 'db1.dbo.people']
              [%schema-time ~2000.1.2]
              [%data-time ~2000.1.4]
              [%vector-count 1]
              ==
      ==
::
::  repeated keys in one upsert use the last row
++  test-upsert-06
  =|  run=@ud
  %-  exec-1-2
  :*  run
      [~2012.4.30 %sys "CREATE DATABASE db1"]
      ::
      :+  ~2012.5.1
          %db1
          "CREATE TABLE db1..people ".
          "(id @ud, name @t, score @ud) ".
          "PRIMARY KEY (id)"
      ::
      :+  ~2012.5.3
          %db1
          "UPSERT INTO db1..people VALUES (1, 'first', 10) ".
          "(1, 'last', 20)"
      ::
      [~2012.5.4 %db1 "FROM people SELECT *"]
      ::
      :-  %results
          :~  [%action 'UPSERT INTO db1.dbo.people']
              [%server-time ~2012.5.3]
              [%schema-time ~2012.5.1]
              [%data-time ~2012.5.1]
              [%message 'upserted:']
              [%vector-count 2]
              [%message 'table data:']
              [%vector-count 1]
              ==
      ::
      :-  %results
          :~  [%action 'SELECT']
              :-  %result-set
                  :~  :-  %vector
                          :~  [%id [~.ud 1]]
                              [%name [~.t 'last']]
                              [%score [~.ud 20]]
                              ==
                      ==
              [%server-time ~2012.5.4]
              [%relation-name 'db1.dbo.people']
              [%schema-time ~2012.5.1]
              [%data-time ~2012.5.3]
              [%vector-count 1]
              ==
      ==
::
::  upsert @ta and @tas values
++  test-upsert-ta-tas-00
  =|  run=@ud
  %-  exec-2-2
  :*  run
      [~2012.4.30 %sys "CREATE DATABASE db1"]
      ::
      :+  ~2012.5.1
          %db1
          "CREATE TABLE db1..people-text ".
          "(id @ud, term @tas, path @ta) ".
          "PRIMARY KEY (id)"
      ::
      :+  ~2012.5.3
          %db1
          "UPSERT INTO db1..people-text VALUES (1, %foo, %foo)"
      ::
      :+  ~2012.5.4
          %db1
          "UPSERT INTO db1..people-text VALUES (1, %bar, %bar)"
      ::
      [~2012.5.5 %db1 "FROM people-text SELECT *"]
      ::
      :-  %results
          :~  [%action 'UPSERT INTO db1.dbo.people-text']
              [%server-time ~2012.5.4]
              [%schema-time ~2012.5.1]
              [%data-time ~2012.5.3]
              [%message 'upserted:']
              [%vector-count 1]
              [%message 'table data:']
              [%vector-count 1]
              ==
      ::
      :-  %results
          :~  [%action 'SELECT']
              :-  %result-set
                  :~  :-  %vector
                          :~  [%id [~.ud 1]]
                              [%term [~.tas %bar]]
                              [%path [~.ta ~.bar]]
                              ==
                      ==
              [%server-time ~2012.5.5]
              [%relation-name 'db1.dbo.people-text']
              [%schema-time ~2012.5.1]
              [%data-time ~2012.5.4]
              [%vector-count 1]
              ==
      ==
::
::  UPSERT error messages
::
::  upsert fails on bad columns
++  test-fail-upsert-01
  =|  run=@ud
  %-  failon-2
  :*  run
      [~2012.4.30 %sys "CREATE DATABASE db1"]
      ::
      :+  ~2012.5.1
          %db1
          "CREATE TABLE db1..people ".
          "(id @ud, name @t, score @ud) ".
          "PRIMARY KEY (id)"
      ::
      :+  ~2012.5.3
          %db1
          "UPSERT INTO db1..people (id, nope, score) ".
          "VALUES (1, 'alice', 10)"
      ::
      'UPSERT: invalid column: \'nope\''
      ==
::
::  upsert fails on wrong value type
++  test-fail-upsert-02
  =|  run=@ud
  %-  failon-2
  :*  run
      [~2012.4.30 %sys "CREATE DATABASE db1"]
      ::
      :+  ~2012.5.1
          %db1
          "CREATE TABLE db1..people ".
          "(id @ud, name @t, score @ud) ".
          "PRIMARY KEY (id)"
      ::
      :+  ~2012.5.3
          %db1
          "UPSERT INTO db1..people VALUES (1, 20, 10)"
      ::
      %-  crip
          "UPSERT: type of column %column name=%name ".
          "does not match input value type ~.ud"
      ==
::
::  upsert rejects invalid @tas atom from command API
++  test-fail-upsert-tas-sane-00
  =|  run=@ud
  %-  failon-c
  :*  run
      :+  ~2012.4.30
          %db1
          "CREATE DATABASE db1; ".
          "CREATE TABLE db1..people-text ".
          "(id @ud, term @tas) PRIMARY KEY (id)"
      ::
      :-  ~2012.5.3
          :-  %commands
              :~  :+  %crud-txn
                      ctes=~
                      :-  %upsert
                          :*  %upsert
                              :*  %qualified-table
                                  ship=~
                                  database=%db1
                                  namespace=%dbo
                                  name=%people-text
                                  alias=~
                                  ==
                              as-of=~
                              :-  [~ ~[%id %term]]
                                  [%data ~[~[[~.ud 1] [~.tas 'bad term']]]]
                              ==
                  ==
      ::
      'UPSERT: value of column %term does not match aura ~.tas'
      ==
::
::  upsert fails on missing table
++  test-fail-upsert-03
  =|  run=@ud
  %-  failon-2
  :*  run
      [~2012.4.30 %sys "CREATE DATABASE db1"]
      ::
      :+  ~2012.5.1
          %db1
          "CREATE TABLE db1..people ".
          "(id @ud, name @t, score @ud) ".
          "PRIMARY KEY (id)"
      ::
      :+  ~2012.5.3
          %db1
          "UPSERT INTO db1..missing VALUES (1, 'alice', 10)"
      ::
      'UPSERT: table [%dbo %missing] does not exist'
      ==
::
::  upsert fails on missing database
++  test-fail-upsert-04
  =|  run=@ud
  %-  failon-1
  :*  run
      [~2000.1.1 %sys "CREATE DATABASE db1"]
      ::
      :+  ~2000.1.2
          %db1
          "CREATE TABLE db1..people (id @ud) PRIMARY KEY (id); ".
          "UPSERT INTO db..people VALUES (1)"
      ::
      'UPSERT: database %db does not exist'
      ==
::
::  upsert fails on changing state after query in script
++  test-fail-upsert-05
  =|  run=@ud
  %-  failon-1
  :*  run
      [~2000.1.1 %sys "CREATE DATABASE db1"]
      ::
      :+  ~2000.1.2
          %db1
          "CREATE TABLE db1..people (id @ud) PRIMARY KEY (id); ".
          "SELECT 0;".
          "UPSERT INTO db1..people VALUES (1)"
      ::
      'UPSERT: state change after query in script'
      ==
::
::  INSERT error messages
::
::  insert rejects invalid @ta atom from command API
++  test-fail-insert-ta-sane-00
  =|  run=@ud
  %-  failon-c
  :*  run
      :+  ~2012.4.30
          %db1
          "CREATE DATABASE db1; ".
          "CREATE TABLE db1..paths ".
          "(id @ud, path @ta) PRIMARY KEY (id)"
      ::
      :-  ~2012.5.3
          :-  %commands
              :~  :+  %crud-txn
                      ctes=~
                      :-  %insert
                          :*  %insert
                              :*  %qualified-table
                                  ship=~
                                  database=%db1
                                  namespace=%dbo
                                  name=%paths
                                  alias=~
                                  ==
                              as-of=~
                              :-  [~ ~[%id %path]]
                                  [%data ~[~[[~.ud 1] [~.ta 'bad!']]]]
                              ==
                  ==
      ::
      'INSERT: value of column %path does not match aura ~.ta'
      ==
::
::  insert rejects @ta literal for @tas column
++  test-fail-insert-tas-type-00
  =|  run=@ud
  %-  failon-2
  :*  run
      [~2012.4.30 %sys "CREATE DATABASE db1"]
      ::
      :+  ~2012.5.1
          %db1
          "CREATE TABLE db1..terms ".
          "(id @ud, term @tas) ".
          "PRIMARY KEY (id)"
      ::
      :+  ~2012.5.5
          %db1
          "INSERT INTO db1..terms VALUES (1, ~.foo)"
      ::
      %-  crip
          "INSERT: type of column %column name=%term ".
          "does not match input value type ~.ta"
      ==
::
::  insert rows without columns, fail on col wrong type
++  test-fail-insert-01
  =|  run=@ud
  %-  failon-2
  :*  run
      [~2012.4.30 %sys "CREATE DATABASE db1"]
      ::
      :+  ~2012.5.1
          %db1
          "CREATE TABLE db1..my-table ".
          "(col1 @t, col2 @p, col3 @ud) ".
          "PRIMARY KEY (col1)"
      ::
      :+  ~2012.5.5
          %db1
          "INSERT INTO db1..my-table VALUES ('cord2',~nec,21) ('cord2',1, ~bus)"
      ::
      %-  crip
          "INSERT: type of column %column name=%col2 ".
          "does not match input value type ~.ud"
      ==
::
::  fail on dup rows
++  test-fail-insert-02
  =|  run=@ud
  %-  failon-3
  :*  run
      [~2012.4.30 %sys "CREATE DATABASE db1"]
      ::
      :+  ~2012.5.1
          %db1
          "CREATE TABLE db1..my-table ".
          "(col1 @t, col2 @p, col3 @ud) ".
          "PRIMARY KEY (col1)"
      ::
      :+  ~2012.5.2
          %db1
          "INSERT INTO db1..my-table (col1, col2, col3)  ".
          "VALUES ('cord',~nomryg-nilref,20) ('Default',Default, 0)"
      ::
      :+  ~2012.5.5
          %db1
          "INSERT INTO db1..my-table (col1, col2, col3)  ".
          "VALUES ('cord',~nomryg-nilref,20) ('Default',Default, 0)"
      ::
      'INSERT: cannot add duplicate key: ~[1.685.221.219]'
      ==
::
::  fail on dup col names
++  test-fail-insert-03
  =|  run=@ud
  %-  failon-2
  :*  run
      [~2012.4.30 %sys "CREATE DATABASE db1"]
      ::
      :+  ~2012.5.1
          %db1
          "CREATE TABLE db1..my-table ".
          "(col1 @t, col2 @ud, col3 @ud) ".
          "PRIMARY KEY (col1)"
      ::
      :+  ~2012.5.5
          %db1
          "INSERT INTO db1..my-table (col1, col2, col2)  ".
          "VALUES ('cord',20,20) ('Default',Default, 0)"
      ::
      'INSERT: incorrect columns specified: [~ u=~[%col1 %col2 %col2]]'
      ==
::
::  fail on too few cols
++  test-fail-insert-04
  =|  run=@ud
  %-  failon-2
  :*  run
      [~2012.4.30 %sys "CREATE DATABASE db1"]
      ::
      :+  ~2012.5.1
          %db1
          "CREATE TABLE db1..my-table ".
          "(col1 @t, col2 @p, col3 @ud) ".
          "PRIMARY KEY (col1)"
      ::
      :+  ~2012.5.5
          %db1
          "INSERT INTO db1..my-table (col1, col2)  ".
          "VALUES ('cord',~nomryg-nilref,20) ('Default',Default, 0)"
      ::
      'INSERT: incorrect columns specified: [~ u=~[%col1 %col2]]'
      ==
::
::  fail on too many cols
++  test-fail-insert-05
  =|  run=@ud
  %-  failon-2
  :*  run
      [~2012.4.30 %sys "CREATE DATABASE db1"]
      ::
      :+  ~2012.5.1
          %db1
          "CREATE TABLE db1..my-table ".
          "(col1 @t, col2 @p, col3 @ud) ".
          "PRIMARY KEY (col1)"
      ::
      :+  ~2012.5.5
          %db1
          "INSERT INTO db1..my-table (col1, col2, col3, col4) ".
          "VALUES ('cord',~nomryg-nilref,20) ('Default',Default, 0)"
      ::
      'INSERT: incorrect columns specified: [~ u=~[%col1 %col2 %col3 %col4]]'
      ==
::
::  insert rows with columns specified, fail on col wrong type
++  test-fail-insert-06
  =|  run=@ud
  %-  failon-2
  :*  run
      [~2012.4.30 %sys "CREATE DATABASE db1"]
      ::
      :+  ~2012.5.1
          %db1
          "CREATE TABLE db1..my-table ".
          "(col1 @t, col2 @p, col3 @ud) ".
          "PRIMARY KEY (col1)"
      ::
      :+  ~2012.5.5
          %db1
          "INSERT INTO db1..my-table (col1, col2, col3) ".
          "VALUES ('cord',40,20) ('Default',Default, 0)"
      ::
      %-  crip
          "INSERT: type of column %column name=%col2 ".
          "does not match input value type ~.ud"
      ==
::
::  fail on bad column name
++  test-fail-insert-07
  =|  run=@ud
  %-  failon-2
  :*  run
      [~2012.4.30 %sys "CREATE DATABASE db1"]
      ::
      :+  ~2012.5.1
          %db1
          "CREATE TABLE db1..my-table ".
          "(col1 @t, col2 @p, col3 @ud) ".
          "PRIMARY KEY (col1)"
      ::
      :+  ~2012.5.5
          %db1
          "INSERT INTO db1..my-table (col1a, col2, col3) ".
          "VALUES ('cord',~nomryg-nilref,20) ('Default',Default, 0)"
      ::
      'INSERT: invalid column: \'col1a\''
      ==
::
::  fail on bad table name
++  test-fail-insert-08
  =|  run=@ud
  %-  failon-2
  :*  run
      [~2012.4.30 %sys "CREATE DATABASE db1"]
      ::
      :+  ~2012.5.1
          %db1
          "CREATE TABLE db1..my-table ".
          "(col1 @t, col2 @p, col3 @ud) ".
          "PRIMARY KEY (col1)"
      ::
      :+  ~2012.5.5
          %db1
          "INSERT INTO db1..my-table-2 (col1, col2, col3) ".
          "VALUES ('cord',~nomryg-nilref,20) ('Default',Default, 0)"
      ::
      'INSERT: table [%dbo %my-table-2] does not exist'
      ==
::
::  fail on bad namespace name
++  test-fail-insert-09
  =|  run=@ud
  %-  failon-2
  :*  run
      [~2012.4.30 %sys "CREATE DATABASE db1"]
      ::
      :+  ~2012.5.1
          %db1
          "CREATE TABLE db1..my-table ".
          "(col1 @t, col2 @p, col3 @ud) ".
          "PRIMARY KEY (col1)"
      ::
      :+  ~2012.5.5
          %db1
          "INSERT INTO db1.ns1.my-table (col1, col2, col3) ".
          "VALUES ('cord',~nomryg-nilref,20) ('Default',Default, 0)"
      ::
      'INSERT: table [%ns1 %my-table] does not exist'
      ==
::
::  fail on changing state after select in script
++  test-fail-insert-10
  =|  run=@ud
  %-  failon-1
  :*  run
      [~2000.1.1 %sys "CREATE DATABASE db1"]
      ::
      :+  ~2000.1.2
          %db1
          "CREATE TABLE db1..my-table (col1 @t) PRIMARY KEY (col1); ".
          "SELECT 0;".
          "INSERT INTO db1..my-table (col1) VALUES ('cord') "
      ::
      'INSERT: state change after query in script'
      ==
::
::  fail on database does not exist
++  test-fail-insert-11
  =|  run=@ud
  %-  failon-1
  :*  run
      [~2000.1.1 %sys "CREATE DATABASE db1"]
      ::
      :+  ~2000.1.2
          %db1
          "CREATE TABLE db1..my-table (col1 @t) PRIMARY KEY (col1); ".
          "INSERT INTO db..my-table (col1) VALUES ('cord') "
      ::
      'INSERT: database %db does not exist'
      ==
::
::  fail on incorrect columns when columns not specified
++  test-fail-insert-12
  =|  run=@ud
  %-  failon-4
  :*  run
      [~2000.1.1 %sys "CREATE DATABASE db1 AS OF ~2000.1.1"]
      ::
      :+  ~2000.1.2
          %db1
          "CREATE TABLE db1..my-table ".
          "(col1 @t, col2 @da) PRIMARY KEY (col1) ;"
      ::
      :+  ~2000.1.3
          %db1
          "INSERT INTO db1..my-table (col1, col2) ".
          "VALUES".
          "  ('today', ~2024.9.26)".
          "  ('tomorrow', ~2024.9.27)".
          "  ('next day', ~2024.9.28); "
      ::
      :+  ~2000.1.4..15.01.01
          %db1
          "TRUNCATE TABLE my-table;  "
      ::
      :+  ~2012.5.5
          %db1
          "INSERT INTO db1..my-table VALUES ('cord2') ('cord3') "
      ::
      'INSERT: incorrect columns specified: '
      ==
::
::  cannot insert data in the future, insert time = schema time
++  test-fail-insert-13
  =|  run=@ud
  %-  failon-3
  :*  run
      [~2000.1.1 %sys "CREATE DATABASE db1"]
      ::
      :+  ~2000.1.2
          %db1
          "CREATE TABLE db1..my-table ".
          "(col1 @t) PRIMARY KEY (col1) AS OF ~2023.7.9..22.35.35..7e90 "
      ::
      [~2000.1.3 %db1 "CREATE NAMESPACE ns1 as of ~2023.7.9..22.35.36..7e90"]
      ::
      :+  ~2012.5.2
          %db1
          "INSERT INTO db1..my-table AS OF ~2023.7.9..22.35.36..7e90".
          " (col1) VALUES ('cord') "
      ::
      'INSERT: table %my-table as-of schema time out of order'
      ==
::
::  cannot insert data in the future,  insert < schema
++  test-fail-insert-14
  =|  run=@ud
  %-  failon-3
  :*  run
      [~2000.1.1 %sys "CREATE DATABASE db1"]
      ::
      :+  ~2000.1.2
          %db1
          "CREATE TABLE db1..my-table ".
          "(col1 @t) PRIMARY KEY (col1) AS OF ~2023.7.9..22.35.34..7e90 "
      ::
      [~2000.1.3 %db1 "CREATE NAMESPACE ns1 as of ~2023.7.9..22.35.36..7e90"]
      ::
      :+  ~2000.1.4
          %db1
          "INSERT INTO db1..my-table AS OF ~2023.7.9..22.35.35..7e90 ".
          "(col1) VALUES ('cord') "
      ::
      'INSERT: table %my-table as-of schema time out of order'
      ==
--
