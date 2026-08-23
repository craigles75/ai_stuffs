# Stack supplement: Go

Layer these idiom-specific checks on top of the base review. Apply the ones
relevant to the diff; don't force items the code doesn't touch.

## Code review
- **Error handling:** every error checked or explicitly discarded with a reason;
  wrap with `fmt.Errorf("...: %w", err)` and enough context to locate the
  failure; match with `errors.Is`/`errors.As`, never string comparison; no
  `panic` for expected failures (reserve it for programmer error).
- **Goroutines & concurrency:** every goroutine has a defined exit path —
  context cancellation, closed channel, or `WaitGroup` — no leaks on early
  return; only the sender closes a channel; shared state guarded by a mutex or
  confined to one goroutine (would `-race` pass?); loop variables captured
  correctly (pre-1.22 `for` semantics).
- **Context:** `ctx context.Context` as the first parameter, propagated down the
  call chain, not stored in structs; long or blocking operations honor
  cancellation and deadlines.
- **Interfaces & API:** accept interfaces, return concrete types; interfaces
  small and defined at the consumer, not preemptively at the producer.
- **Resources & data:** `defer` cleanup adjacent to acquisition; `Close` errors
  checked on writes; watch `append` aliasing a shared backing array, writes to
  nil maps, and copied mutexes/sync types.
- **Structure:** clear package names (no `util` grab-bags); leave formatting to
  `gofmt` and don't nitpick what `golangci-lint` owns.

## Security
- **Injection:** `database/sql` placeholders, never `fmt.Sprintf`-built SQL;
  `exec.Command` with an argv list, not `sh -c` with user input.
- **Paths & archives:** user-supplied paths validated against traversal
  (`filepath.IsLocal`/`filepath.Clean` inside a root); archive extraction
  guarded against zip-slip.
- **HTTP:** `http.Client` and server have timeouts (`ReadHeaderTimeout` etc.);
  request bodies capped (`http.MaxBytesReader`); SSRF guards on user-supplied
  URLs.
- **Crypto:** `crypto/rand` (not `math/rand`) for anything secret; token/MAC
  comparison via `subtle.ConstantTimeCompare`; no `InsecureSkipVerify` outside
  tests.
- **Output encoding:** `html/template` (auto-escaping), not `text/template`, for
  HTML; `template.HTML` only on trusted content.
- **Input sizing:** integer conversions and allocation sizes from untrusted
  input bounds-checked; secrets from env/secret store, never in code.

## Testing
- Table-driven tests with `t.Run` subtests exercising real behavior; suite runs
  clean under `go test -race`; `t.Parallel()` where safe. A regression test must
  fail against the bug it guards.
