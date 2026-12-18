# Pure-Janet JetBrains-style language intelligence for ini.

(def- ini-keywords ["true" "false" "yes" "no" "on" "off"])
(def- ini-stdlib [])
(def- ini-symbol-rules [["[" "module"]])
(def- ini-import-prefixes [])

(def- ini-dup-key-inspection
  {:id "ini.duplicate-key"
   :severity "warning"
   :check (fn [buf _ _]
            (def lines (string/split "\n" (buffer/slice buf 0 (buffer/len buf))))
            (def seen @{})
            (def out @[])
            (var section "")
            (for i 0 (length lines)
              (def trimmed (string/trim (in lines i)))
              (cond
                (string/has-prefix? "[" trimmed) (set section trimmed)
                (or (empty? trimmed) (string/has-prefix? "#" trimmed) (string/has-prefix? ";" trimmed)) nil
                (when-let [sep (or (string/find "=" trimmed) (string/find ":" trimmed))]
                  (def k (string section "::" (string/trim (string/slice trimmed 0 sep))))
                  (if (get seen k)
                    (array/push out [(+ i 1) 0 (+ i 1) sep (string "Duplicate key: " (string/trim (string/slice trimmed 0 sep)))])
                    (put seen k true)))))
            out)})
(lang-intel/define "ini"
  {:keywords ini-keywords
    :completions (janet-intel/context-completions "ini" ini-stdlib)
    :formatter (fn [text &] (janet-format/clean text {:indent 2}))
    :analyze (fn [buf path text]
               (janet-intel/analyze-text "ini" buf path text ini-symbol-rules ini-import-prefixes))
    :hover (janet-intel/hover-with-ast "ini")
    :inspections [(janet-intel/todo-inspection "ini")
                  (janet-intel/trailing-ws-inspection "ini") ini-dup-key-inspection]
    :intentions [(janet-intel/flip-eq-intention "ini")
                 (janet-intel/doc-comment-intention "ini" ";")]})
