; extends

; Declaração de classe (ciano sublinhado) e superclasse (verde sublinhado)
(class_definition
  name: (identifier) @type.class.def)

(class_definition
  superclasses: (argument_list
    (_) @type.class.super))

; self em laranja apenas na assinatura dos parâmetros do def
(parameters
  (identifier) @variable.parameter)
(parameters
  (typed_parameter
    (identifier) @variable.parameter))
(parameters
  (default_parameter
    name: (identifier) @variable.parameter))
(parameters
  (typed_default_parameter
    name: (identifier) @variable.parameter))

; args e kwargs em laranja
(parameters
  (list_splat_pattern
    (identifier) @variable.parameter))
(parameters
  (dictionary_splat_pattern
    (identifier) @variable.parameter))

; Setinha de retorno (->) tratada como delimitador branco
"->" @punctuation.delimiter

; Exceções nativas em ciano (separadas de int/str/list/dict em verde)
((identifier) @type.exception.builtin
  (#any-of? @type.exception.builtin
    "BaseException" "Exception" "ArithmeticError" "AssertionError"
    "AttributeError" "EOFError" "ImportError" "ModuleNotFoundError"
    "IndexError" "KeyError" "KeyboardInterrupt" "MemoryError"
    "NameError" "NotImplementedError" "OSError" "OverflowError"
    "RuntimeError" "RecursionError" "StopIteration" "SyntaxError"
    "IndentationError" "SystemError" "SystemExit" "TypeError"
    "UnboundLocalError" "UnicodeError" "ValueError" "ZeroDivisionError"))
