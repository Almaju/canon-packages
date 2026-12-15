# canon-packages

Canon packages that live outside [Canon](https://github.com/Almaju/canon)'s repository, so the language stays small.
Each top-level folder is one package with its sources under `src/` and its tests beside them (`*_test.can`).

| Package | What it gives |
|---|---|
| `rust/` | Rust source as tokens: `String -> Tokens`, each `Token` a `Kind` (`Kind -> Label` names it), its `Lexeme`, `Line` and byte `Offset`; `Origin()` is an empty token to start a fold from. Comments, doc comments, strings, raw strings, chars and lifetimes are told apart, so a rule never matches inside them by accident. |

Use one by linking or copying its `src/` into a project's `deps/<owner>/<name>@<version>/` and importing what you
use (`Tokens <- rust`; `canon check --fix` writes the imports). Run a package's tests with `canon test <package>/src`.
