# Stack supplement: Python (Django / Flask / FastAPI)

Layer these idiom-specific checks on top of the base review. Apply the ones
relevant to the diff; note which web framework is in play.

## Code review
- **Types & contracts:** type hints on public functions; run clean under the
  project's `mypy`/`pyright` if configured; avoid `Any` at boundaries.
- **Classic footguns:** no mutable default arguments (`def f(x=[])`); close
  resources via context managers (`with`); prefer `dataclass`/`pydantic` models
  over ad-hoc dicts; catch specific exceptions, never bare `except:`.
- **ORM:** watch for **N+1 queries** — Django `select_related`/`prefetch_related`,
  SQLAlchemy eager loading; avoid queries in loops.
- **Async:** no blocking I/O (sync DB/`requests`, `time.sleep`) inside `async`
  paths; don't mix sync and async ORM sessions.
- **Structure:** functions do one thing; comprehensions stay readable; leave
  PEP-8/formatting to the formatter (don't nitpick what `black`/`ruff` owns).

## Security
- **Injection:** parameterized queries / ORM, never f-string/`%`-built SQL;
  `subprocess` without `shell=True` and with a list argv (no command injection);
  no `eval`/`exec` on untrusted input.
- **Deserialization:** no `pickle.loads`, `yaml.load` (use `safe_load`), or
  untrusted `marshal` on external data.
- **Template injection / XSS:** Jinja autoescaping on; Django `mark_safe`/`|safe`
  only on trusted content.
- **Framework specifics:** Django — CSRF middleware intact, `.raw()`/`extra()`
  parameterized, `DEBUG=False` in prod, `ALLOWED_HOSTS` set, permissions checked
  (not just login). Flask — no `debug=True` in prod, CSRF on forms. FastAPI —
  dependencies enforce auth, Pydantic validates input.
- **Requests & paths:** outbound HTTP has timeouts and (for user-supplied URLs)
  SSRF guards; file paths validated against traversal; secrets from env/secret
  store, never in code.

## Testing
- `pytest` with fixtures exercising real behavior (a test DB, not heavy mocking).
  A regression test must fail against the bug it guards.
