::  urui-markdown: Markdown previews rendered by the ship.
::
::  Parses with the vendored lib/markdown, from tinnus-napbus/urbit-markdown
::  `75f6922e7d` rewrapped to 80 columns, then keeps only an allowlist of
::  tags, attributes and URL schemes.  An app that renders gives its
::  urui-files policy `markdown` this +render; urui-files bounds the
::  source and the CPU, so this library stays out of apps that do not.
::
::  Example, after +make-policy:urui-files:
::    policy(markdown `[~s10 render:umd])
::
/+  md=markdown
|%
::
++  limit
  ::  Source bytes a preview renders, as +markdown-limit:urui-files.
  65.536
::
++  render
  ::  `text` as sanitized HTML, or ~ when it is too long or unparsed.
  |=  text=@t
  ^-  (unit @t)
  ?:  (gth (met 3 text) limit)  ~
  =/  parsed  (de:md text)
  ?~  parsed  ~
  `(crip (en-xml:html (clean (sail-en:md u.parsed))))
::
++  clean
  ::  Embedded HTML meets the same allowlist as generated Markdown; a
  ::  refused element becomes an empty span.
  |=  node=manx
  ^-  manx
  ?:  =(%$ n.g.node)  node
  ?.  ?=(@ n.g.node)  ;span;
  ?~  (find ~[n.g.node] tags)  ;span;
  ?:  =(%input n.g.node)
    ?:  (lien a.g.node |=([n=mane v=tape] =(%checked n)))
      ;input(type "checkbox", disabled "disabled", checked "checked");
    ;input(type "checkbox", disabled "disabled");
  =/  attrs=mart
    %+  skim  a.g.node
    |=  [n=mane v=tape]
    ?+  n  |
      ?(%alt %title %class %align %start %type %checked %disabled)  &
      ?(%href %src)  (safe-url v)
    ==
  [[n.g.node attrs] (turn c.node clean)]
::
++  tags
  ^-  (list @tas)
  :~  %div  %span  %p  %h1  %h2  %h3  %h4  %h5  %h6
      %em  %strong  %del  %strike  %s  %b  %i  %u
      %pre  %code  %blockquote  %ul  %ol  %li  %hr  %br
      %table  %thead  %tbody  %tr  %th  %td  %a  %img
      %input
  ==
::
++  safe-url
  ::  Relative, or http, https or mailto; no controls, spaces or `\`.
  |=  url=tape
  ^-  ?
  ?:  (lien url |=(c=@t |((lth c 33) =(c 127) =(c 92))))  |
  ?~  (find ":" url)  &
  %+  lien  `(list tape)`~["https://" "http://" "mailto:"]
  |=(prefix=tape =(prefix (scag (lent prefix) url)))
--
