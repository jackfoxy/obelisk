/+  *test, umd=urui-markdown
|%
::
++  has
  ::  Whether `text` contains `part`.
  |=  [text=@t part=tape]
  ^-  ?
  ?=(^ (find part (trip text)))
::
++  test-gfm-rendering
  ^-  tang
  =/  got=(unit @t)
    %-  render:umd
    '''
    # Heading

    **bold**, *em* and ~~gone~~

    - [x] done

    | A | B |
    | --- | --- |
    | 1 | 2 |
    '''
  ?~  got  (expect !>(|))
  %-  zing
  %+  turn
    ^-  (list tape)
    :~  "<h1>"  "<strong>bold</strong>"  "<em>em</em>"  "<del>gone</del>"
        "<table>"  "disabled="
    ==
  |=(part=tape (expect !>((has u.got part))))
::
++  test-wrapped-markdown-forms
  ::  Parser and renderer expressions the vendored copy rewrapped.
  ^-  tang
  =/  cases=(list [source=@t part=@t])
    :~  ['[a](https://example.com "title")' 'title="title"']
        ['[a](https://example.com \'title\')' 'title="title"']
        ['[a](https://example.com (title))' 'title="title"']
        ['`code`' '<code>code</code>']
        ['[a][ID]\0a\0a[id]: https://example.com' 'href="https://example.com"']
        ['~~~txt\0acode\0a~~~' 'class="language-txt"']
        ['| Left | Right |\0a| :--- | ---: |\0a| a | b |' 'align="right"']
    ==
  %-  zing
  %+  turn  cases
  |=  [source=@t part=@t]
  ^-  tang
  =/  got=(unit @t)  (render:umd source)
  ?~  got  (expect !>(|))
  (expect !>((has u.got (trip part))))
::
++  test-keeps-safe-links-only
  ::  http(s), mailto and relative links stay; other schemes go.
  ^-  tang
  =/  html
    %-  need
    %-  render:umd
    '[a](https://example.com) [b](javascript:alert(1)) [c](notes.md)'
  ;:  weld
    (expect !>((has html "href=\"https://example.com\"")))
    (expect !>((has html "href=\"notes.md\"")))
    (expect !>(!(has html "javascript")))
  ==
::
++  test-restrict-html
  ^-  tang
  =/  input=manx
    ;div
      ;script: alert(1)
      ;img(src "javascript:alert(1)", onerror "alert(1)");
      ;a(href "https://example.com", onclick "alert(1)"): link
      ;input(type "text", value "editable");
    ==
  =/  got=tape  (en-xml:html (clean:umd input))
  ;:  weld
    (expect !>(=(~ (find "<script" got))))
    (expect !>(=(~ (find "javascript:" got))))
    (expect !>(=(~ (find "onerror" got))))
    (expect !>(=(~ (find "onclick" got))))
    (expect !>(?=(^ (find "https://example.com" got))))
    (expect !>(?=(^ (find "disabled=" got))))
  ==
::
++  test-drops-unknown-tags
  ^-  tang
  =/  html  (need (render:umd '<script>alert(1)</script>\0a\0atext'))
  (expect !>(!(has html "<script")))
::
++  test-url-policy
  ^-  tang
  ;:  weld
    (expect !>((safe-url:umd "https://example.com/a")))
    (expect !>((safe-url:umd "../image.png")))
    (expect !>(!(safe-url:umd "javascript:alert(1)")))
    (expect !>(!(safe-url:umd "data:text/html,hello")))
    (expect !>(!(safe-url:umd "java\0ascript:alert(1)")))
  ==
::
++  test-refuses-over-limit
  ^-  tang
  (expect-eq !>(~) !>((render:umd (fil 3 +(limit:umd) 'a'))))
--
