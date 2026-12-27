; extends

; \W rather than \s, because \s does not match the line break after an opening """
; Uppercase only, so prose such as "Select an option" stays a plain string
((string
  .
  (string_start)
  .
  (string_content) @_first @injection.content
  [
    (interpolation)
    (string_content) @injection.content
  ]*) @_string
  (#not-has-parent? @_string concatenated_string)
  (#match? @_first "\\v^\\W*(ALTER|CREATE|DELETE FROM|DROP|INSERT|PRAGMA|REPLACE INTO|SELECT|UPDATE|WITH)\\W")
  (#set! injection.language "sql")
  (#set! injection.include-children))

; Adjacent strings form one statement, identified by the first string
((concatenated_string
  .
  (string
    .
    (string_start)
    .
    (string_content) @_first @injection.content)
  (string
    (string_content) @injection.content)+)
  (#match? @_first "\\v^\\W*(ALTER|CREATE|DELETE FROM|DROP|INSERT|PRAGMA|REPLACE INTO|SELECT|UPDATE|WITH)\\W")
  (#set! injection.language "sql")
  (#set! injection.include-children))
