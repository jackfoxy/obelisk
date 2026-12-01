::  urui-http: eyre response helpers.
::
::  Exact asset lookup and HTTP payloads; policy belongs to the consumer.
::
|%
::
+$  asset  [content-type=@t body=octs]
::
++  respond
  ::  Preserve the supplied content type, byte length, and body bytes.
  |=  [status=@ud =asset]
  ^-  simple-payload:http
  [[status ~[['content-type' content-type.asset]]] `body.asset]
::
++  asset-route
  ::  Suffixes are literal, including '' and '/'. Ignore only the query.
  ::  First matching entry wins; no prefix or directory fallback.
  |=  [base=@t url=@t assets=(list [suffix=@t =asset])]
  ^-  (unit asset)
  =/  raw=tape  (trip url)
  =/  query  (find "?" raw)
  =/  clean=@t  ?~(query url (crip (scag u.query raw)))
  |-  ^-  (unit asset)
  ?~  assets  ~
  ?:  =(clean (cat 3 base suffix.i.assets))  `asset.i.assets
  $(assets t.assets)
::
++  require-auth
  ::  The consumer supplies its refusal, including status and body policy.
  |=  $:  authenticated=?
          payload=simple-payload:http
          refused=simple-payload:http
      ==
  ^-  simple-payload:http
  ?:  authenticated  payload
  refused
::
++  docs-versioned
  ::  Stamp a `doc.toc` payload with `x-docs-version`, the hash of the
  ::  consumer's /doc subtree; urui-js puts it on every Help page address,
  ::  so changed docs miss every cache. ~ leaves the payload bare.
  ::
  ::  Scry the hash in the agent, never under a test bowl: a %cz scry at
  ::  another ship or a future case blocks, escapes `mole`, and kills the
  ::  `-test` thread.
  ::
  ::  Example:
  ::    =/  hash  (mole |.(.^(@uvI %cz (en-beam byk.bowl /doc))))
  ::    (docs-versioned (respond 200 asset) hash)
  |=  [payload=simple-payload:http hash=(unit @uvI)]
  ^-  simple-payload:http
  ?~  hash  payload
  =.  headers.response-header.payload
    :-  ['x-docs-version' (scot %uv u.hash)]
    headers.response-header.payload
  payload
::
++  give
  ::  The three cards that answer one eyre request: header, data, kick.
  ::
  ::  Example:
  ::    (give eyre-id (respond 200 asset))
  |=  [eyre-id=@ta =simple-payload:http]
  ^-  (list card:agent:gall)
  =/  =path  /http-response/[eyre-id]
  =/  header=cage
    [%http-response-header !>(response-header.simple-payload)]
  =/  data=cage  [%http-response-data !>(data.simple-payload)]
  :~  [%give %fact ~[path] header]
      [%give %fact ~[path] data]
      [%give %kick ~[path] ~]
  ==
--
