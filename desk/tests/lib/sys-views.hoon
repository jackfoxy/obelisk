::  Demonstrate unit testing on a Gall agent with %obelisk.
::
/+  *test-helpers
|%
::
::  To Do: when alter implemented, for sys-tmsp ahead and behind data
::
::  sys.sys.databases
::
::  Test Cases: series ending in each of effective commands
::
::  sys.databases of two databases, now and AS OF
++  test-sys-databases-01  ::  CREATE TABLE
  =|  run=@ud
  %-  exec-4-2-ordered
  :*  run
      [~2000.1.1 %sys "CREATE DATABASE db1"]
      ::
      :+  ~2000.1.2
          %db1
          "CREATE TABLE db1..my-table (col1 @t) PRIMARY KEY (col1)"
      ::
      [~2000.1.3 %db1 "INSERT INTO db1..my-table (col1) VALUES ('cord')"]
      ::
      [~2000.1.4 %sys "CREATE DATABASE db2"]
      ::
      :+  ~2000.1.5
          %db1
          "CREATE TABLE db2..my-table (col1 @t) PRIMARY KEY (col1)"
      ::
      [~2000.1.6 %db1 "FROM sys.sys.databases SELECT *"]
      ::
      :+  ~2000.1.7
          %db1
          "FROM sys.sys.databases AS OF ~2000.1.4..1.1.1 SELECT *"
      ::
      :-  %results
          :~  [%action 'SELECT']
              :-  %result-set
                  :~  :-  %vector
                          :~  [%database [~.tas %db1]]
                              [%sys-agent [~.ta '/test-agent']]
                              [%sys-tmsp [~.da ~2000.1.1]]
                              [%data-ship [~.p 0]]
                              [%data-agent [~.ta '/test-agent']]
                              [%data-tmsp [~.da ~2000.1.1]]
                              ==
                      :-  %vector
                          :~  [%database [~.tas %db1]]
                              [%sys-agent [~.ta '/test-agent']]
                              [%sys-tmsp [~.da ~2000.1.2]]
                              [%data-ship [~.p 0]]
                              [%data-agent [~.ta '/test-agent']]
                              [%data-tmsp [~.da ~2000.1.2]]
                              ==
                      :-  %vector
                          :~  [%database [~.tas %db1]]
                              [%sys-agent [~.ta '/test-agent']]
                              [%sys-tmsp [~.da ~2000.1.2]]
                              [%data-ship [~.p 0]]
                              [%data-agent [~.ta '/test-agent']]
                              [%data-tmsp [~.da ~2000.1.3]]
                              ==
                      :-  %vector
                          :~  [%database [~.tas %db2]]
                              [%sys-agent [~.ta '/test-agent']]
                              [%sys-tmsp [~.da ~2000.1.4]]
                              [%data-ship [~.p 0]]
                              [%data-agent [~.ta '/test-agent']]
                              [%data-tmsp [~.da ~2000.1.4]]
                              ==
                      :-  %vector
                          :~  [%database [~.tas %db2]]
                              [%sys-agent [~.ta '/test-agent']]
                              [%sys-tmsp [~.da ~2000.1.5]]
                              [%data-ship [~.p 0]]
                              [%data-agent [~.ta '/test-agent']]
                              [%data-tmsp [~.da ~2000.1.5]]
                              ==
                      :-  %vector
                          :~  [%database [~.tas %sys]]
                              [%sys-agent [~.ta '/test-agent']]
                              [%sys-tmsp [~.da ~2000.1.1]]
                              [%data-ship [~.p 0]]
                              [%data-agent [~.ta '/test-agent']]
                              [%data-tmsp [~.da ~2000.1.1]]
                              ==
                      ==
              [%server-time ~2000.1.6]
              [%relation-name 'sys.sys.databases']
              [%schema-time ~2000.1.1]
              [%data-time ~2000.1.5]
              [%vector-count 6]
              ==
      ::
      :-  %results
          :~  [%action 'SELECT']
              :-  %result-set
                  :~  :-  %vector
                          :~  [%database [~.tas %db1]]
                              [%sys-agent [~.ta '/test-agent']]
                              [%sys-tmsp [~.da ~2000.1.1]]
                              [%data-ship [~.p 0]]
                              [%data-agent [~.ta '/test-agent']]
                              [%data-tmsp [~.da ~2000.1.1]]
                              ==
                      :-  %vector
                          :~  [%database [~.tas %db1]]
                              [%sys-agent [~.ta '/test-agent']]
                              [%sys-tmsp [~.da ~2000.1.2]]
                              [%data-ship [~.p 0]]
                              [%data-agent [~.ta '/test-agent']]
                              [%data-tmsp [~.da ~2000.1.2]]
                              ==
                      :-  %vector
                          :~  [%database [~.tas %db1]]
                              [%sys-agent [~.ta '/test-agent']]
                              [%sys-tmsp [~.da ~2000.1.2]]
                              [%data-ship [~.p 0]]
                              [%data-agent [~.ta '/test-agent']]
                              [%data-tmsp [~.da ~2000.1.3]]
                              ==
                      :-  %vector
                          :~  [%database [~.tas %db2]]
                              [%sys-agent [~.ta '/test-agent']]
                              [%sys-tmsp [~.da ~2000.1.4]]
                              [%data-ship [~.p 0]]
                              [%data-agent [~.ta '/test-agent']]
                              [%data-tmsp [~.da ~2000.1.4]]
                              ==
                      :-  %vector
                          :~  [%database [~.tas %sys]]
                              [%sys-agent [~.ta '/test-agent']]
                              [%sys-tmsp [~.da ~2000.1.1]]
                              [%data-ship [~.p 0]]
                              [%data-agent [~.ta '/test-agent']]
                              [%data-tmsp [~.da ~2000.1.1]]
                              ==
                      ==
              [%server-time ~2000.1.7]
              [%relation-name 'sys.sys.databases']
              [%schema-time ~2000.1.1]
              [%data-time ~2000.1.4]
              [%vector-count 5]
              ==
      ==
::
::  sys.databases after DROP TABLE FORCE
++  test-sys-databases-02  ::  DROP TABLE
  =|  run=@ud
  %-  exec-5-1-ordered
  :*  run
      [~2000.1.1 %sys "CREATE DATABASE db1"]
      ::
      :+  ~2000.1.2
          %db1
          "CREATE TABLE db1..my-table (col1 @t) PRIMARY KEY (col1)"
      ::
      [~2000.1.3 %db1 "INSERT INTO db1..my-table (col1) VALUES ('cord')"]
      ::
      [~2000.1.4 %sys "CREATE DATABASE db2"]
      ::
      :+  ~2000.1.5
          %db1
          "CREATE TABLE db2..my-table (col1 @t) PRIMARY KEY (col1)"
      ::
      [~2000.1.6 %db1 "DROP TABLE FORCE db1..my-table"]
      ::
      [~2000.1.7 %db1 "FROM sys.sys.databases SELECT *"]
      ::
      :-  %results
          :~  [%action 'SELECT']
              :-  %result-set
                  :~  :-  %vector
                          :~  [%database [~.tas %db1]]
                              [%sys-agent [~.ta '/test-agent']]
                              [%sys-tmsp [~.da ~2000.1.1]]
                              [%data-ship [~.p 0]]
                              [%data-agent [~.ta '/test-agent']]
                              [%data-tmsp [~.da ~2000.1.1]]
                              ==
                      :-  %vector
                          :~  [%database [~.tas %db1]]
                              [%sys-agent [~.ta '/test-agent']]
                              [%sys-tmsp [~.da ~2000.1.2]]
                              [%data-ship [~.p 0]]
                              [%data-agent [~.ta '/test-agent']]
                              [%data-tmsp [~.da ~2000.1.2]]
                              ==
                      :-  %vector
                          :~  [%database [~.tas %db1]]
                              [%sys-agent [~.ta '/test-agent']]
                              [%sys-tmsp [~.da ~2000.1.2]]
                              [%data-ship [~.p 0]]
                              [%data-agent [~.ta '/test-agent']]
                              [%data-tmsp [~.da ~2000.1.3]]
                              ==
                      :-  %vector
                          :~  [%database [~.tas %db1]]
                              [%sys-agent [~.ta '/test-agent']]
                              [%sys-tmsp [~.da ~2000.1.6]]
                              [%data-ship [~.p 0]]
                              [%data-agent [~.ta '/test-agent']]
                              [%data-tmsp [~.da ~2000.1.6]]
                              ==
                      :-  %vector
                          :~  [%database [~.tas %db2]]
                              [%sys-agent [~.ta '/test-agent']]
                              [%sys-tmsp [~.da ~2000.1.4]]
                              [%data-ship [~.p 0]]
                              [%data-agent [~.ta '/test-agent']]
                              [%data-tmsp [~.da ~2000.1.4]]
                              ==
                      :-  %vector
                          :~  [%database [~.tas %db2]]
                              [%sys-agent [~.ta '/test-agent']]
                              [%sys-tmsp [~.da ~2000.1.5]]
                              [%data-ship [~.p 0]]
                              [%data-agent [~.ta '/test-agent']]
                              [%data-tmsp [~.da ~2000.1.5]]
                              ==
                      :-  %vector
                          :~  [%database [~.tas %sys]]
                              [%sys-agent [~.ta '/test-agent']]
                              [%sys-tmsp [~.da ~2000.1.1]]
                              [%data-ship [~.p 0]]
                              [%data-agent [~.ta '/test-agent']]
                              [%data-tmsp [~.da ~2000.1.1]]
                              ==
                      ==
              [%server-time ~2000.1.7]
              [%relation-name 'sys.sys.databases']
              [%schema-time ~2000.1.1]
              [%data-time ~2000.1.6]
              [%vector-count 7]
              ==
      ==
::
::  sys.databases after DROP DATABASE FORCE, now and AS OF
++  test-sys-databases-03  ::  DROP DATABASE not idempotent
  =|  run=@ud
  %-  exec-5-2-68-ordered
  :*  run
      [~2000.1.1 %sys "CREATE DATABASE db1"]
      ::
      :+  ~2000.1.2
          %db1
          "CREATE TABLE db1..my-table (col1 @t) PRIMARY KEY (col1)"
      ::
      [~2000.1.3 %db1 "INSERT INTO db1..my-table (col1) VALUES ('cord')"]
      ::
      [~2000.1.4 %sys "CREATE DATABASE db2"]
      ::
      :+  ~2000.1.5
          %db1
          "CREATE TABLE db2..my-table (col1 @t) PRIMARY KEY (col1)"
      ::
      [~2000.1.6 %db1 "FROM sys.sys.databases SELECT *"]
      ::
      [~2000.1.7 %db1 "DROP DATABASE FORCE db1"]
      ::
      :+  ~2000.1.8
          %db1
          "FROM sys.sys.databases AS OF ~2000.1.6 SELECT *"
      ::
      :-  %results
          :~  [%action 'SELECT']
              :-  %result-set
                  :~  :-  %vector
                          :~  [%database [~.tas %db1]]
                              [%sys-agent [~.ta '/test-agent']]
                              [%sys-tmsp [~.da ~2000.1.1]]
                              [%data-ship [~.p 0]]
                              [%data-agent [~.ta '/test-agent']]
                              [%data-tmsp [~.da ~2000.1.1]]
                              ==
                      :-  %vector
                          :~  [%database [~.tas %db1]]
                              [%sys-agent [~.ta '/test-agent']]
                              [%sys-tmsp [~.da ~2000.1.2]]
                              [%data-ship [~.p 0]]
                              [%data-agent [~.ta '/test-agent']]
                              [%data-tmsp [~.da ~2000.1.2]]
                              ==
                      :-  %vector
                          :~  [%database [~.tas %db1]]
                              [%sys-agent [~.ta '/test-agent']]
                              [%sys-tmsp [~.da ~2000.1.2]]
                              [%data-ship [~.p 0]]
                              [%data-agent [~.ta '/test-agent']]
                              [%data-tmsp [~.da ~2000.1.3]]
                              ==
                      :-  %vector
                          :~  [%database [~.tas %db2]]
                              [%sys-agent [~.ta '/test-agent']]
                              [%sys-tmsp [~.da ~2000.1.4]]
                              [%data-ship [~.p 0]]
                              [%data-agent [~.ta '/test-agent']]
                              [%data-tmsp [~.da ~2000.1.4]]
                              ==
                      :-  %vector
                          :~  [%database [~.tas %db2]]
                              [%sys-agent [~.ta '/test-agent']]
                              [%sys-tmsp [~.da ~2000.1.5]]
                              [%data-ship [~.p 0]]
                              [%data-agent [~.ta '/test-agent']]
                              [%data-tmsp [~.da ~2000.1.5]]
                              ==
                      :-  %vector
                          :~  [%database [~.tas %sys]]
                              [%sys-agent [~.ta '/test-agent']]
                              [%sys-tmsp [~.da ~2000.1.1]]
                              [%data-ship [~.p 0]]
                              [%data-agent [~.ta '/test-agent']]
                              [%data-tmsp [~.da ~2000.1.1]]
                              ==
                      ==
              [%server-time ~2000.1.6]
              [%relation-name 'sys.sys.databases']
              [%schema-time ~2000.1.1]
              [%data-time ~2000.1.5]
              [%vector-count 6]
              ==
      ::
      :-  %results
          :~  [%action 'SELECT']
              :-  %result-set
                  :~  :-  %vector
                          :~  [%database [~.tas %db2]]
                              [%sys-agent [~.ta '/test-agent']]
                              [%sys-tmsp [~.da ~2000.1.4]]
                              [%data-ship [~.p 0]]
                              [%data-agent [~.ta '/test-agent']]
                              [%data-tmsp [~.da ~2000.1.4]]
                              ==
                      :-  %vector
                          :~  [%database [~.tas %db2]]
                              [%sys-agent [~.ta '/test-agent']]
                              [%sys-tmsp [~.da ~2000.1.5]]
                              [%data-ship [~.p 0]]
                              [%data-agent [~.ta '/test-agent']]
                              [%data-tmsp [~.da ~2000.1.5]]
                              ==
                      :-  %vector
                          :~  [%database [~.tas %sys]]
                              [%sys-agent [~.ta '/test-agent']]
                              [%sys-tmsp [~.da ~2000.1.1]]
                              [%data-ship [~.p 0]]
                              [%data-agent [~.ta '/test-agent']]
                              [%data-tmsp [~.da ~2000.1.1]]
                              ==
                      ==
              [%server-time ~2000.1.8]
              [%relation-name 'sys.sys.databases']
              [%schema-time ~2000.1.1]
              [%data-time ~2000.1.5]
              [%vector-count 3]
              ==
      ==
::
::  sys.databases after TRUNCATE TABLE in the first database
++  test-sys-databases-04  ::  TRUNCATE TABLE (data present)
  =|  run=@ud
  %-  exec-5-1-ordered
  :*  run
      [~2000.1.1 %sys "CREATE DATABASE db1"]
      ::
      :+  ~2000.1.2
          %db1
          "CREATE TABLE db1..my-table (col1 @t) PRIMARY KEY (col1)"
      ::
      [~2000.1.3 %db1 "INSERT INTO db1..my-table (col1) VALUES ('cord')"]
      ::
      [~2000.1.4 %sys "CREATE DATABASE db2"]
      ::
      :+  ~2000.1.5
          %db1
          "CREATE TABLE db2..my-table (col1 @t) PRIMARY KEY (col1)"
      ::
      [~2000.1.6 %db1 "TRUNCATE TABLE db1..my-table"]
      ::
      [~2000.1.7 %db1 "FROM sys.sys.databases SELECT *"]
      ::
      :-  %results
          :~  [%action 'SELECT']
              :-  %result-set
                  :~  :-  %vector
                          :~  [%database [~.tas %db1]]
                              [%sys-agent [~.ta '/test-agent']]
                              [%sys-tmsp [~.da ~2000.1.1]]
                              [%data-ship [~.p 0]]
                              [%data-agent [~.ta '/test-agent']]
                              [%data-tmsp [~.da ~2000.1.1]]
                              ==
                      :-  %vector
                          :~  [%database [~.tas %db1]]
                              [%sys-agent [~.ta '/test-agent']]
                              [%sys-tmsp [~.da ~2000.1.2]]
                              [%data-ship [~.p 0]]
                              [%data-agent [~.ta '/test-agent']]
                              [%data-tmsp [~.da ~2000.1.2]]
                              ==
                      :-  %vector
                          :~  [%database [~.tas %db1]]
                              [%sys-agent [~.ta '/test-agent']]
                              [%sys-tmsp [~.da ~2000.1.2]]
                              [%data-ship [~.p 0]]
                              [%data-agent [~.ta '/test-agent']]
                              [%data-tmsp [~.da ~2000.1.3]]
                              ==
                      :-  %vector
                          :~  [%database [~.tas %db1]]
                              [%sys-agent [~.ta '/test-agent']]
                              [%sys-tmsp [~.da ~2000.1.2]]
                              [%data-ship [~.p 0]]
                              [%data-agent [~.ta '/test-agent']]
                              [%data-tmsp [~.da ~2000.1.6]]
                              ==
                      :-  %vector
                          :~  [%database [~.tas %db2]]
                              [%sys-agent [~.ta '/test-agent']]
                              [%sys-tmsp [~.da ~2000.1.4]]
                              [%data-ship [~.p 0]]
                              [%data-agent [~.ta '/test-agent']]
                              [%data-tmsp [~.da ~2000.1.4]]
                              ==
                      :-  %vector
                          :~  [%database [~.tas %db2]]
                              [%sys-agent [~.ta '/test-agent']]
                              [%sys-tmsp [~.da ~2000.1.5]]
                              [%data-ship [~.p 0]]
                              [%data-agent [~.ta '/test-agent']]
                              [%data-tmsp [~.da ~2000.1.5]]
                              ==
                      :-  %vector
                          :~  [%database [~.tas %sys]]
                              [%sys-agent [~.ta '/test-agent']]
                              [%sys-tmsp [~.da ~2000.1.1]]
                              [%data-ship [~.p 0]]
                              [%data-agent [~.ta '/test-agent']]
                              [%data-tmsp [~.da ~2000.1.1]]
                              ==
                      ==
              [%server-time ~2000.1.7]
              [%relation-name 'sys.sys.databases']
              [%schema-time ~2000.1.1]
              [%data-time ~2000.1.6]
              [%vector-count 7]
              ==
      ==
::
::  sys.databases after TRUNCATE TABLE in the second database
++  test-sys-databases-05  ::  TRUNCATE TABLE (no data present)
  =|  run=@ud
  %-  exec-5-1-ordered
  :*  run
      [~2000.1.1 %sys "CREATE DATABASE db1"]
      ::
      :+  ~2000.1.2
          %db1
          "CREATE TABLE db1..my-table (col1 @t) PRIMARY KEY (col1)"
      ::
      [~2000.1.3 %db1 "INSERT INTO db1..my-table (col1) VALUES ('cord')"]
      ::
      [~2000.1.4 %sys "CREATE DATABASE db2"]
      ::
      :+  ~2000.1.5
          %db1
          "CREATE TABLE db2..my-table (col1 @t) PRIMARY KEY (col1)"
      ::
      [~2000.1.6 %db1 "TRUNCATE TABLE db2..my-table"]
      ::
      [~2000.1.7 %db1 "FROM sys.sys.databases SELECT *"]
      ::
      :-  %results
          :~  [%action 'SELECT']
              :-  %result-set
                  :~  :-  %vector
                          :~  [%database [~.tas %db1]]
                              [%sys-agent [~.ta '/test-agent']]
                              [%sys-tmsp [~.da ~2000.1.1]]
                              [%data-ship [~.p 0]]
                              [%data-agent [~.ta '/test-agent']]
                              [%data-tmsp [~.da ~2000.1.1]]
                              ==
                      :-  %vector
                          :~  [%database [~.tas %db1]]
                              [%sys-agent [~.ta '/test-agent']]
                              [%sys-tmsp [~.da ~2000.1.2]]
                              [%data-ship [~.p 0]]
                              [%data-agent [~.ta '/test-agent']]
                              [%data-tmsp [~.da ~2000.1.2]]
                              ==
                      :-  %vector
                          :~  [%database [~.tas %db1]]
                              [%sys-agent [~.ta '/test-agent']]
                              [%sys-tmsp [~.da ~2000.1.2]]
                              [%data-ship [~.p 0]]
                              [%data-agent [~.ta '/test-agent']]
                              [%data-tmsp [~.da ~2000.1.3]]
                              ==
                      :-  %vector
                          :~  [%database [~.tas %db2]]
                              [%sys-agent [~.ta '/test-agent']]
                              [%sys-tmsp [~.da ~2000.1.4]]
                              [%data-ship [~.p 0]]
                              [%data-agent [~.ta '/test-agent']]
                              [%data-tmsp [~.da ~2000.1.4]]
                              ==
                      :-  %vector
                          :~  [%database [~.tas %db2]]
                              [%sys-agent [~.ta '/test-agent']]
                              [%sys-tmsp [~.da ~2000.1.5]]
                              [%data-ship [~.p 0]]
                              [%data-agent [~.ta '/test-agent']]
                              [%data-tmsp [~.da ~2000.1.5]]
                              ==
                      :-  %vector
                          :~  [%database [~.tas %sys]]
                              [%sys-agent [~.ta '/test-agent']]
                              [%sys-tmsp [~.da ~2000.1.1]]
                              [%data-ship [~.p 0]]
                              [%data-agent [~.ta '/test-agent']]
                              [%data-tmsp [~.da ~2000.1.1]]
                              ==
                      ==
              [%server-time ~2000.1.7]
              [%relation-name 'sys.sys.databases']
              [%schema-time ~2000.1.1]
              [%data-time ~2000.1.5]
              [%vector-count 6]
              ==
      ==
::
::  sys.databases of a single user database
++  test-sys-databases-06  ::  INSERT
  =|  run=@ud
  %-  exec-2-1-ordered
  :*  run
      [~2000.1.1 %sys "CREATE DATABASE db1"]
      ::
      :+  ~2000.1.2
          %db1
          "CREATE TABLE db1..my-table (col1 @t) PRIMARY KEY (col1)"
      ::
      [~2000.1.3 %db1 "INSERT INTO db1..my-table (col1) VALUES ('cord')"]
      ::
      [~2000.1.7 %db1 "FROM sys.sys.databases SELECT *"]
      ::
      :-  %results
          :~  [%action 'SELECT']
              :-  %result-set
                  :~  :-  %vector
                          :~  [%database [~.tas %db1]]
                              [%sys-agent [~.ta '/test-agent']]
                              [%sys-tmsp [~.da ~2000.1.1]]
                              [%data-ship [~.p 0]]
                              [%data-agent [~.ta '/test-agent']]
                              [%data-tmsp [~.da ~2000.1.1]]
                              ==
                      :-  %vector
                          :~  [%database [~.tas %db1]]
                              [%sys-agent [~.ta '/test-agent']]
                              [%sys-tmsp [~.da ~2000.1.2]]
                              [%data-ship [~.p 0]]
                              [%data-agent [~.ta '/test-agent']]
                              [%data-tmsp [~.da ~2000.1.2]]
                              ==
                      :-  %vector
                          :~  [%database [~.tas %db1]]
                              [%sys-agent [~.ta '/test-agent']]
                              [%sys-tmsp [~.da ~2000.1.2]]
                              [%data-ship [~.p 0]]
                              [%data-agent [~.ta '/test-agent']]
                              [%data-tmsp [~.da ~2000.1.3]]
                              ==
                      :-  %vector
                          :~  [%database [~.tas %sys]]
                              [%sys-agent [~.ta '/test-agent']]
                              [%sys-tmsp [~.da ~2000.1.1]]
                              [%data-ship [~.p 0]]
                              [%data-agent [~.ta '/test-agent']]
                              [%data-tmsp [~.da ~2000.1.1]]
                              ==
                      ==
              [%server-time ~2000.1.7]
              [%relation-name 'sys.sys.databases']
              [%schema-time ~2000.1.1]
              [%data-time ~2000.1.3]
              [%vector-count 4]
              ==
      ==
::
::  sys.namespaces
::
::  Test Cases: CREATE or DROP NAMESPACE
::
::  sys.namespaces now and AS OF before CREATE NAMESPACE
++  test-sys-namespaces-01
  =|  run=@ud
  %-  exec-1-2-ordered
  :*  run
      [~2000.1.1 %sys "CREATE DATABASE db1 AS OF ~2000.1.1"]
      ::
      :+  ~2000.1.2
          %db1
          "CREATE NAMESPACE ns1 AS OF ~2000.1.2"
      ::
      [~2000.1.2 %db1 "FROM sys.namespaces SELECT *"]
      ::
      :+  ~2000.1.3
          %db1
          "FROM sys.namespaces AS OF ~2000.1.1..1.1.1 SELECT *"
      ::
      :-  %results
          :~  [%action 'SELECT']
              :-  %result-set
                  :~  :-  %vector
                          :~  [%namespace [~.tas %dbo]]
                              [%tmsp [~.da ~2000.1.1]]
                              ==
                      :-  %vector
                          :~  [%namespace [~.tas %ns1]]
                              [%tmsp [~.da ~2000.1.2]]
                              ==
                      :-  %vector
                          :~  [%namespace [~.tas %sys]]
                              [%tmsp [~.da ~2000.1.1]]
                              ==
                      ==
              [%server-time ~2000.1.2]
              [%relation-name 'db1.sys.namespaces']
              [%schema-time ~2000.1.2]
              [%data-time ~2000.1.2]
              [%vector-count 3]
              ==
      ::
      :-  %results
          :~  [%action 'SELECT']
              :-  %result-set
                  :~  :-  %vector
                          :~  [%namespace [~.tas %dbo]]
                              [%tmsp [~.da ~2000.1.1]]
                              ==
                      :-  %vector
                          :~  [%namespace [~.tas %sys]]
                              [%tmsp [~.da ~2000.1.1]]
                              ==
                      ==
              [%server-time ~2000.1.3]
              [%relation-name 'db1.sys.namespaces']
              [%schema-time ~2000.1.1]
              [%data-time ~2000.1.1]
              [%vector-count 2]
              ==
      ==
::
::  sys.namespaces of another database
++  test-sys-namespaces-02
  =|  run=@ud
  %-  exec-2-1-ordered
  :*  run
      [~1999.12.31 %sys "CREATE DATABASE db1"]
      ::
      [~2000.1.1 %sys "CREATE DATABASE db2"]
      ::
      :+  ~2000.1.2
          %db2
          "CREATE NAMESPACE ns1"
      ::
      [~2000.1.2 %db1 "FROM db2.sys.namespaces SELECT *"]
      ::
      :-  %results
          :~  [%action 'SELECT']
              :-  %result-set
                  :~  :-  %vector
                          :~  [%namespace [~.tas %dbo]]
                              [%tmsp [~.da ~2000.1.1]]
                              ==
                      :-  %vector
                          :~  [%namespace [~.tas %ns1]]
                              [%tmsp [~.da ~2000.1.2]]
                              ==
                      :-  %vector
                          :~  [%namespace [~.tas %sys]]
                              [%tmsp [~.da ~2000.1.1]]
                              ==
                      ==
              [%server-time ~2000.1.2]
              [%relation-name 'db2.sys.namespaces']
              [%schema-time ~2000.1.2]
              [%data-time ~2000.1.2]
              [%vector-count 3]
              ==
      ==
::
::  sys.tables and sys.table-keys
::
::  Test Cases: CREATE, ALTER, DROP TABLE
::              INSERT, DELETE
::              TRUNCATE TABLE (data present/not present)
::
::  sys.tables and sys.table-keys, now and AS OF
++  test-sys-tables-and-keys-01  ::  CREATE TABLE
  =|  run=@ud
  %-  exec-6-4-ordered
  :*  run
      [~2000.1.1 %sys "CREATE DATABASE db1"]
      ::
      :+  ~2000.1.2
          %db1
          "CREATE TABLE db1..my-table (col1 @t, col2 @t) ".
          "PRIMARY KEY (col1, col2 DESC)"
      ::
      :+  ~2000.1.3
          %db1
          "INSERT INTO db1..my-table (col1, col2) ".
          "VALUES ('cord', 'cord2')"
      ::
      :+  ~2000.1.4
          %db1
          "CREATE TABLE db1..my-table-2 (col1 @p, col2 @t) ".
          "PRIMARY KEY (col1 desc, col2); ".
          "CREATE TABLE db1..my-table-3 (col1 @p, col2 @t, col3 @ud) ".
          "PRIMARY KEY (col1)"
      ::
      [~2000.1.5 %db1 "CREATE NAMESPACE ref"]
      ::
      :+  ~2000.1.6
          %db1
          "CREATE TABLE db1..my-table-4 (col1 @p, col2 @t, col3 @ud) ".
          "PRIMARY KEY (col1, col3)"
      ::
      :+  ~2000.1.7
          %db1
          "CREATE TABLE db1.ref.my-table-4 (col1 @p, col2 @t, col3 @ud) ".
          "PRIMARY KEY (col1, col3)"
      ::
      [~2000.1.8 %db1 "FROM sys.tables SELECT *"]
      ::
      [~2000.1.9 %db1 "FROM sys.tables AS OF ~2000.1.6 SELECT *"]
      ::
      [~2000.1.8 %db1 "FROM sys.table-keys SELECT *"]
      ::
      [~2000.1.9 %db1 "FROM sys.table-keys AS OF ~2000.1.6 SELECT *"]
      ::
      :-  %results
          :~  [%action 'SELECT']
              :-  %result-set
                  :~  :-  %vector
                          :~  [%namespace [~.tas %dbo]]
                              [%name [~.tas %my-table]]
                              [%agent [~.ta '/test-agent']]
                              [%tmsp [~.da ~2000.1.2]]
                              [%row-count [~.ud 1]]
                              ==
                      :-  %vector
                          :~  [%namespace [~.tas %dbo]]
                              [%name [~.tas %my-table-2]]
                              [%agent [~.ta '/test-agent']]
                              [%tmsp [~.da ~2000.1.4]]
                              [%row-count [~.ud 0]]
                              ==
                      :-  %vector
                          :~  [%namespace [~.tas %dbo]]
                              [%name [~.tas %my-table-3]]
                              [%agent [~.ta '/test-agent']]
                              [%tmsp [~.da ~2000.1.4]]
                              [%row-count [~.ud 0]]
                              ==
                      :-  %vector
                          :~  [%namespace [~.tas %dbo]]
                              [%name [~.tas %my-table-4]]
                              [%agent [~.ta '/test-agent']]
                              [%tmsp [~.da ~2000.1.6]]
                              [%row-count [~.ud 0]]
                              ==
                      :-  %vector
                          :~  [%namespace [~.tas %ref]]
                              [%name [~.tas %my-table-4]]
                              [%agent [~.ta '/test-agent']]
                              [%tmsp [~.da ~2000.1.7]]
                              [%row-count [~.ud 0]]
                              ==
                      ==
              [%server-time ~2000.1.8]
              [%relation-name 'db1.sys.tables']
              [%schema-time ~2000.1.7]
              [%data-time ~2000.1.7]
              [%vector-count 5]
              ==
      ::
      :-  %results
          :~  [%action 'SELECT']
              :-  %result-set
                  :~  :-  %vector
                          :~  [%namespace [~.tas %dbo]]
                              [%name [~.tas %my-table]]
                              [%agent [~.ta '/test-agent']]
                              [%tmsp [~.da ~2000.1.2]]
                              [%row-count [~.ud 1]]
                              ==
                      :-  %vector
                          :~  [%namespace [~.tas %dbo]]
                              [%name [~.tas %my-table-2]]
                              [%agent [~.ta '/test-agent']]
                              [%tmsp [~.da ~2000.1.4]]
                              [%row-count [~.ud 0]]
                              ==
                      :-  %vector
                          :~  [%namespace [~.tas %dbo]]
                              [%name [~.tas %my-table-3]]
                              [%agent [~.ta '/test-agent']]
                              [%tmsp [~.da ~2000.1.4]]
                              [%row-count [~.ud 0]]
                              ==
                      :-  %vector
                          :~  [%namespace [~.tas %dbo]]
                              [%name [~.tas %my-table-4]]
                              [%agent [~.ta '/test-agent']]
                              [%tmsp [~.da ~2000.1.6]]
                              [%row-count [~.ud 0]]
                              ==
                      ==
              [%server-time ~2000.1.9]
              [%relation-name 'db1.sys.tables']
              [%schema-time ~2000.1.6]
              [%data-time ~2000.1.6]
              [%vector-count 4]
              ==
      ::
      :-  %results
          :~  [%action 'SELECT']
              :-  %result-set
                  :~  :-  %vector
                          :~  [%namespace [~.tas %dbo]]
                              [%name [~.tas %my-table]]
                              [%key-ordinal [~.ud 1]]
                              [%key [~.tas %col1]]
                              [%key-ascending [~.f 0]]
                              ==
                      :-  %vector
                          :~  [%namespace [~.tas %dbo]]
                              [%name [~.tas %my-table]]
                              [%key-ordinal [~.ud 2]]
                              [%key [~.tas %col2]]
                              [%key-ascending [~.f 1]]
                              ==
                      :-  %vector
                          :~  [%namespace [~.tas %dbo]]
                              [%name [~.tas %my-table-2]]
                              [%key-ordinal [~.ud 1]]
                              [%key [~.tas %col1]]
                              [%key-ascending [~.f 1]]
                              ==
                      :-  %vector
                          :~  [%namespace [~.tas %dbo]]
                              [%name [~.tas %my-table-2]]
                              [%key-ordinal [~.ud 2]]
                              [%key [~.tas %col2]]
                              [%key-ascending [~.f 0]]
                              ==
                      :-  %vector
                          :~  [%namespace [~.tas %dbo]]
                              [%name [~.tas %my-table-3]]
                              [%key-ordinal [~.ud 1]]
                              [%key [~.tas %col1]]
                              [%key-ascending [~.f 0]]
                              ==
                      :-  %vector
                          :~  [%namespace [~.tas %dbo]]
                              [%name [~.tas %my-table-4]]
                              [%key-ordinal [~.ud 1]]
                              [%key [~.tas %col1]]
                              [%key-ascending [~.f 0]]
                              ==
                      :-  %vector
                          :~  [%namespace [~.tas %dbo]]
                              [%name [~.tas %my-table-4]]
                              [%key-ordinal [~.ud 2]]
                              [%key [~.tas %col3]]
                              [%key-ascending [~.f 0]]
                              ==
                      :-  %vector
                          :~  [%namespace [~.tas %ref]]
                              [%name [~.tas %my-table-4]]
                              [%key-ordinal [~.ud 1]]
                              [%key [~.tas %col1]]
                              [%key-ascending [~.f 0]]
                              ==
                      :-  %vector
                          :~  [%namespace [~.tas %ref]]
                              [%name [~.tas %my-table-4]]
                              [%key-ordinal [~.ud 2]]
                              [%key [~.tas %col3]]
                              [%key-ascending [~.f 0]]
                              ==
                      ==
              [%server-time ~2000.1.8]
              [%relation-name 'db1.sys.table-keys']
              [%schema-time ~2000.1.7]
              [%data-time ~2000.1.7]
              [%vector-count 9]
              ==
      ::
      :-  %results
          :~  [%action 'SELECT']
              :-  %result-set
                  :~  :-  %vector
                          :~  [%namespace [~.tas %dbo]]
                              [%name [~.tas %my-table]]
                              [%key-ordinal [~.ud 1]]
                              [%key [~.tas %col1]]
                              [%key-ascending [~.f 0]]
                              ==
                      :-  %vector
                          :~  [%namespace [~.tas %dbo]]
                              [%name [~.tas %my-table]]
                              [%key-ordinal [~.ud 2]]
                              [%key [~.tas %col2]]
                              [%key-ascending [~.f 1]]
                              ==
                      :-  %vector
                          :~  [%namespace [~.tas %dbo]]
                              [%name [~.tas %my-table-2]]
                              [%key-ordinal [~.ud 1]]
                              [%key [~.tas %col1]]
                              [%key-ascending [~.f 1]]
                              ==
                      :-  %vector
                          :~  [%namespace [~.tas %dbo]]
                              [%name [~.tas %my-table-2]]
                              [%key-ordinal [~.ud 2]]
                              [%key [~.tas %col2]]
                              [%key-ascending [~.f 0]]
                              ==
                      :-  %vector
                          :~  [%namespace [~.tas %dbo]]
                              [%name [~.tas %my-table-3]]
                              [%key-ordinal [~.ud 1]]
                              [%key [~.tas %col1]]
                              [%key-ascending [~.f 0]]
                              ==
                      :-  %vector
                          :~  [%namespace [~.tas %dbo]]
                              [%name [~.tas %my-table-4]]
                              [%key-ordinal [~.ud 1]]
                              [%key [~.tas %col1]]
                              [%key-ascending [~.f 0]]
                              ==
                      :-  %vector
                          :~  [%namespace [~.tas %dbo]]
                              [%name [~.tas %my-table-4]]
                              [%key-ordinal [~.ud 2]]
                              [%key [~.tas %col3]]
                              [%key-ascending [~.f 0]]
                              ==
                      ==
              [%server-time ~2000.1.9]
              [%relation-name 'db1.sys.table-keys']
              [%schema-time ~2000.1.6]
              [%data-time ~2000.1.6]
              [%vector-count 7]
              ==
      ==
::
::  sys.tables and sys.table-keys after DROP TABLE, now and AS OF
++  test-sys-tables-and-keys-02  ::  INSERT and DROP TABLE
  =|  run=@ud
  %-  exec-7-6-ordered
  :*  run
      [~2000.1.1 %sys "CREATE DATABASE db1"]
      ::
      :+  ~2000.1.2
          %db1
          "CREATE TABLE db1..my-table (col1 @t, col2 @t) ".
          "PRIMARY KEY (col1, col2 DESC)"
      ::
      :+  ~2000.1.3
          %db1
          "INSERT INTO db1..my-table (col1, col2) ".
          "VALUES ('cord', 'cord2')"
      ::
      :+  ~2000.1.4
          %db1
          "CREATE TABLE db1..my-table-2 (col1 @p, col2 @t) ".
          "PRIMARY KEY (col1 desc, col2); ".
          "CREATE TABLE db1..my-table-3 (col1 @p, col2 @t, col3 @ud) ".
          "PRIMARY KEY (col1)"
      ::
      [~2000.1.5 %db1 "CREATE NAMESPACE ref"]
      ::
      :+  ~2000.1.6
          %db1
          "CREATE TABLE db1..my-table-4 (col1 @p, col2 @t, col3 @ud) ".
          "PRIMARY KEY (col1, col3)"
      ::
      :+  ~2000.1.7
          %db1
          "CREATE TABLE db1.ref.my-table-4 (col1 @p, col2 @t, col3 @ud) ".
          "PRIMARY KEY (col1, col3)"
      ::
      [~2000.1.8 %db1 "DROP TABLE db1.ref.my-table-4"]
      ::
      [~2000.1.9 %db1 "FROM sys.tables SELECT *"]
      ::
      [~2000.1.10 %db1 "FROM sys.tables AS OF ~2000.1.7 SELECT *"]
      ::
      [~2000.1.11 %db1 "FROM sys.tables AS OF ~2000.1.2 SELECT *"]
      ::
      [~2000.1.9 %db1 "FROM sys.table-keys SELECT *"]
      ::
      [~2000.1.10 %db1 "FROM sys.table-keys AS OF ~2000.1.7 SELECT *"]
      ::
      [~2000.1.11 %db1 "FROM sys.table-keys AS OF ~2000.1.2 SELECT *"]
      ::
      :-  %results
          :~  [%action 'SELECT']
              :-  %result-set
                  :~  :-  %vector
                          :~  [%namespace [~.tas %dbo]]
                              [%name [~.tas %my-table]]
                              [%agent [~.ta '/test-agent']]
                              [%tmsp [~.da ~2000.1.2]]
                              [%row-count [~.ud 1]]
                              ==
                      :-  %vector
                          :~  [%namespace [~.tas %dbo]]
                              [%name [~.tas %my-table-2]]
                              [%agent [~.ta '/test-agent']]
                              [%tmsp [~.da ~2000.1.4]]
                              [%row-count [~.ud 0]]
                              ==
                      :-  %vector
                          :~  [%namespace [~.tas %dbo]]
                              [%name [~.tas %my-table-3]]
                              [%agent [~.ta '/test-agent']]
                              [%tmsp [~.da ~2000.1.4]]
                              [%row-count [~.ud 0]]
                              ==
                      :-  %vector
                          :~  [%namespace [~.tas %dbo]]
                              [%name [~.tas %my-table-4]]
                              [%agent [~.ta '/test-agent']]
                              [%tmsp [~.da ~2000.1.6]]
                              [%row-count [~.ud 0]]
                              ==
                      ==
              [%server-time ~2000.1.9]
              [%relation-name 'db1.sys.tables']
              [%schema-time ~2000.1.8]
              [%data-time ~2000.1.8]
              [%vector-count 4]
              ==
      ::
      :-  %results
          :~  [%action 'SELECT']
              :-  %result-set
                  :~  :-  %vector
                          :~  [%namespace [~.tas %dbo]]
                              [%name [~.tas %my-table]]
                              [%agent [~.ta '/test-agent']]
                              [%tmsp [~.da ~2000.1.2]]
                              [%row-count [~.ud 1]]
                              ==
                      :-  %vector
                          :~  [%namespace [~.tas %dbo]]
                              [%name [~.tas %my-table-2]]
                              [%agent [~.ta '/test-agent']]
                              [%tmsp [~.da ~2000.1.4]]
                              [%row-count [~.ud 0]]
                              ==
                      :-  %vector
                          :~  [%namespace [~.tas %dbo]]
                              [%name [~.tas %my-table-3]]
                              [%agent [~.ta '/test-agent']]
                              [%tmsp [~.da ~2000.1.4]]
                              [%row-count [~.ud 0]]
                              ==
                      :-  %vector
                          :~  [%namespace [~.tas %dbo]]
                              [%name [~.tas %my-table-4]]
                              [%agent [~.ta '/test-agent']]
                              [%tmsp [~.da ~2000.1.6]]
                              [%row-count [~.ud 0]]
                              ==
                      :-  %vector
                          :~  [%namespace [~.tas %ref]]
                              [%name [~.tas %my-table-4]]
                              [%agent [~.ta '/test-agent']]
                              [%tmsp [~.da ~2000.1.7]]
                              [%row-count [~.ud 0]]
                              ==
                      ==
              [%server-time ~2000.1.10]
              [%relation-name 'db1.sys.tables']
              [%schema-time ~2000.1.7]
              [%data-time ~2000.1.7]
              [%vector-count 5]
              ==
      ::
      :-  %results
          :~  [%action 'SELECT']
              :-  %result-set
                  :~  :-  %vector
                          :~  [%namespace [~.tas %dbo]]
                              [%name [~.tas %my-table]]
                              [%agent [~.ta '/test-agent']]
                              [%tmsp [~.da ~2000.1.2]]
                              [%row-count [~.ud 0]]
                              ==
                      ==
              [%server-time ~2000.1.11]
              [%relation-name 'db1.sys.tables']
              [%schema-time ~2000.1.2]
              [%data-time ~2000.1.2]
              [%vector-count 1]
              ==
      ::
      :-  %results
          :~  [%action 'SELECT']
              :-  %result-set
                  :~  :-  %vector
                          :~  [%namespace [~.tas %dbo]]
                              [%name [~.tas %my-table]]
                              [%key-ordinal [~.ud 1]]
                              [%key [~.tas %col1]]
                              [%key-ascending [~.f 0]]
                              ==
                      :-  %vector
                          :~  [%namespace [~.tas %dbo]]
                              [%name [~.tas %my-table]]
                              [%key-ordinal [~.ud 2]]
                              [%key [~.tas %col2]]
                              [%key-ascending [~.f 1]]
                              ==
                      :-  %vector
                          :~  [%namespace [~.tas %dbo]]
                              [%name [~.tas %my-table-2]]
                              [%key-ordinal [~.ud 1]]
                              [%key [~.tas %col1]]
                              [%key-ascending [~.f 1]]
                              ==
                      :-  %vector
                          :~  [%namespace [~.tas %dbo]]
                              [%name [~.tas %my-table-2]]
                              [%key-ordinal [~.ud 2]]
                              [%key [~.tas %col2]]
                              [%key-ascending [~.f 0]]
                              ==
                      :-  %vector
                          :~  [%namespace [~.tas %dbo]]
                              [%name [~.tas %my-table-3]]
                              [%key-ordinal [~.ud 1]]
                              [%key [~.tas %col1]]
                              [%key-ascending [~.f 0]]
                              ==
                      :-  %vector
                          :~  [%namespace [~.tas %dbo]]
                              [%name [~.tas %my-table-4]]
                              [%key-ordinal [~.ud 1]]
                              [%key [~.tas %col1]]
                              [%key-ascending [~.f 0]]
                              ==
                      :-  %vector
                          :~  [%namespace [~.tas %dbo]]
                              [%name [~.tas %my-table-4]]
                              [%key-ordinal [~.ud 2]]
                              [%key [~.tas %col3]]
                              [%key-ascending [~.f 0]]
                              ==
                      ==
              [%server-time ~2000.1.9]
              [%relation-name 'db1.sys.table-keys']
              [%schema-time ~2000.1.8]
              [%data-time ~2000.1.8]
              [%vector-count 7]
              ==
      ::
      :-  %results
          :~  [%action 'SELECT']
              :-  %result-set
                  :~  :-  %vector
                          :~  [%namespace [~.tas %dbo]]
                              [%name [~.tas %my-table]]
                              [%key-ordinal [~.ud 1]]
                              [%key [~.tas %col1]]
                              [%key-ascending [~.f 0]]
                              ==
                      :-  %vector
                          :~  [%namespace [~.tas %dbo]]
                              [%name [~.tas %my-table]]
                              [%key-ordinal [~.ud 2]]
                              [%key [~.tas %col2]]
                              [%key-ascending [~.f 1]]
                              ==
                      :-  %vector
                          :~  [%namespace [~.tas %dbo]]
                              [%name [~.tas %my-table-2]]
                              [%key-ordinal [~.ud 1]]
                              [%key [~.tas %col1]]
                              [%key-ascending [~.f 1]]
                              ==
                      :-  %vector
                          :~  [%namespace [~.tas %dbo]]
                              [%name [~.tas %my-table-2]]
                              [%key-ordinal [~.ud 2]]
                              [%key [~.tas %col2]]
                              [%key-ascending [~.f 0]]
                              ==
                      :-  %vector
                          :~  [%namespace [~.tas %dbo]]
                              [%name [~.tas %my-table-3]]
                              [%key-ordinal [~.ud 1]]
                              [%key [~.tas %col1]]
                              [%key-ascending [~.f 0]]
                              ==
                      :-  %vector
                          :~  [%namespace [~.tas %dbo]]
                              [%name [~.tas %my-table-4]]
                              [%key-ordinal [~.ud 1]]
                              [%key [~.tas %col1]]
                              [%key-ascending [~.f 0]]
                              ==
                      :-  %vector
                          :~  [%namespace [~.tas %dbo]]
                              [%name [~.tas %my-table-4]]
                              [%key-ordinal [~.ud 2]]
                              [%key [~.tas %col3]]
                              [%key-ascending [~.f 0]]
                              ==
                      :-  %vector
                          :~  [%namespace [~.tas %ref]]
                              [%name [~.tas %my-table-4]]
                              [%key-ordinal [~.ud 1]]
                              [%key [~.tas %col1]]
                              [%key-ascending [~.f 0]]
                              ==
                      :-  %vector
                          :~  [%namespace [~.tas %ref]]
                              [%name [~.tas %my-table-4]]
                              [%key-ordinal [~.ud 2]]
                              [%key [~.tas %col3]]
                              [%key-ascending [~.f 0]]
                              ==
                      ==
              [%server-time ~2000.1.10]
              [%relation-name 'db1.sys.table-keys']
              [%schema-time ~2000.1.7]
              [%data-time ~2000.1.7]
              [%vector-count 9]
              ==
      ::
      :-  %results
          :~  [%action 'SELECT']
              :-  %result-set
                  :~  :-  %vector
                          :~  [%namespace [~.tas %dbo]]
                              [%name [~.tas %my-table]]
                              [%key-ordinal [~.ud 1]]
                              [%key [~.tas %col1]]
                              [%key-ascending [~.f 0]]
                          ==
                  :-  %vector
                      :~  [%namespace [~.tas %dbo]]
                          [%name [~.tas %my-table]]
                          [%key-ordinal [~.ud 2]]
                          [%key [~.tas %col2]]
                          [%key-ascending [~.f 1]]
                          ==
                  ==
          [%server-time ~2000.1.11]
          [%relation-name 'db1.sys.table-keys']
          [%schema-time ~2000.1.2]
          [%data-time ~2000.1.2]
          [%vector-count 2]
          ==
  ==
::
::  sys.tables and sys.table-keys after TRUNCATE TABLE
++  test-sys-tables-and-keys-03  ::  TRUNCATE TABLE  (data present)
  =|  run=@ud
  %-  exec-7-2-ordered
  :*  run
      [~2000.1.1 %sys "CREATE DATABASE db1"]
      ::
      :+  ~2000.1.2
          %db1
          "CREATE TABLE db1..my-table (col1 @t, col2 @t) ".
          "PRIMARY KEY (col1, col2 DESC)"
      ::
      :+  ~2000.1.3
          %db1
          "INSERT INTO db1..my-table (col1, col2) ".
          "VALUES ('cord', 'cord2')"
      ::
      :+  ~2000.1.4
          %db1
          "CREATE TABLE db1..my-table-2 (col1 @p, col2 @t) ".
          "PRIMARY KEY (col1 desc, col2); ".
          "CREATE TABLE db1..my-table-3 (col1 @p, col2 @t, col3 @ud) ".
          "PRIMARY KEY (col1)"
      ::
      [~2000.1.5 %db1 "CREATE NAMESPACE ref"]
      ::
      :+  ~2000.1.6
          %db1
          "CREATE TABLE db1..my-table-4 (col1 @p, col2 @t, col3 @ud) ".
          "PRIMARY KEY (col1, col3)"
      ::
      :+  ~2000.1.7
          %db1
          "CREATE TABLE db1.ref.my-table-4 (col1 @p, col2 @t, col3 @ud) ".
          "PRIMARY KEY (col1, col3)"
      ::
      [~2000.1.8 %db1 "TRUNCATE TABLE db1..my-table"]
      ::
      [~2000.1.9 %db1 "FROM sys.tables SELECT *"]
      ::
      [~2000.1.9 %db1 "FROM sys.table-keys SELECT *"]
      ::
      :-  %results
          :~  [%action 'SELECT']
              :-  %result-set
                  :~  :-  %vector
                          :~  [%namespace [~.tas %dbo]]
                              [%name [~.tas %my-table]]
                              [%agent [~.ta '/test-agent']]
                              [%tmsp [~.da ~2000.1.2]]
                              [%row-count [~.ud 0]]
                              ==
                      :-  %vector
                          :~  [%namespace [~.tas %dbo]]
                              [%name [~.tas %my-table-2]]
                              [%agent [~.ta '/test-agent']]
                              [%tmsp [~.da ~2000.1.4]]
                              [%row-count [~.ud 0]]
                              ==
                      :-  %vector
                          :~  [%namespace [~.tas %dbo]]
                              [%name [~.tas %my-table-3]]
                              [%agent [~.ta '/test-agent']]
                              [%tmsp [~.da ~2000.1.4]]
                              [%row-count [~.ud 0]]
                              ==
                      :-  %vector
                          :~  [%namespace [~.tas %dbo]]
                              [%name [~.tas %my-table-4]]
                              [%agent [~.ta '/test-agent']]
                              [%tmsp [~.da ~2000.1.6]]
                              [%row-count [~.ud 0]]
                              ==
                      :-  %vector
                          :~  [%namespace [~.tas %ref]]
                              [%name [~.tas %my-table-4]]
                              [%agent [~.ta '/test-agent']]
                              [%tmsp [~.da ~2000.1.7]]
                              [%row-count [~.ud 0]]
                              ==
                      ==
              [%server-time ~2000.1.9]
              [%relation-name 'db1.sys.tables']
              [%schema-time ~2000.1.7]
              [%data-time ~2000.1.8]
              [%vector-count 5]
              ==
      ::
      :-  %results
          :~  [%action 'SELECT']
              :-  %result-set
                  :~  :-  %vector
                          :~  [%namespace [~.tas %dbo]]
                              [%name [~.tas %my-table]]
                              [%key-ordinal [~.ud 1]]
                              [%key [~.tas %col1]]
                              [%key-ascending [~.f 0]]
                              ==
                      :-  %vector
                          :~  [%namespace [~.tas %dbo]]
                              [%name [~.tas %my-table]]
                              [%key-ordinal [~.ud 2]]
                              [%key [~.tas %col2]]
                              [%key-ascending [~.f 1]]
                              ==
                      :-  %vector
                          :~  [%namespace [~.tas %dbo]]
                              [%name [~.tas %my-table-2]]
                              [%key-ordinal [~.ud 1]]
                              [%key [~.tas %col1]]
                              [%key-ascending [~.f 1]]
                              ==
                      :-  %vector
                          :~  [%namespace [~.tas %dbo]]
                              [%name [~.tas %my-table-2]]
                              [%key-ordinal [~.ud 2]]
                              [%key [~.tas %col2]]
                              [%key-ascending [~.f 0]]
                              ==
                      :-  %vector
                          :~  [%namespace [~.tas %dbo]]
                              [%name [~.tas %my-table-3]]
                              [%key-ordinal [~.ud 1]]
                              [%key [~.tas %col1]]
                              [%key-ascending [~.f 0]]
                              ==
                      :-  %vector
                          :~  [%namespace [~.tas %dbo]]
                              [%name [~.tas %my-table-4]]
                              [%key-ordinal [~.ud 1]]
                              [%key [~.tas %col1]]
                              [%key-ascending [~.f 0]]
                              ==
                      :-  %vector
                          :~  [%namespace [~.tas %dbo]]
                              [%name [~.tas %my-table-4]]
                              [%key-ordinal [~.ud 2]]
                              [%key [~.tas %col3]]
                              [%key-ascending [~.f 0]]
                              ==
                      :-  %vector
                          :~  [%namespace [~.tas %ref]]
                              [%name [~.tas %my-table-4]]
                              [%key-ordinal [~.ud 1]]
                              [%key [~.tas %col1]]
                              [%key-ascending [~.f 0]]
                              ==
                      :-  %vector
                          :~  [%namespace [~.tas %ref]]
                              [%name [~.tas %my-table-4]]
                              [%key-ordinal [~.ud 2]]
                              [%key [~.tas %col3]]
                              [%key-ascending [~.f 0]]
                              ==
                      ==
              [%server-time ~2000.1.9]
              [%relation-name 'db1.sys.table-keys']
              [%schema-time ~2000.1.7]
              [%data-time ~2000.1.7]
              [%vector-count 9]
              ==
      ==
::
::  sys.tables and sys.table-keys after TRUNCATE TABLE of an empty table
++  test-sys-tables-and-keys-04  ::  TRUNCATE TABLE  (data not present)
  =|  run=@ud
  %-  exec-6-2-ordered
  :*  run
      [~2000.1.1 %sys "CREATE DATABASE db1"]
      ::
      :+  ~2000.1.2
          %db1
          "CREATE TABLE db1..my-table (col1 @t, col2 @t) ".
          "PRIMARY KEY (col1, col2 DESC)"
      ::
      :+  ~2000.1.4
          %db1
          "CREATE TABLE db1..my-table-2 (col1 @p, col2 @t) ".
          "PRIMARY KEY (col1 desc, col2); ".
          "CREATE TABLE db1..my-table-3 (col1 @p, col2 @t, col3 @ud) ".
          "PRIMARY KEY (col1)"
      ::
      [~2000.1.5 %db1 "CREATE NAMESPACE ref"]
      ::
      :+  ~2000.1.6
          %db1
          "CREATE TABLE db1..my-table-4 (col1 @p, col2 @t, col3 @ud) ".
          "PRIMARY KEY (col1, col3)"
      ::
      :+  ~2000.1.7
          %db1
          "CREATE TABLE db1.ref.my-table-4 (col1 @p, col2 @t, col3 @ud) ".
          "PRIMARY KEY (col1, col3)"
      ::
      [~2000.1.8 %db1 "TRUNCATE TABLE db1..my-table"]
      ::
      [~2000.1.9 %db1 "FROM sys.tables SELECT *"]
      ::
      [~2000.1.9 %db1 "FROM sys.table-keys SELECT *"]
      ::
      :-  %results
          :~  [%action 'SELECT']
              :-  %result-set
                  :~  :-  %vector
                          :~  [%namespace [~.tas %dbo]]
                              [%name [~.tas %my-table]]
                              [%agent [~.ta '/test-agent']]
                              [%tmsp [~.da ~2000.1.2]]
                              [%row-count [~.ud 0]]
                              ==
                      :-  %vector
                          :~  [%namespace [~.tas %dbo]]
                              [%name [~.tas %my-table-2]]
                              [%agent [~.ta '/test-agent']]
                              [%tmsp [~.da ~2000.1.4]]
                              [%row-count [~.ud 0]]
                              ==
                      :-  %vector
                          :~  [%namespace [~.tas %dbo]]
                              [%name [~.tas %my-table-3]]
                              [%agent [~.ta '/test-agent']]
                              [%tmsp [~.da ~2000.1.4]]
                              [%row-count [~.ud 0]]
                              ==
                      :-  %vector
                          :~  [%namespace [~.tas %dbo]]
                              [%name [~.tas %my-table-4]]
                              [%agent [~.ta '/test-agent']]
                              [%tmsp [~.da ~2000.1.6]]
                              [%row-count [~.ud 0]]
                              ==
                      :-  %vector
                          :~  [%namespace [~.tas %ref]]
                              [%name [~.tas %my-table-4]]
                              [%agent [~.ta '/test-agent']]
                              [%tmsp [~.da ~2000.1.7]]
                              [%row-count [~.ud 0]]
                              ==
                      ==
              [%server-time ~2000.1.9]
              [%relation-name 'db1.sys.tables']
              [%schema-time ~2000.1.7]
              [%data-time ~2000.1.7]
              [%vector-count 5]
              ==
      ::
      :-  %results
          :~  [%action 'SELECT']
              :-  %result-set
                  :~  :-  %vector
                          :~  [%namespace [~.tas %dbo]]
                              [%name [~.tas %my-table]]
                              [%key-ordinal [~.ud 1]]
                              [%key [~.tas %col1]]
                              [%key-ascending [~.f 0]]
                              ==
                      :-  %vector
                          :~  [%namespace [~.tas %dbo]]
                              [%name [~.tas %my-table]]
                              [%key-ordinal [~.ud 2]]
                              [%key [~.tas %col2]]
                              [%key-ascending [~.f 1]]
                              ==
                      :-  %vector
                          :~  [%namespace [~.tas %dbo]]
                              [%name [~.tas %my-table-2]]
                              [%key-ordinal [~.ud 1]]
                              [%key [~.tas %col1]]
                              [%key-ascending [~.f 1]]
                              ==
                      :-  %vector
                          :~  [%namespace [~.tas %dbo]]
                              [%name [~.tas %my-table-2]]
                              [%key-ordinal [~.ud 2]]
                              [%key [~.tas %col2]]
                              [%key-ascending [~.f 0]]
                              ==
                      :-  %vector
                          :~  [%namespace [~.tas %dbo]]
                              [%name [~.tas %my-table-3]]
                              [%key-ordinal [~.ud 1]]
                              [%key [~.tas %col1]]
                              [%key-ascending [~.f 0]]
                              ==
                      :-  %vector
                          :~  [%namespace [~.tas %dbo]]
                              [%name [~.tas %my-table-4]]
                              [%key-ordinal [~.ud 1]]
                              [%key [~.tas %col1]]
                              [%key-ascending [~.f 0]]
                              ==
                      :-  %vector
                          :~  [%namespace [~.tas %dbo]]
                              [%name [~.tas %my-table-4]]
                              [%key-ordinal [~.ud 2]]
                              [%key [~.tas %col3]]
                              [%key-ascending [~.f 0]]
                              ==
                      :-  %vector
                          :~  [%namespace [~.tas %ref]]
                              [%name [~.tas %my-table-4]]
                              [%key-ordinal [~.ud 1]]
                              [%key [~.tas %col1]]
                              [%key-ascending [~.f 0]]
                              ==
                      :-  %vector
                          :~  [%namespace [~.tas %ref]]
                              [%name [~.tas %my-table-4]]
                              [%key-ordinal [~.ud 2]]
                              [%key [~.tas %col3]]
                              [%key-ascending [~.f 0]]
                              ==
                      ==
              [%server-time ~2000.1.9]
              [%relation-name 'db1.sys.table-keys']
              [%schema-time ~2000.1.7]
              [%data-time ~2000.1.7]
              [%vector-count 9]
              ==
      ==
::
::  sys.columns now and AS OF
++  test-sys-columns-01 ::  CREATE TABLE
  =|  run=@ud
  %-  exec-4-2-ordered
  :*  run
      [~2000.1.1 %sys "CREATE DATABASE db1"]
      ::
      [~2000.1.2 %db1 "CREATE NAMESPACE db1.ref"]
      ::
      :+  ~2000.1.3
          %db1
          "CREATE TABLE db1.ref.my-table (col1 @t, col2 @t) ".
          "PRIMARY KEY (col1, col2 DESC)"
      ::
      :+  ~2000.1.4
          %db1
          "CREATE TABLE db1..my-table-2 (col1 @p, col2 @t) ".
          "PRIMARY KEY (col1 desc, col2); ".
          "CREATE TABLE db1..my-table-3 (col1 @p, col2 @t, col3 @ud) ".
          "PRIMARY KEY (col1)"
      ::
      :+  ~2000.1.5
          %db1
          "CREATE TABLE db1..my-table-4 (col1 @p, col2 @t, col3 @ud) ".
          "PRIMARY KEY (col1, col3)"
      ::
      [~2000.1.6 %db1 "FROM sys.columns SELECT *"]
      ::
      [~2000.1.7 %db1 "FROM sys.columns AS OF 2000.1.4..1.1.1 SELECT *"]
      ::
      :-  %results
          :~  [%action 'SELECT']
              :-  %result-set
                  :~  :-  %vector
                          :~  [%namespace [~.tas %dbo]]
                              [%name [~.tas %my-table-2]]
                              [%relation-type [~.tas %table]]
                              [%col-ordinal [~.ud 1]]
                              [%col-name [~.tas %col1]]
                              [%col-type [~.ta ~.p]]
                              ==
                      :-  %vector
                          :~  [%namespace [~.tas %dbo]]
                              [%name [~.tas %my-table-2]]
                              [%relation-type [~.tas %table]]
                              [%col-ordinal [~.ud 2]]
                              [%col-name [~.tas %col2]]
                              [%col-type [~.ta ~.t]]
                              ==
                      :-  %vector
                          :~  [%namespace [~.tas %dbo]]
                              [%name [~.tas %my-table-3]]
                              [%relation-type [~.tas %table]]
                              [%col-ordinal [~.ud 1]]
                              [%col-name [~.tas %col1]]
                              [%col-type [~.ta ~.p]]
                              ==
                      :-  %vector
                          :~  [%namespace [~.tas %dbo]]
                              [%name [~.tas %my-table-3]]
                              [%relation-type [~.tas %table]]
                              [%col-ordinal [~.ud 2]]
                              [%col-name [~.tas %col2]]
                              [%col-type [~.ta ~.t]]
                              ==
                      :-  %vector
                          :~  [%namespace [~.tas %dbo]]
                              [%name [~.tas %my-table-3]]
                              [%relation-type [~.tas %table]]
                              [%col-ordinal [~.ud 3]]
                              [%col-name [~.tas %col3]]
                              [%col-type [~.ta ~.ud]]
                              ==
                      :-  %vector
                          :~  [%namespace [~.tas %dbo]]
                              [%name [~.tas %my-table-4]]
                              [%relation-type [~.tas %table]]
                              [%col-ordinal [~.ud 1]]
                              [%col-name [~.tas %col1]]
                              [%col-type [~.ta ~.p]]
                              ==
                      :-  %vector
                          :~  [%namespace [~.tas %dbo]]
                              [%name [~.tas %my-table-4]]
                              [%relation-type [~.tas %table]]
                              [%col-ordinal [~.ud 2]]
                              [%col-name [~.tas %col2]]
                              [%col-type [~.ta ~.t]]
                              ==
                      :-  %vector
                          :~  [%namespace [~.tas %dbo]]
                              [%name [~.tas %my-table-4]]
                              [%relation-type [~.tas %table]]
                              [%col-ordinal [~.ud 3]]
                              [%col-name [~.tas %col3]]
                              [%col-type [~.ta ~.ud]]
                              ==
                      :-  %vector
                          :~  [%namespace [~.tas %ref]]
                              [%name [~.tas %my-table]]
                              [%relation-type [~.tas %table]]
                              [%col-ordinal [~.ud 1]]
                              [%col-name [~.tas %col1]]
                              [%col-type [~.ta ~.t]]
                              ==
                      :-  %vector
                          :~  [%namespace [~.tas %ref]]
                              [%name [~.tas %my-table]]
                              [%relation-type [~.tas %table]]
                              [%col-ordinal [~.ud 2]]
                              [%col-name [~.tas %col2]]
                              [%col-type [~.ta ~.t]]
                              ==
                      ==
              [%server-time ~2000.1.6]
              [%relation-name 'db1.sys.columns']
              [%schema-time ~2000.1.5]
              [%data-time ~2000.1.5]
              [%vector-count 10]
              ==
      ::
      :-  %results
          :~  [%action 'SELECT']
              :-  %result-set
                  :~  :-  %vector
                          :~  [%namespace [~.tas %dbo]]
                              [%name [~.tas %my-table-2]]
                              [%relation-type [~.tas %table]]
                              [%col-ordinal [~.ud 1]]
                              [%col-name [~.tas %col1]]
                              [%col-type [~.ta ~.p]]
                              ==
                      :-  %vector
                          :~  [%namespace [~.tas %dbo]]
                              [%name [~.tas %my-table-2]]
                              [%relation-type [~.tas %table]]
                              [%col-ordinal [~.ud 2]]
                              [%col-name [~.tas %col2]]
                              [%col-type [~.ta ~.t]]
                              ==
                      :-  %vector
                          :~  [%namespace [~.tas %dbo]]
                              [%name [~.tas %my-table-3]]
                              [%relation-type [~.tas %table]]
                              [%col-ordinal [~.ud 1]]
                              [%col-name [~.tas %col1]]
                              [%col-type [~.ta ~.p]]
                              ==
                      :-  %vector
                          :~  [%namespace [~.tas %dbo]]
                              [%name [~.tas %my-table-3]]
                              [%relation-type [~.tas %table]]
                              [%col-ordinal [~.ud 2]]
                              [%col-name [~.tas %col2]]
                              [%col-type [~.ta ~.t]]
                              ==
                      :-  %vector
                          :~  [%namespace [~.tas %dbo]]
                              [%name [~.tas %my-table-3]]
                              [%relation-type [~.tas %table]]
                              [%col-ordinal [~.ud 3]]
                              [%col-name [~.tas %col3]]
                              [%col-type [~.ta ~.ud]]
                              ==
                      :-  %vector
                          :~  [%namespace [~.tas %ref]]
                              [%name [~.tas %my-table]]
                              [%relation-type [~.tas %table]]
                              [%col-ordinal [~.ud 1]]
                              [%col-name [~.tas %col1]]
                              [%col-type [~.ta ~.t]]
                              ==
                      :-  %vector
                          :~  [%namespace [~.tas %ref]]
                              [%name [~.tas %my-table]]
                              [%relation-type [~.tas %table]]
                              [%col-ordinal [~.ud 2]]
                              [%col-name [~.tas %col2]]
                              [%col-type [~.ta ~.t]]
                              ==
                      ==
              [%server-time ~2000.1.7]
              [%relation-name 'db1.sys.columns']
              [%schema-time ~2000.1.4]
              [%data-time ~2000.1.4]
              [%vector-count 7]
              ==
      ==
::
::  sys.columns now and AS OF a date
++  test-sys-columns-02 ::  DROP TABLE
  =|  run=@ud
  =/  cmd  :^  %drop-table
              :*  %qualified-table
                  ship=~
                  database='db1'
                  namespace='ref'
                  name='my-table'
                  alias=~
              ==
              %.y
              ~
  %-  exec-5-2xx-ordered
  :*  run
      [~2000.1.1 %sys "CREATE DATABASE db1"]
      ::
      [~2000.1.2 %db1 "CREATE NAMESPACE db1.ref"]
      ::
      :+  ~2000.1.3
          %db1
          "CREATE TABLE db1.ref.my-table (col1 @t, col2 @t) ".
          "PRIMARY KEY (col1, col2 DESC)"
      ::
      :+  ~2000.1.4
          %db1
          "CREATE TABLE db1..my-table-2 (col1 @p, col2 @t) ".
          "PRIMARY KEY (col1 desc, col2); ".
          "CREATE TABLE db1..my-table-3 (col1 @p, col2 @t, col3 @ud) ".
          "PRIMARY KEY (col1)"
      ::
      :+  ~2000.1.5
          %db1
          "CREATE TABLE db1..my-table-4 (col1 @p, col2 @t, col3 @ud) ".
          "PRIMARY KEY (col1, col3)"
      ::
      [~2000.1.6 %commands ~[cmd]]
      ::
      [~2000.1.7 %db1 "FROM sys.columns SELECT *"]
      ::
      [~2000.1.8 %db1 "FROM sys.columns AS OF ~2000.1.5 SELECT *"]
      ::
      :-  %results
          :~  [%action 'SELECT']
              :-  %result-set
                  :~  :-  %vector
                          :~  [%namespace [~.tas %dbo]]
                              [%name [~.tas %my-table-2]]
                              [%relation-type [~.tas %table]]
                              [%col-ordinal [~.ud 1]]
                              [%col-name [~.tas %col1]]
                              [%col-type [~.ta ~.p]]
                              ==
                      :-  %vector
                          :~  [%namespace [~.tas %dbo]]
                              [%name [~.tas %my-table-2]]
                              [%relation-type [~.tas %table]]
                              [%col-ordinal [~.ud 2]]
                              [%col-name [~.tas %col2]]
                              [%col-type [~.ta ~.t]]
                              ==
                      :-  %vector
                          :~  [%namespace [~.tas %dbo]]
                              [%name [~.tas %my-table-3]]
                              [%relation-type [~.tas %table]]
                              [%col-ordinal [~.ud 1]]
                              [%col-name [~.tas %col1]]
                              [%col-type [~.ta ~.p]]
                              ==
                      :-  %vector
                          :~  [%namespace [~.tas %dbo]]
                              [%name [~.tas %my-table-3]]
                              [%relation-type [~.tas %table]]
                              [%col-ordinal [~.ud 2]]
                              [%col-name [~.tas %col2]]
                              [%col-type [~.ta ~.t]]
                              ==
                      :-  %vector
                          :~  [%namespace [~.tas %dbo]]
                              [%name [~.tas %my-table-3]]
                              [%relation-type [~.tas %table]]
                              [%col-ordinal [~.ud 3]]
                              [%col-name [~.tas %col3]]
                              [%col-type [~.ta ~.ud]]
                              ==
                      :-  %vector
                          :~  [%namespace [~.tas %dbo]]
                              [%name [~.tas %my-table-4]]
                              [%relation-type [~.tas %table]]
                              [%col-ordinal [~.ud 1]]
                              [%col-name [~.tas %col1]]
                              [%col-type [~.ta ~.p]]
                              ==
                      :-  %vector
                          :~  [%namespace [~.tas %dbo]]
                              [%name [~.tas %my-table-4]]
                              [%relation-type [~.tas %table]]
                              [%col-ordinal [~.ud 2]]
                              [%col-name [~.tas %col2]]
                              [%col-type [~.ta ~.t]]
                              ==
                      :-  %vector
                          :~  [%namespace [~.tas %dbo]]
                              [%name [~.tas %my-table-4]]
                              [%relation-type [~.tas %table]]
                              [%col-ordinal [~.ud 3]]
                              [%col-name [~.tas %col3]]
                              [%col-type [~.ta ~.ud]]
                              ==
                      ==
              [%server-time ~2000.1.7]
              [%relation-name 'db1.sys.columns']
              [%schema-time ~2000.1.6]
              [%data-time ~2000.1.6]
              [%vector-count 8]
              ==
      ::
      :-  %results
          :~  [%action 'SELECT']
              :-  %result-set
                  :~  :-  %vector
                          :~  [%namespace [~.tas %dbo]]
                              [%name [~.tas %my-table-2]]
                              [%relation-type [~.tas %table]]
                              [%col-ordinal [~.ud 1]]
                              [%col-name [~.tas %col1]]
                              [%col-type [~.ta ~.p]]
                              ==
                      :-  %vector
                          :~  [%namespace [~.tas %dbo]]
                              [%name [~.tas %my-table-2]]
                              [%relation-type [~.tas %table]]
                              [%col-ordinal [~.ud 2]]
                              [%col-name [~.tas %col2]]
                              [%col-type [~.ta ~.t]]
                              ==
                      :-  %vector
                          :~  [%namespace [~.tas %dbo]]
                              [%name [~.tas %my-table-3]]
                              [%relation-type [~.tas %table]]
                              [%col-ordinal [~.ud 1]]
                              [%col-name [~.tas %col1]]
                              [%col-type [~.ta ~.p]]
                              ==
                      :-  %vector
                          :~  [%namespace [~.tas %dbo]]
                              [%name [~.tas %my-table-3]]
                              [%relation-type [~.tas %table]]
                              [%col-ordinal [~.ud 2]]
                              [%col-name [~.tas %col2]]
                              [%col-type [~.ta ~.t]]
                              ==
                      :-  %vector
                          :~  [%namespace [~.tas %dbo]]
                              [%name [~.tas %my-table-3]]
                              [%relation-type [~.tas %table]]
                              [%col-ordinal [~.ud 3]]
                              [%col-name [~.tas %col3]]
                              [%col-type [~.ta ~.ud]]
                              ==
                      :-  %vector
                          :~  [%namespace [~.tas %dbo]]
                              [%name [~.tas %my-table-4]]
                              [%relation-type [~.tas %table]]
                              [%col-ordinal [~.ud 1]]
                              [%col-name [~.tas %col1]]
                              [%col-type [~.ta ~.p]]
                              ==
                      :-  %vector
                          :~  [%namespace [~.tas %dbo]]
                              [%name [~.tas %my-table-4]]
                              [%relation-type [~.tas %table]]
                              [%col-ordinal [~.ud 2]]
                              [%col-name [~.tas %col2]]
                              [%col-type [~.ta ~.t]]
                              ==
                      :-  %vector
                          :~  [%namespace [~.tas %dbo]]
                              [%name [~.tas %my-table-4]]
                              [%relation-type [~.tas %table]]
                              [%col-ordinal [~.ud 3]]
                              [%col-name [~.tas %col3]]
                              [%col-type [~.ta ~.ud]]
                              ==
                      :-  %vector
                          :~  [%namespace [~.tas %ref]]
                              [%name [~.tas %my-table]]
                              [%relation-type [~.tas %table]]
                              [%col-ordinal [~.ud 1]]
                              [%col-name [~.tas %col1]]
                              [%col-type [~.ta ~.t]]
                              ==
                      :-  %vector
                          :~  [%namespace [~.tas %ref]]
                              [%name [~.tas %my-table]]
                              [%relation-type [~.tas %table]]
                              [%col-ordinal [~.ud 2]]
                              [%col-name [~.tas %col2]]
                              [%col-type [~.ta ~.t]]
                              ==
                      ==
              [%server-time ~2000.1.8]
              [%relation-name 'db1.sys.columns']
              [%schema-time ~2000.1.5]
              [%data-time ~2000.1.5]
              [%vector-count 10]
              ==
      ==
::
::  sys.sys-log now and AS OF
++  test-sys-log-01    ::  CREATE TABLE
  =|  run=@ud
  %-  exec-5-2-ordered
  :*  run
      [~2000.1.1 %sys "CREATE DATABASE db1"]
      ::
      :+  ~2000.1.2
          %db1
          "CREATE TABLE db1..my-table (col1 @t, col2 @t) ".
          "PRIMARY KEY (col1, col2 DESC)"
      ::
      :+  ~2000.1.4
          %db1
          "CREATE TABLE db1..my-table-2 (col1 @p, col2 @t) ".
          "PRIMARY KEY (col1 desc, col2); ".
          "CREATE TABLE db1..my-table-3 (col1 @p, col2 @t, col3 @ud) ".
          "PRIMARY KEY (col1)"
      ::
      [~2000.1.5 %db1 "CREATE NAMESPACE ref"]
      ::
      :+  ~2000.1.6
          %db1
          "CREATE TABLE db1..my-table-4 (col1 @p, col2 @t, col3 @ud) ".
          "PRIMARY KEY (col1, col3)"
      ::
      :+  ~2000.1.7
          %db1
          "CREATE TABLE db1.ref.my-table-4 (col1 @p, col2 @t, col3 @ud) ".
          "PRIMARY KEY (col1, col3)"
      ::
      :+  ~2000.1.8
          %db1
          "FROM sys.sys-log ".
          "SELECT tmsp, agent, action, component, database, namespace, relation-id"
      ::
      :+  ~2000.1.9
          %db1
          "FROM sys.sys-log AS OF ~2000.1.6 ".
          "SELECT tmsp, agent, action, component, database, namespace, relation-id"
      ::
      :-  %results
          :~  [%action 'SELECT']
              :-  %result-set
                  :~  :-  %vector
                          :~  [%tmsp [~.da ~2000.1.1]]
                              [%agent [~.ta '/test-agent']]
                              [%action [~.tas %create]]
                              [%component [~.tas %namespace]]
                              [%database [~.tas 'db1']]
                              [%namespace [~.tas %dbo]]
                              [%relation-id [~.tas '']]
                              ==
                      :-  %vector
                          :~  [%tmsp [~.da ~2000.1.5]]
                              [%agent [~.ta '/test-agent']]
                              [%action [~.tas %create]]
                              [%component [~.tas %namespace]]
                              [%database [~.tas 'db1']]
                              [%namespace [~.tas %ref]]
                              [%relation-id [~.tas '']]
                              ==
                      :-  %vector
                          :~  [%tmsp [~.da ~2000.1.1]]
                              [%agent [~.ta '/test-agent']]
                              [%action [~.tas %create]]
                              [%component [~.tas %namespace]]
                              [%database [~.tas 'db1']]
                              [%namespace [~.tas %sys]]
                              [%relation-id [~.tas '']]
                              ==
                      :-  %vector
                          :~  [%tmsp [~.da ~2000.1.2]]
                              [%agent [~.ta '/test-agent']]
                              [%action [~.tas %create]]
                              [%component [~.tas %table]]
                              [%database [~.tas 'db1']]
                              [%namespace [~.tas %dbo]]
                              [%relation-id [~.tas %my-table]]
                              ==
                      :-  %vector
                          :~  [%tmsp [~.da ~2000.1.4]]
                              [%agent [~.ta '/test-agent']]
                              [%action [~.tas %create]]
                              [%component [~.tas %table]]
                              [%database [~.tas 'db1']]
                              [%namespace [~.tas %dbo]]
                              [%relation-id [~.tas %my-table-2]]
                              ==
                      :-  %vector
                          :~  [%tmsp [~.da ~2000.1.4]]
                              [%agent [~.ta '/test-agent']]
                              [%action [~.tas %create]]
                              [%component [~.tas %table]]
                              [%database [~.tas 'db1']]
                              [%namespace [~.tas %dbo]]
                              [%relation-id [~.tas %my-table-3]]
                              ==
                      :-  %vector
                          :~  [%tmsp [~.da ~2000.1.6]]
                              [%agent [~.ta '/test-agent']]
                              [%action [~.tas %create]]
                              [%component [~.tas %table]]
                              [%database [~.tas 'db1']]
                              [%namespace [~.tas %dbo]]
                              [%relation-id [~.tas %my-table-4]]
                              ==
                      :-  %vector
                          :~  [%tmsp [~.da ~2000.1.7]]
                              [%agent [~.ta '/test-agent']]
                              [%action [~.tas %create]]
                              [%component [~.tas %table]]
                              [%database [~.tas 'db1']]
                              [%namespace [~.tas %ref]]
                              [%relation-id [~.tas %my-table-4]]
                              ==
                      ==
              [%server-time ~2000.1.8]
              [%relation-name 'db1.sys.sys-log']
              [%schema-time ~2000.1.7]
              [%data-time ~2000.1.7]
              [%vector-count 8]
              ==
      ::
      :-  %results
          :~  [%action 'SELECT']
              :-  %result-set
                  :~  :-  %vector
                          :~  [%tmsp [~.da ~2000.1.1]]
                              [%agent [~.ta '/test-agent']]
                              [%action [~.tas %create]]
                              [%component [~.tas %namespace]]
                              [%database [~.tas 'db1']]
                              [%namespace [~.tas %dbo]]
                              [%relation-id [~.tas '']]
                              ==
                      :-  %vector
                          :~  [%tmsp [~.da ~2000.1.5]]
                              [%agent [~.ta '/test-agent']]
                              [%action [~.tas %create]]
                              [%component [~.tas %namespace]]
                              [%database [~.tas 'db1']]
                              [%namespace [~.tas %ref]]
                              [%relation-id [~.tas '']]
                              ==
                      :-  %vector
                          :~  [%tmsp [~.da ~2000.1.1]]
                              [%agent [~.ta '/test-agent']]
                              [%action [~.tas %create]]
                              [%component [~.tas %namespace]]
                              [%database [~.tas 'db1']]
                              [%namespace [~.tas %sys]]
                              [%relation-id [~.tas '']]
                              ==
                      :-  %vector
                          :~  [%tmsp [~.da ~2000.1.2]]
                              [%agent [~.ta '/test-agent']]
                              [%action [~.tas %create]]
                              [%component [~.tas %table]]
                              [%database [~.tas 'db1']]
                              [%namespace [~.tas %dbo]]
                              [%relation-id [~.tas %my-table]]
                              ==
                      :-  %vector
                          :~  [%tmsp [~.da ~2000.1.4]]
                              [%agent [~.ta '/test-agent']]
                              [%action [~.tas %create]]
                              [%component [~.tas %table]]
                              [%database [~.tas 'db1']]
                              [%namespace [~.tas %dbo]]
                              [%relation-id [~.tas %my-table-2]]
                              ==
                      :-  %vector
                          :~  [%tmsp [~.da ~2000.1.4]]
                              [%agent [~.ta '/test-agent']]
                              [%action [~.tas %create]]
                              [%component [~.tas %table]]
                              [%database [~.tas 'db1']]
                              [%namespace [~.tas %dbo]]
                              [%relation-id [~.tas %my-table-3]]
                              ==
                      :-  %vector
                          :~  [%tmsp [~.da ~2000.1.6]]
                              [%agent [~.ta '/test-agent']]
                              [%action [~.tas %create]]
                              [%component [~.tas %table]]
                              [%database [~.tas 'db1']]
                              [%namespace [~.tas %dbo]]
                              [%relation-id [~.tas %my-table-4]]
                              ==
                      ==
              [%server-time ~2000.1.9]
              [%relation-name 'db1.sys.sys-log']
              [%schema-time ~2000.1.6]
              [%data-time ~2000.1.6]
              [%vector-count 7]
              ==
      ==
::
::  sys.sys-log after DROP TABLE, now and AS OF
++  test-sys-log-02    ::  DROP TABLE
  =|  run=@ud
  %-  exec-6-2-ordered
  :*  run
      [~2000.1.1 %sys "CREATE DATABASE db1"]
      ::
      :+  ~2000.1.2
          %db1
          "CREATE TABLE db1..my-table (col1 @t, col2 @t) ".
          "PRIMARY KEY (col1, col2 DESC)"
      ::
      :+  ~2000.1.4
          %db1
          "CREATE TABLE db1..my-table-2 (col1 @p, col2 @t) ".
          "PRIMARY KEY (col1 desc, col2); ".
          "CREATE TABLE db1..my-table-3 (col1 @p, col2 @t, col3 @ud) ".
          "PRIMARY KEY (col1)"
      ::
      [~2000.1.5 %db1 "CREATE NAMESPACE ref"]
      ::
      :+  ~2000.1.6
          %db1
          "CREATE TABLE db1..my-table-4 (col1 @p, col2 @t, col3 @ud) ".
          "PRIMARY KEY (col1, col3)"
      ::
      :+  ~2000.1.7
          %db1
          "CREATE TABLE db1.ref.my-table-4 (col1 @p, col2 @t, col3 @ud) ".
          "PRIMARY KEY (col1, col3)"
      ::
      :+  ~2000.1.8
          %db1
          "DROP TABLE db1..my-table"
      ::
      :+  ~2000.1.9
          %db1
          "FROM sys.sys-log ".
          "SELECT tmsp, agent, action, component, database, namespace, relation-id"
      ::
      :+  ~2000.1.10
          %db1
          "FROM sys.sys-log AS OF ~2000.1.7 ".
          "SELECT tmsp, agent, action, component, database, namespace, relation-id"
      ::
      :-  %results
          :~  [%action 'SELECT']
              :-  %result-set
                  :~  :-  %vector
                          :~  [%tmsp [~.da ~2000.1.1]]
                              [%agent [~.ta '/test-agent']]
                              [%action [~.tas %create]]
                              [%component [~.tas %namespace]]
                              [%database [~.tas 'db1']]
                              [%namespace [~.tas %dbo]]
                              [%relation-id [~.tas '']]
                              ==
                      :-  %vector
                          :~  [%tmsp [~.da ~2000.1.5]]
                              [%agent [~.ta '/test-agent']]
                              [%action [~.tas %create]]
                              [%component [~.tas %namespace]]
                              [%database [~.tas 'db1']]
                              [%namespace [~.tas %ref]]
                              [%relation-id [~.tas '']]
                              ==
                      :-  %vector
                          :~  [%tmsp [~.da ~2000.1.1]]
                              [%agent [~.ta '/test-agent']]
                              [%action [~.tas %create]]
                              [%component [~.tas %namespace]]
                              [%database [~.tas 'db1']]
                              [%namespace [~.tas %sys]]
                              [%relation-id [~.tas '']]
                              ==
                      :-  %vector
                          :~  [%tmsp [~.da ~2000.1.2]]
                              [%agent [~.ta '/test-agent']]
                              [%action [~.tas %create]]
                              [%component [~.tas %table]]
                              [%database [~.tas 'db1']]
                              [%namespace [~.tas %dbo]]
                              [%relation-id [~.tas %my-table]]
                              ==
                      :-  %vector
                          :~  [%tmsp [~.da ~2000.1.8]]
                              [%agent [~.ta '/test-agent']]
                              [%action [~.tas %drop]]
                              [%component [~.tas %table]]
                              [%database [~.tas 'db1']]
                              [%namespace [~.tas %dbo]]
                              [%relation-id [~.tas %my-table]]
                              ==
                      :-  %vector
                          :~  [%tmsp [~.da ~2000.1.4]]
                              [%agent [~.ta '/test-agent']]
                              [%action [~.tas %create]]
                              [%component [~.tas %table]]
                              [%database [~.tas 'db1']]
                              [%namespace [~.tas %dbo]]
                              [%relation-id [~.tas %my-table-2]]
                              ==
                      :-  %vector
                          :~  [%tmsp [~.da ~2000.1.4]]
                              [%agent [~.ta '/test-agent']]
                              [%action [~.tas %create]]
                              [%component [~.tas %table]]
                              [%database [~.tas 'db1']]
                              [%namespace [~.tas %dbo]]
                              [%relation-id [~.tas %my-table-3]]
                              ==
                      :-  %vector
                          :~  [%tmsp [~.da ~2000.1.6]]
                              [%agent [~.ta '/test-agent']]
                              [%action [~.tas %create]]
                              [%component [~.tas %table]]
                              [%database [~.tas 'db1']]
                              [%namespace [~.tas %dbo]]
                              [%relation-id [~.tas %my-table-4]]
                              ==
                      :-  %vector
                          :~  [%tmsp [~.da ~2000.1.7]]
                              [%agent [~.ta '/test-agent']]
                              [%action [~.tas %create]]
                              [%component [~.tas %table]]
                              [%database [~.tas 'db1']]
                              [%namespace [~.tas %ref]]
                              [%relation-id [~.tas %my-table-4]]
                              ==
                      ==
              [%server-time ~2000.1.9]
              [%relation-name 'db1.sys.sys-log']
              [%schema-time ~2000.1.8]
              [%data-time ~2000.1.8]
              [%vector-count 9]
              ==
      ::
      :-  %results
          :~  [%action 'SELECT']
              :-  %result-set
                  :~  :-  %vector
                          :~  [%tmsp [~.da ~2000.1.1]]
                              [%agent [~.ta '/test-agent']]
                              [%action [~.tas %create]]
                              [%component [~.tas %namespace]]
                              [%database [~.tas 'db1']]
                              [%namespace [~.tas %dbo]]
                              [%relation-id [~.tas '']]
                              ==
                      :-  %vector
                          :~  [%tmsp [~.da ~2000.1.5]]
                              [%agent [~.ta '/test-agent']]
                              [%action [~.tas %create]]
                              [%component [~.tas %namespace]]
                              [%database [~.tas 'db1']]
                              [%namespace [~.tas %ref]]
                              [%relation-id [~.tas '']]
                              ==
                      :-  %vector
                          :~  [%tmsp [~.da ~2000.1.1]]
                              [%agent [~.ta '/test-agent']]
                              [%action [~.tas %create]]
                              [%component [~.tas %namespace]]
                              [%database [~.tas 'db1']]
                              [%namespace [~.tas %sys]]
                              [%relation-id [~.tas '']]
                              ==
                      :-  %vector
                          :~  [%tmsp [~.da ~2000.1.2]]
                              [%agent [~.ta '/test-agent']]
                              [%action [~.tas %create]]
                              [%component [~.tas %table]]
                              [%database [~.tas 'db1']]
                              [%namespace [~.tas %dbo]]
                              [%relation-id [~.tas %my-table]]
                              ==
                      :-  %vector
                          :~  [%tmsp [~.da ~2000.1.4]]
                              [%agent [~.ta '/test-agent']]
                              [%action [~.tas %create]]
                              [%component [~.tas %table]]
                              [%database [~.tas 'db1']]
                              [%namespace [~.tas %dbo]]
                              [%relation-id [~.tas %my-table-2]]
                              ==
                      :-  %vector
                          :~  [%tmsp [~.da ~2000.1.4]]
                              [%agent [~.ta '/test-agent']]
                              [%action [~.tas %create]]
                              [%component [~.tas %table]]
                              [%database [~.tas 'db1']]
                              [%namespace [~.tas %dbo]]
                              [%relation-id [~.tas %my-table-3]]
                              ==
                      :-  %vector
                          :~  [%tmsp [~.da ~2000.1.6]]
                              [%agent [~.ta '/test-agent']]
                              [%action [~.tas %create]]
                              [%component [~.tas %table]]
                              [%database [~.tas 'db1']]
                              [%namespace [~.tas %dbo]]
                              [%relation-id [~.tas %my-table-4]]
                              ==
                      :-  %vector
                          :~  [%tmsp [~.da ~2000.1.7]]
                              [%agent [~.ta '/test-agent']]
                              [%action [~.tas %create]]
                              [%component [~.tas %table]]
                              [%database [~.tas 'db1']]
                              [%namespace [~.tas %ref]]
                              [%relation-id [~.tas %my-table-4]]
                              ==
                      ==
              [%server-time ~2000.1.10]
              [%relation-name 'db1.sys.sys-log']
              [%schema-time ~2000.1.7]
              [%data-time ~2000.1.7]
              [%vector-count 8]
              ==
      ==
::
::  sys.sys-log of CREATE and DROP TABLE, now and AS OF
++  test-sys-log-03    ::  complete event view
  =|  run=@ud
  %-  exec-2-2-ordered
  :*  run
      [~2000.1.1 %sys "CREATE DATABASE db1"]
      ::
      :+  ~2000.1.2
          %db1
          "CREATE TABLE db1..my-table (col1 @t) PRIMARY KEY (col1)"
      ::
      [~2000.1.3 %db1 "DROP TABLE db1..my-table"]
      ::
      [~2000.1.4 %db1 "FROM sys.sys-log SELECT *"]
      ::
      [~2000.1.5 %db1 "FROM sys.sys-log AS OF ~2000.1.2 SELECT *"]
      ::
      :-  %results
          :~  [%action 'SELECT']
              :-  %result-set
                  :~  :-  %vector
                          :~  [%tmsp [~.da ~2000.1.1]]
                              [%agent [~.ta '/test-agent']]
                              [%action [~.tas %create]]
                              [%component [~.tas %namespace]]
                              [%database [~.tas 'db1']]
                              [%namespace [~.tas %dbo]]
                              [%relation-id [~.tas '']]
                              [%target-database [~.tas '']]
                              [%target-namespace [~.tas '']]
                              [%target-relation [~.tas '']]
                              [%message [~.t ~]]
                              ==
                      :-  %vector
                          :~  [%tmsp [~.da ~2000.1.1]]
                              [%agent [~.ta '/test-agent']]
                              [%action [~.tas %create]]
                              [%component [~.tas %namespace]]
                              [%database [~.tas 'db1']]
                              [%namespace [~.tas %sys]]
                              [%relation-id [~.tas '']]
                              [%target-database [~.tas '']]
                              [%target-namespace [~.tas '']]
                              [%target-relation [~.tas '']]
                              [%message [~.t ~]]
                              ==
                      :-  %vector
                          :~  [%tmsp [~.da ~2000.1.2]]
                              [%agent [~.ta '/test-agent']]
                              [%action [~.tas %create]]
                              [%component [~.tas %table]]
                              [%database [~.tas 'db1']]
                              [%namespace [~.tas 'dbo']]
                              [%relation-id [~.tas %my-table]]
                              [%target-database [~.tas '']]
                              [%target-namespace [~.tas '']]
                              [%target-relation [~.tas '']]
                              [%message [~.t ~]]
                              ==
                      :-  %vector
                          :~  [%tmsp [~.da ~2000.1.3]]
                              [%agent [~.ta '/test-agent']]
                              [%action [~.tas %drop]]
                              [%component [~.tas %table]]
                              [%database [~.tas 'db1']]
                              [%namespace [~.tas 'dbo']]
                              [%relation-id [~.tas %my-table]]
                              [%target-database [~.tas '']]
                              [%target-namespace [~.tas '']]
                              [%target-relation [~.tas '']]
                              [%message [~.t ~]]
                              ==
                      ==
              [%server-time ~2000.1.4]
              [%relation-name 'db1.sys.sys-log']
              [%schema-time ~2000.1.3]
              [%data-time ~2000.1.3]
              [%vector-count 4]
              ==
      ::
      :-  %results
          :~  [%action 'SELECT']
              :-  %result-set
                  :~  :-  %vector
                          :~  [%tmsp [~.da ~2000.1.1]]
                              [%agent [~.ta '/test-agent']]
                              [%action [~.tas %create]]
                              [%component [~.tas %namespace]]
                              [%database [~.tas 'db1']]
                              [%namespace [~.tas %dbo]]
                              [%relation-id [~.tas '']]
                              [%target-database [~.tas '']]
                              [%target-namespace [~.tas '']]
                              [%target-relation [~.tas '']]
                              [%message [~.t ~]]
                              ==
                      :-  %vector
                          :~  [%tmsp [~.da ~2000.1.1]]
                              [%agent [~.ta '/test-agent']]
                              [%action [~.tas %create]]
                              [%component [~.tas %namespace]]
                              [%database [~.tas 'db1']]
                              [%namespace [~.tas %sys]]
                              [%relation-id [~.tas '']]
                              [%target-database [~.tas '']]
                              [%target-namespace [~.tas '']]
                              [%target-relation [~.tas '']]
                              [%message [~.t ~]]
                              ==
                      :-  %vector
                          :~  [%tmsp [~.da ~2000.1.2]]
                              [%agent [~.ta '/test-agent']]
                              [%action [~.tas %create]]
                              [%component [~.tas %table]]
                              [%database [~.tas 'db1']]
                              [%namespace [~.tas 'dbo']]
                              [%relation-id [~.tas %my-table]]
                              [%target-database [~.tas '']]
                              [%target-namespace [~.tas '']]
                              [%target-relation [~.tas '']]
                              [%message [~.t ~]]
                              ==
                      ==
              [%server-time ~2000.1.5]
              [%relation-name 'db1.sys.sys-log']
              [%schema-time ~2000.1.2]
              [%data-time ~2000.1.2]
              [%vector-count 3]
              ==
      ==
::
::  sys.sys-log records ALTER TABLE RENAME
++  test-sys-log-04    ::  ALTER TABLE RENAME
  =|  run=@ud
  %-  exec-2-1-ordered
  :*  run
      [~2100.1.1 %sys "CREATE DATABASE db1"]
      ::
      :+  ~2100.1.2
          %db1
          "CREATE TABLE db1..my-table (id @ud, name @t) PRIMARY KEY (id)"
      ::
      [~2100.1.3 %db1 "ALTER TABLE my-table RENAME TO renamed-table"]
      ::
      :+  ~2100.1.4
          %db1
          "FROM sys.sys-log WHERE tmsp = ~2100.1.3 ".
          "SELECT tmsp, action, component, database, namespace, relation-id, ".
          "target-database, target-namespace, target-relation, message"
      ::
      :-  %results
          :~  [%action 'SELECT']
              :-  %result-set
                  :~  :-  %vector
                          :~  [%tmsp [~.da ~2100.1.3]]
                              [%action [~.tas %alter-table]]
                              [%component [~.tas %table]]
                              [%database [~.tas %db1]]
                              [%namespace [~.tas %dbo]]
                              [%relation-id [~.tas %my-table]]
                              [%target-database [~.tas %db1]]
                              [%target-namespace [~.tas %dbo]]
                              [%target-relation [~.tas %renamed-table]]
                              [%message [~.t ~]]
                              ==
                      ==
              [%server-time ~2100.1.4]
              [%relation-name 'db1.sys.sys-log']
              [%schema-time ~2100.1.3]
              [%data-time ~2100.1.3]
              [%vector-count 1]
              ==
      ==
::
::  sys.sys-log records ALTER TABLE COLUMNS
++  test-sys-log-05    ::  ALTER TABLE clause message
  =|  run=@ud
  %-  exec-2-1-ordered
  :*  run
      [~2100.2.1 %sys "CREATE DATABASE db1"]
      ::
      :+  ~2100.2.2
          %db1
          "CREATE TABLE db1..my-table ".
          "(id @ud, name @t, born @da, score @ud) ".
          "PRIMARY KEY (id)"
      ::
      :+  ~2100.2.3
          %db1
          "ALTER TABLE my-table ".
          "COLUMNS (title, id, born, status), ".
          "PRIMARY KEY (title), ".
          "ADD COLUMN (status @t), ".
          "DROP COLUMN (score), ".
          "RENAME COLUMN (name TO title), ".
          "ALTER COLUMN (born @t)"
      ::
      :+  ~2100.2.4
          %db1
          "FROM sys.sys-log WHERE tmsp = ~2100.2.3 ".
          "SELECT tmsp, action, component, database, namespace, relation-id, ".
          "target-database, target-namespace, target-relation, message"
      ::
      :-  %results
          :~  [%action 'SELECT']
              :-  %result-set
                  :~  :-  %vector
                          :~  [%tmsp [~.da ~2100.2.3]]
                              [%action [~.tas %alter-table]]
                              [%component [~.tas %table]]
                              [%database [~.tas %db1]]
                              [%namespace [~.tas %dbo]]
                              [%relation-id [~.tas %my-table]]
                              [%target-database [~.tas '']]
                              [%target-namespace [~.tas '']]
                              [%target-relation [~.tas '']]
                              :-  %message
                                  [~.t 'COLUMNS; PRIMARY KEY; ADD COLUMN; DROP COLUMN; RENAME COLUMN; ALTER COLUMN']
                              ==
                      ==
              [%server-time ~2100.2.4]
              [%relation-name 'db1.sys.sys-log']
              [%schema-time ~2100.2.3]
              [%data-time ~2100.2.3]
              [%vector-count 1]
              ==
      ==
::
::  sys.data-log of inserts across namespaces, now and AS OF
++  test-sys-data-log-01   ::  INSERT
  =|  run=@ud
  %-  exec-9-2-ordered
  :*  run
      [~2000.1.1 %sys "CREATE DATABASE db1"]
      ::
      :+  ~2000.1.2
          %db1
          "CREATE TABLE db1..my-table (col1 @t, col2 @t) ".
          "PRIMARY KEY (col1, col2 DESC)"
      ::
      :+  ~2000.1.3
          %db1
          "INSERT INTO db1..my-table (col1, col2) ".
          "VALUES ('cord', 'cord2')"
      ::
      :+  ~2000.1.4
          %db1
          "CREATE TABLE db1..my-table-2 (col1 @p, col2 @t) ".
          "PRIMARY KEY (col1 desc, col2); ".
          "CREATE TABLE db1..my-table-3 (col1 @p, col2 @t, col3 @ud) ".
          "PRIMARY KEY (col1)"
      ::
      :+  ~2000.1.5
          %db1
          "INSERT INTO db1..my-table-2 (col1, col2) ".
          "VALUES (~zod, 'cord2')"
      ::
      [~2000.1.6 %db1 "CREATE NAMESPACE ref"]
      ::
      :+  ~2000.1.7
          %db1
          "CREATE TABLE db1..my-table-4 (col1 @p, col2 @t, col3 @ud) ".
          "PRIMARY KEY (col1, col3)"
      ::
      :+  ~2000.1.8
          %db1
          "INSERT INTO db1..my-table-4 (col1, col2, col3) ".
          "VALUES (~zod, 'cord2', 42)"
      ::
      :+  ~2000.1.9
          %db1
          "CREATE TABLE db1.ref.my-table-4 (col1 @p, col2 @t, col3 @ud) ".
          "PRIMARY KEY (col1, col3)"
      ::
      :+  ~2000.1.10
          %db1
          "INSERT INTO db1.ref.my-table-4 (col1, col2, col3) ".
          "VALUES (~zod, 'cord2', 16)"
      ::
      [~2000.1.11 %db1 "FROM sys.data-log SELECT *"]
      ::
      [~2000.1.12 %db1 "FROM sys.data-log AS OF ~2000.1.9 SELECT *"]
      ::
      :-  %results
          :~  [%action 'SELECT']
              :-  %result-set
                  :~  :-  %vector
                          :~  [%tmsp [~.da ~2000.1.10]]
                              [%ship [~.p 0]]
                              [%agent [~.ta '/test-agent']]
                              [%namespace [~.tas %ref]]
                              [%table [~.tas %my-table-4]]
                              [%row-count [~.ud 1]]
                              ==
                      :-  %vector
                          :~  [%tmsp [~.da ~2000.1.9]]
                              [%ship [~.p 0]]
                              [%agent [~.ta '/test-agent']]
                              [%namespace [~.tas %ref]]
                              [%table [~.tas %my-table-4]]
                              [%row-count [~.ud 0]]
                              ==
                      :-  %vector
                          :~  [%tmsp [~.da ~2000.1.8]]
                              [%ship [~.p 0]]
                              [%agent [~.ta '/test-agent']]
                              [%namespace [~.tas %dbo]]
                              [%table [~.tas %my-table-4]]
                              [%row-count [~.ud 1]]
                              ==
                      :-  %vector
                          :~  [%tmsp [~.da ~2000.1.7]]
                              [%ship [~.p 0]]
                              [%agent [~.ta '/test-agent']]
                              [%namespace [~.tas %dbo]]
                              [%table [~.tas %my-table-4]]
                              [%row-count [~.ud 0]]
                              ==
                      :-  %vector
                          :~  [%tmsp [~.da ~2000.1.5]]
                              [%ship [~.p 0]]
                              [%agent [~.ta '/test-agent']]
                              [%namespace [~.tas %dbo]]
                              [%table [~.tas %my-table-2]]
                              [%row-count [~.ud 1]]
                              ==
                      :-  %vector
                          :~  [%tmsp [~.da ~2000.1.4]]
                              [%ship [~.p 0]]
                              [%agent [~.ta '/test-agent']]
                              [%namespace [~.tas %dbo]]
                              [%table [~.tas %my-table-2]]
                              [%row-count [~.ud 0]]
                              ==
                      :-  %vector
                          :~  [%tmsp [~.da ~2000.1.4]]
                              [%ship [~.p 0]]
                              [%agent [~.ta '/test-agent']]
                              [%namespace [~.tas %dbo]]
                              [%table [~.tas %my-table-3]]
                              [%row-count [~.ud 0]]
                              ==
                      :-  %vector
                          :~  [%tmsp [~.da ~2000.1.3]]
                              [%ship [~.p 0]]
                              [%agent [~.ta '/test-agent']]
                              [%namespace [~.tas %dbo]]
                              [%table [~.tas %my-table]]
                              [%row-count [~.ud 1]]
                              ==
                      :-  %vector
                          :~  [%tmsp [~.da ~2000.1.2]]
                              [%ship [~.p 0]]
                              [%agent [~.ta '/test-agent']]
                              [%namespace [~.tas %dbo]]
                              [%table [~.tas %my-table]]
                              [%row-count [~.ud 0]]
                              ==
                      ==
              [%server-time ~2000.1.11]
              [%relation-name 'db1.sys.data-log']
              [%schema-time ~2000.1.9]
              [%data-time ~2000.1.10]
              [%vector-count 9]
              ==
      ::
      :-  %results
          :~  [%action 'SELECT']
              :-  %result-set
                  :~  :-  %vector
                          :~  [%tmsp [~.da ~2000.1.9]]
                              [%ship [~.p 0]]
                              [%agent [~.ta '/test-agent']]
                              [%namespace [~.tas %ref]]
                              [%table [~.tas %my-table-4]]
                              [%row-count [~.ud 0]]
                              ==
                      :-  %vector
                          :~  [%tmsp [~.da ~2000.1.8]]
                              [%ship [~.p 0]]
                              [%agent [~.ta '/test-agent']]
                              [%namespace [~.tas %dbo]]
                              [%table [~.tas %my-table-4]]
                              [%row-count [~.ud 1]]
                              ==
                      :-  %vector
                          :~  [%tmsp [~.da ~2000.1.7]]
                              [%ship [~.p 0]]
                              [%agent [~.ta '/test-agent']]
                              [%namespace [~.tas %dbo]]
                              [%table [~.tas %my-table-4]]
                              [%row-count [~.ud 0]]
                              ==
                      :-  %vector
                          :~  [%tmsp [~.da ~2000.1.5]]
                              [%ship [~.p 0]]
                              [%agent [~.ta '/test-agent']]
                              [%namespace [~.tas %dbo]]
                              [%table [~.tas %my-table-2]]
                              [%row-count [~.ud 1]]
                              ==
                      :-  %vector
                          :~  [%tmsp [~.da ~2000.1.4]]
                              [%ship [~.p 0]]
                              [%agent [~.ta '/test-agent']]
                              [%namespace [~.tas %dbo]]
                              [%table [~.tas %my-table-2]]
                              [%row-count [~.ud 0]]
                              ==
                      :-  %vector
                          :~  [%tmsp [~.da ~2000.1.4]]
                              [%ship [~.p 0]]
                              [%agent [~.ta '/test-agent']]
                              [%namespace [~.tas %dbo]]
                              [%table [~.tas %my-table-3]]
                              [%row-count [~.ud 0]]
                              ==
                      :-  %vector
                          :~  [%tmsp [~.da ~2000.1.3]]
                              [%ship [~.p 0]]
                              [%agent [~.ta '/test-agent']]
                              [%namespace [~.tas %dbo]]
                              [%table [~.tas %my-table]]
                              [%row-count [~.ud 1]]
                              ==
                      :-  %vector
                          :~  [%tmsp [~.da ~2000.1.2]]
                              [%ship [~.p 0]]
                              [%agent [~.ta '/test-agent']]
                              [%namespace [~.tas %dbo]]
                              [%table [~.tas %my-table]]
                              [%row-count [~.ud 0]]
                              ==
                      ==
              [%server-time ~2000.1.12]
              [%relation-name 'db1.sys.data-log']
              [%schema-time ~2000.1.9]
              [%data-time ~2000.1.9]
              [%vector-count 8]
              ==
      ==
::
::  sys.data-log of inserts into several tables, now and AS OF
++  test-sys-data-log-02   ::  CREATE TABLE
  =|  run=@ud
  %-  exec-8-2-ordered
  :*  run
      [~2000.1.1 %sys "CREATE DATABASE db1"]
      ::
      :+  ~2000.1.2
          %db1
          "CREATE TABLE db1..my-table (col1 @t, col2 @t) ".
          "PRIMARY KEY (col1, col2 DESC)"
      ::
      :+  ~2000.1.3
          %db1
          "INSERT INTO db1..my-table (col1, col2) ".
          "VALUES ('cord', 'cord2')"
      ::
      :+  ~2000.1.4
          %db1
          "CREATE TABLE db1..my-table-2 (col1 @p, col2 @t) ".
          "PRIMARY KEY (col1 desc, col2); ".
          "CREATE TABLE db1..my-table-3 (col1 @p, col2 @t, col3 @ud) ".
          "PRIMARY KEY (col1)"
      ::
      :+  ~2000.1.5
          %db1
          "INSERT INTO db1..my-table-2 (col1, col2) ".
          "VALUES (~zod, 'cord2')"
      ::
      [~2000.1.6 %db1 "CREATE NAMESPACE ref"]
      ::
      :+  ~2000.1.7
          %db1
          "CREATE TABLE db1..my-table-4 (col1 @p, col2 @t, col3 @ud) ".
          "PRIMARY KEY (col1, col3)"
      ::
      :+  ~2000.1.8
          %db1
          "INSERT INTO db1..my-table-4 (col1, col2, col3) ".
          "VALUES (~zod, 'cord2', 42)"
      ::
      :+  ~2000.1.9
          %db1
          "CREATE TABLE db1.ref.my-table-4 (col1 @p, col2 @t, col3 @ud) ".
          "PRIMARY KEY (col1, col3)"
      ::
      [~2000.1.10 %db1 "FROM sys.data-log SELECT *"]
      ::
      [~2000.1.11 %db1 "FROM sys.data-log AS OF ~2000.1.8 SELECT *"]
      ::
      :-  %results
          :~  [%action 'SELECT']
              :-  %result-set
                  :~  :-  %vector
                          :~  [%tmsp [~.da ~2000.1.9]]
                              [%ship [~.p 0]]
                              [%agent [~.ta '/test-agent']]
                              [%namespace [~.tas %ref]]
                              [%table [~.tas %my-table-4]]
                              [%row-count [~.ud 0]]
                              ==
                      :-  %vector
                          :~  [%tmsp [~.da ~2000.1.8]]
                              [%ship [~.p 0]]
                              [%agent [~.ta '/test-agent']]
                              [%namespace [~.tas %dbo]]
                              [%table [~.tas %my-table-4]]
                              [%row-count [~.ud 1]]
                              ==
                      :-  %vector
                          :~  [%tmsp [~.da ~2000.1.7]]
                              [%ship [~.p 0]]
                              [%agent [~.ta '/test-agent']]
                              [%namespace [~.tas %dbo]]
                              [%table [~.tas %my-table-4]]
                              [%row-count [~.ud 0]]
                              ==
                      :-  %vector
                          :~  [%tmsp [~.da ~2000.1.5]]
                              [%ship [~.p 0]]
                              [%agent [~.ta '/test-agent']]
                              [%namespace [~.tas %dbo]]
                              [%table [~.tas %my-table-2]]
                              [%row-count [~.ud 1]]
                              ==
                      :-  %vector
                          :~  [%tmsp [~.da ~2000.1.4]]
                              [%ship [~.p 0]]
                              [%agent [~.ta '/test-agent']]
                              [%namespace [~.tas %dbo]]
                              [%table [~.tas %my-table-2]]
                              [%row-count [~.ud 0]]
                              ==
                      :-  %vector
                          :~  [%tmsp [~.da ~2000.1.4]]
                              [%ship [~.p 0]]
                              [%agent [~.ta '/test-agent']]
                              [%namespace [~.tas %dbo]]
                              [%table [~.tas %my-table-3]]
                              [%row-count [~.ud 0]]
                              ==
                      :-  %vector
                          :~  [%tmsp [~.da ~2000.1.3]]
                              [%ship [~.p 0]]
                              [%agent [~.ta '/test-agent']]
                              [%namespace [~.tas %dbo]]
                              [%table [~.tas %my-table]]
                              [%row-count [~.ud 1]]
                              ==
                      :-  %vector
                          :~  [%tmsp [~.da ~2000.1.2]]
                              [%ship [~.p 0]]
                              [%agent [~.ta '/test-agent']]
                              [%namespace [~.tas %dbo]]
                              [%table [~.tas %my-table]]
                              [%row-count [~.ud 0]]
                              ==
                      ==
              [%server-time ~2000.1.10]
              [%relation-name 'db1.sys.data-log']
              [%schema-time ~2000.1.9]
              [%data-time ~2000.1.9]
              [%vector-count 8]
              ==
      ::
      :-  %results
          :~  [%action 'SELECT']
              :-  %result-set
                  :~  :-  %vector
                          :~  [%tmsp [~.da ~2000.1.8]]
                              [%ship [~.p 0]]
                              [%agent [~.ta '/test-agent']]
                              [%namespace [~.tas %dbo]]
                              [%table [~.tas %my-table-4]]
                              [%row-count [~.ud 1]]
                              ==
                      :-  %vector
                          :~  [%tmsp [~.da ~2000.1.7]]
                              [%ship [~.p 0]]
                              [%agent [~.ta '/test-agent']]
                              [%namespace [~.tas %dbo]]
                              [%table [~.tas %my-table-4]]
                              [%row-count [~.ud 0]]
                              ==
                      :-  %vector
                          :~  [%tmsp [~.da ~2000.1.5]]
                              [%ship [~.p 0]]
                              [%agent [~.ta '/test-agent']]
                              [%namespace [~.tas %dbo]]
                              [%table [~.tas %my-table-2]]
                              [%row-count [~.ud 1]]
                              ==
                      :-  %vector
                          :~  [%tmsp [~.da ~2000.1.4]]
                              [%ship [~.p 0]]
                              [%agent [~.ta '/test-agent']]
                              [%namespace [~.tas %dbo]]
                              [%table [~.tas %my-table-2]]
                              [%row-count [~.ud 0]]
                              ==
                      :-  %vector
                          :~  [%tmsp [~.da ~2000.1.4]]
                              [%ship [~.p 0]]
                              [%agent [~.ta '/test-agent']]
                              [%namespace [~.tas %dbo]]
                              [%table [~.tas %my-table-3]]
                              [%row-count [~.ud 0]]
                              ==
                      :-  %vector
                          :~  [%tmsp [~.da ~2000.1.3]]
                              [%ship [~.p 0]]
                              [%agent [~.ta '/test-agent']]
                              [%namespace [~.tas %dbo]]
                              [%table [~.tas %my-table]]
                              [%row-count [~.ud 1]]
                              ==
                      :-  %vector
                          :~  [%tmsp [~.da ~2000.1.2]]
                              [%ship [~.p 0]]
                              [%agent [~.ta '/test-agent']]
                              [%namespace [~.tas %dbo]]
                              [%table [~.tas %my-table]]
                              [%row-count [~.ud 0]]
                              ==
                      ==
              [%server-time ~2000.1.11]
              [%relation-name 'db1.sys.data-log']
              [%schema-time ~2000.1.7]
              [%data-time ~2000.1.8]
              [%vector-count 7]
              ==
      ==
::
::  sys.data-log after DROP TABLE FORCE, now and AS OF
++  test-sys-data-log-03   ::  DROP TABLE FORCE
  =|  run=@ud
  %-  exec-9-2-ordered
  :*  run
      [~2000.1.1 %sys "CREATE DATABASE db1"]
      ::
      :+  ~2000.1.2
          %db1
          "CREATE TABLE db1..my-table (col1 @t, col2 @t) ".
          "PRIMARY KEY (col1, col2 DESC)"
      ::
      :+  ~2000.1.3
          %db1
          "INSERT INTO db1..my-table (col1, col2) ".
          "VALUES ('cord', 'cord2')"
      ::
      :+  ~2000.1.4
          %db1
          "CREATE TABLE db1..my-table-2 (col1 @p, col2 @t) ".
          "PRIMARY KEY (col1 desc, col2); ".
          "CREATE TABLE db1..my-table-3 (col1 @p, col2 @t, col3 @ud) ".
          "PRIMARY KEY (col1)"
      ::
      :+  ~2000.1.5
          %db1
          "INSERT INTO db1..my-table-2 (col1, col2) ".
          "VALUES (~zod, 'cord2')"
      ::
      [~2000.1.6 %db1 "CREATE NAMESPACE ref"]
      ::
      :+  ~2000.1.7
          %db1
          "CREATE TABLE db1..my-table-4 (col1 @p, col2 @t, col3 @ud) ".
          "PRIMARY KEY (col1, col3)"
      ::
      :+  ~2000.1.8
          %db1
          "INSERT INTO db1..my-table-4 (col1, col2, col3) ".
          "VALUES (~zod, 'cord2', 42)"
      ::
      :+  ~2000.1.9
          %db1
          "CREATE TABLE db1.ref.my-table-4 (col1 @p, col2 @t, col3 @ud) ".
          "PRIMARY KEY (col1, col3)"
      ::
      :+  ~2000.1.10
          %db1
          "DROP TABLE FORCE db1..my-table-4"
      ::
      [~2000.1.11 %db1 "FROM sys.data-log SELECT *"]
      ::
      [~2000.1.12 %db1 "FROM sys.data-log AS OF ~2000.1.9 SELECT *"]
      ::
      :-  %results
          :~  [%action 'SELECT']
              :-  %result-set
                  :~  :-  %vector
                          :~  [%tmsp [~.da ~2000.1.9]]
                              [%ship [~.p 0]]
                              [%agent [~.ta '/test-agent']]
                              [%namespace [~.tas %ref]]
                              [%table [~.tas %my-table-4]]
                              [%row-count [~.ud 0]]
                              ==
                      :-  %vector
                          :~  [%tmsp [~.da ~2000.1.8]]
                              [%ship [~.p 0]]
                              [%agent [~.ta '/test-agent']]
                              [%namespace [~.tas %dbo]]
                              [%table [~.tas %my-table-4]]
                              [%row-count [~.ud 1]]
                              ==
                      :-  %vector
                          :~  [%tmsp [~.da ~2000.1.7]]
                              [%ship [~.p 0]]
                              [%agent [~.ta '/test-agent']]
                              [%namespace [~.tas %dbo]]
                              [%table [~.tas %my-table-4]]
                              [%row-count [~.ud 0]]
                              ==
                      :-  %vector
                          :~  [%tmsp [~.da ~2000.1.5]]
                              [%ship [~.p 0]]
                              [%agent [~.ta '/test-agent']]
                              [%namespace [~.tas %dbo]]
                              [%table [~.tas %my-table-2]]
                              [%row-count [~.ud 1]]
                              ==
                      :-  %vector
                          :~  [%tmsp [~.da ~2000.1.4]]
                              [%ship [~.p 0]]
                              [%agent [~.ta '/test-agent']]
                              [%namespace [~.tas %dbo]]
                              [%table [~.tas %my-table-2]]
                              [%row-count [~.ud 0]]
                              ==
                      :-  %vector
                          :~  [%tmsp [~.da ~2000.1.4]]
                              [%ship [~.p 0]]
                              [%agent [~.ta '/test-agent']]
                              [%namespace [~.tas %dbo]]
                              [%table [~.tas %my-table-3]]
                              [%row-count [~.ud 0]]
                              ==
                      :-  %vector
                          :~  [%tmsp [~.da ~2000.1.3]]
                              [%ship [~.p 0]]
                              [%agent [~.ta '/test-agent']]
                              [%namespace [~.tas %dbo]]
                              [%table [~.tas %my-table]]
                              [%row-count [~.ud 1]]
                              ==
                      :-  %vector
                          :~  [%tmsp [~.da ~2000.1.2]]
                              [%ship [~.p 0]]
                              [%agent [~.ta '/test-agent']]
                              [%namespace [~.tas %dbo]]
                              [%table [~.tas %my-table]]
                              [%row-count [~.ud 0]]
                              ==
                      ==
              [%server-time ~2000.1.11]
              [%relation-name 'db1.sys.data-log']
              [%schema-time ~2000.1.10]
              [%data-time ~2000.1.10]
              [%vector-count 8]
              ==
      ::
      :-  %results
          :~  [%action 'SELECT']
              :-  %result-set
                  :~  :-  %vector
                          :~  [%tmsp [~.da ~2000.1.9]]
                              [%ship [~.p 0]]
                              [%agent [~.ta '/test-agent']]
                          [%namespace [~.tas %ref]]
                          [%table [~.tas %my-table-4]]
                          [%row-count [~.ud 0]]
                          ==
                  :-  %vector
                      :~  [%tmsp [~.da ~2000.1.8]]
                          [%ship [~.p 0]]
                          [%agent [~.ta '/test-agent']]
                          [%namespace [~.tas %dbo]]
                          [%table [~.tas %my-table-4]]
                          [%row-count [~.ud 1]]
                          ==
                  :-  %vector
                      :~  [%tmsp [~.da ~2000.1.7]]
                          [%ship [~.p 0]]
                          [%agent [~.ta '/test-agent']]
                          [%namespace [~.tas %dbo]]
                          [%table [~.tas %my-table-4]]
                          [%row-count [~.ud 0]]
                          ==
                  :-  %vector
                      :~  [%tmsp [~.da ~2000.1.5]]
                          [%ship [~.p 0]]
                          [%agent [~.ta '/test-agent']]
                          [%namespace [~.tas %dbo]]
                          [%table [~.tas %my-table-2]]
                          [%row-count [~.ud 1]]
                          ==
                  :-  %vector
                      :~  [%tmsp [~.da ~2000.1.4]]
                          [%ship [~.p 0]]
                          [%agent [~.ta '/test-agent']]
                          [%namespace [~.tas %dbo]]
                          [%table [~.tas %my-table-2]]
                          [%row-count [~.ud 0]]
                          ==
                  :-  %vector
                      :~  [%tmsp [~.da ~2000.1.4]]
                          [%ship [~.p 0]]
                          [%agent [~.ta '/test-agent']]
                          [%namespace [~.tas %dbo]]
                          [%table [~.tas %my-table-3]]
                          [%row-count [~.ud 0]]
                          ==
                  :-  %vector
                      :~  [%tmsp [~.da ~2000.1.3]]
                          [%ship [~.p 0]]
                          [%agent [~.ta '/test-agent']]
                          [%namespace [~.tas %dbo]]
                          [%table [~.tas %my-table]]
                          [%row-count [~.ud 1]]
                          ==
                  :-  %vector
                      :~  [%tmsp [~.da ~2000.1.2]]
                          [%ship [~.p 0]]
                          [%agent [~.ta '/test-agent']]
                          [%namespace [~.tas %dbo]]
                          [%table [~.tas %my-table]]
                          [%row-count [~.ud 0]]
                          ==
                  ==
          [%server-time ~2000.1.12]
          [%relation-name 'db1.sys.data-log']
          [%schema-time ~2000.1.9]
          [%data-time ~2000.1.9]
          [%vector-count 8]
          ==
  ==
::
::  sys.data-log after TRUNCATE TABLE, now and AS OF
++  test-sys-data-log-04   ::  TRUNCATE TABLE
  =|  run=@ud
  %-  exec-9-2-ordered
  :*  run
      [~2000.1.1 %sys "CREATE DATABASE db1"]
      ::
      :+  ~2000.1.2
          %db1
          "CREATE TABLE db1..my-table (col1 @t, col2 @t) ".
          "PRIMARY KEY (col1, col2 DESC)"
      ::
      :+  ~2000.1.3
          %db1
          "INSERT INTO db1..my-table (col1, col2) ".
          "VALUES ('cord', 'cord2')"
      ::
      :+  ~2000.1.4
          %db1
          "CREATE TABLE db1..my-table-2 (col1 @p, col2 @t) ".
          "PRIMARY KEY (col1 desc, col2); ".
          "CREATE TABLE db1..my-table-3 (col1 @p, col2 @t, col3 @ud) ".
          "PRIMARY KEY (col1)"
      ::
      :+  ~2000.1.5
          %db1
          "INSERT INTO db1..my-table-2 (col1, col2) ".
          "VALUES (~zod, 'cord2')"
      ::
      [~2000.1.6 %db1 "CREATE NAMESPACE ref"]
      ::
      :+  ~2000.1.7
          %db1
          "CREATE TABLE db1..my-table-4 (col1 @p, col2 @t, col3 @ud) ".
          "PRIMARY KEY (col1, col3)"
      ::
      :+  ~2000.1.8
          %db1
          "INSERT INTO db1..my-table-4 (col1, col2, col3) ".
          "VALUES (~zod, 'cord2', 42)"
      ::
      :+  ~2000.1.9
          %db1
          "CREATE TABLE db1.ref.my-table-4 (col1 @p, col2 @t, col3 @ud) ".
          "PRIMARY KEY (col1, col3)"
      ::
      :+  ~2000.1.10
          %db1
          "TRUNCATE TABLE db1..my-table-4"
      ::
      [~2000.1.11 %db1 "FROM sys.data-log SELECT *"]
      ::
      [~2000.1.12 %db1 "FROM sys.data-log AS OF ~2000.1.8 SELECT *"]
      ::
      :-  %results
          :~  [%action 'SELECT']
              :-  %result-set
                  :~  :-  %vector
                          :~  [%tmsp [~.da ~2000.1.10]]
                              [%ship [~.p 0]]
                              [%agent [~.ta '/test-agent']]
                              [%namespace [~.tas %dbo]]
                              [%table [~.tas %my-table-4]]
                              [%row-count [~.ud 0]]
                              ==
                      :-  %vector
                          :~  [%tmsp [~.da ~2000.1.9]]
                              [%ship [~.p 0]]
                              [%agent [~.ta '/test-agent']]
                              [%namespace [~.tas %ref]]
                              [%table [~.tas %my-table-4]]
                              [%row-count [~.ud 0]]
                              ==
                      :-  %vector
                          :~  [%tmsp [~.da ~2000.1.8]]
                              [%ship [~.p 0]]
                              [%agent [~.ta '/test-agent']]
                              [%namespace [~.tas %dbo]]
                              [%table [~.tas %my-table-4]]
                              [%row-count [~.ud 1]]
                              ==
                      :-  %vector
                          :~  [%tmsp [~.da ~2000.1.7]]
                              [%ship [~.p 0]]
                              [%agent [~.ta '/test-agent']]
                              [%namespace [~.tas %dbo]]
                              [%table [~.tas %my-table-4]]
                              [%row-count [~.ud 0]]
                              ==
                      :-  %vector
                          :~  [%tmsp [~.da ~2000.1.5]]
                              [%ship [~.p 0]]
                              [%agent [~.ta '/test-agent']]
                              [%namespace [~.tas %dbo]]
                              [%table [~.tas %my-table-2]]
                              [%row-count [~.ud 1]]
                              ==
                      :-  %vector
                          :~  [%tmsp [~.da ~2000.1.4]]
                              [%ship [~.p 0]]
                              [%agent [~.ta '/test-agent']]
                              [%namespace [~.tas %dbo]]
                              [%table [~.tas %my-table-2]]
                              [%row-count [~.ud 0]]
                              ==
                      :-  %vector
                          :~  [%tmsp [~.da ~2000.1.4]]
                              [%ship [~.p 0]]
                              [%agent [~.ta '/test-agent']]
                              [%namespace [~.tas %dbo]]
                              [%table [~.tas %my-table-3]]
                              [%row-count [~.ud 0]]
                              ==
                      :-  %vector
                          :~  [%tmsp [~.da ~2000.1.3]]
                              [%ship [~.p 0]]
                              [%agent [~.ta '/test-agent']]
                              [%namespace [~.tas %dbo]]
                              [%table [~.tas %my-table]]
                              [%row-count [~.ud 1]]
                              ==
                      :-  %vector
                          :~  [%tmsp [~.da ~2000.1.2]]
                              [%ship [~.p 0]]
                              [%agent [~.ta '/test-agent']]
                              [%namespace [~.tas %dbo]]
                              [%table [~.tas %my-table]]
                              [%row-count [~.ud 0]]
                              ==
                      ==
              [%server-time ~2000.1.11]
              [%relation-name 'db1.sys.data-log']
              [%schema-time ~2000.1.9]
              [%data-time ~2000.1.10]
              [%vector-count 9]
              ==
      ::
      :-  %results
          :~  [%action 'SELECT']
              :-  %result-set
                  :~  :-  %vector
                          :~  [%tmsp [~.da ~2000.1.8]]
                              [%ship [~.p 0]]
                              [%agent [~.ta '/test-agent']]
                              [%namespace [~.tas %dbo]]
                              [%table [~.tas %my-table-4]]
                              [%row-count [~.ud 1]]
                              ==
                      :-  %vector
                          :~  [%tmsp [~.da ~2000.1.7]]
                              [%ship [~.p 0]]
                              [%agent [~.ta '/test-agent']]
                              [%namespace [~.tas %dbo]]
                              [%table [~.tas %my-table-4]]
                              [%row-count [~.ud 0]]
                              ==
                      :-  %vector
                          :~  [%tmsp [~.da ~2000.1.5]]
                              [%ship [~.p 0]]
                              [%agent [~.ta '/test-agent']]
                              [%namespace [~.tas %dbo]]
                              [%table [~.tas %my-table-2]]
                              [%row-count [~.ud 1]]
                              ==
                      :-  %vector
                          :~  [%tmsp [~.da ~2000.1.4]]
                              [%ship [~.p 0]]
                              [%agent [~.ta '/test-agent']]
                              [%namespace [~.tas %dbo]]
                              [%table [~.tas %my-table-2]]
                              [%row-count [~.ud 0]]
                              ==
                      :-  %vector
                          :~  [%tmsp [~.da ~2000.1.4]]
                              [%ship [~.p 0]]
                              [%agent [~.ta '/test-agent']]
                              [%namespace [~.tas %dbo]]
                              [%table [~.tas %my-table-3]]
                              [%row-count [~.ud 0]]
                              ==
                      :-  %vector
                          :~  [%tmsp [~.da ~2000.1.3]]
                              [%ship [~.p 0]]
                              [%agent [~.ta '/test-agent']]
                              [%namespace [~.tas %dbo]]
                              [%table [~.tas %my-table]]
                              [%row-count [~.ud 1]]
                              ==
                      :-  %vector
                          :~  [%tmsp [~.da ~2000.1.2]]
                              [%ship [~.p 0]]
                              [%agent [~.ta '/test-agent']]
                              [%namespace [~.tas %dbo]]
                              [%table [~.tas %my-table]]
                              [%row-count [~.ud 0]]
                              ==
                      ==
              [%server-time ~2000.1.12]
              [%relation-name 'db1.sys.data-log']
              [%schema-time ~2000.1.7]
              [%data-time ~2000.1.8]
              [%vector-count 7]
              ==
      ==
--
