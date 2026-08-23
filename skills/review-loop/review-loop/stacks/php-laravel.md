# Stack supplement: PHP / Laravel

Layer these idiom-specific checks on top of the base review. Apply the ones
relevant to the diff.

## Code review
- **Modern PHP:** typed properties, parameter/return types, enums over magic
  constants, readonly where apt, constructor property promotion; `declare(strict_types=1)`
  where the project uses it.
- **Eloquent / DB:** watch for **N+1 queries** — eager-load (`with()`) related
  models accessed in loops; avoid queries inside Blade loops; use chunking for
  large sets. Prefer query-builder/Eloquent over raw SQL.
- **Fat controllers:** business logic belongs in actions/services/jobs, not
  controllers; validation belongs in Form Requests, not inline.
- **Framework fit:** use Collections idiomatically; config read via `config()`
  not `env()` outside config files (env is uncached in production); events/jobs
  for side effects; resource classes for API shaping.
- **Migrations:** reversible (`down()`), and safe on large tables (index/column
  changes).

## Security
- **Mass assignment:** models define `$fillable` (allowlist) or a deliberate
  `$guarded`; no `Model::create($request->all())` on unfiltered input.
- **SQL injection:** no user input interpolated into `DB::raw()`, `whereRaw()`,
  `orderByRaw()` — use bindings/parameters.
- **XSS in Blade:** `{{ }}` (escaped) by default; every `{!! !!}` (unescaped)
  must be sanitized/trusted.
- **Authorization:** state-changing routes behind auth middleware; per-record
  access enforced via Policies/Gates (guard against IDOR), not just
  "is authenticated".
- **CSRF:** web forms/state-changing POSTs protected (not excluded in
  `VerifyCsrfToken` without cause).
- **Input & files:** validated via Form Requests; uploads checked for
  type/size/path; no path traversal in storage paths.
- **Secrets & SSRF:** no credentials in code/repo; outbound HTTP to
  user-supplied URLs guarded; debug/`APP_DEBUG` off in production paths.

## Testing
- Feature tests exercise real routes with `RefreshDatabase` and factories rather
  than over-mocking Eloquent. A regression test must fail against the bug.
