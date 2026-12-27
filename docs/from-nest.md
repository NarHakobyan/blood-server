# Where everything from the NestJS boilerplate went

This application is a port of [awesome-nest-boilerplate](https://github.com/NarHakobyan/awesome-nest-boilerplate) at commit `28bc9bb`. Each row is something that repository does, where it lives now, and what proves that it works. Tests are named by file; `aorta/` is the framework.

We also ran both servers and sent them the same requests. Users, posts and pages have the same fields in both. The main differences in what clients receive are listed at the end.

## Routes

| Original | Now | Proof |
|---|---|---|
| `POST /auth/register`, JSON or a form with an `avatar` | `app/auth/auth.blood` | `auth_tests`, `images_tests` |
| `POST /auth/login` | `app/auth/auth.blood` | `auth_tests` |
| `GET /v1/auth/me` | `app/auth/auth.blood` | `auth_tests` |
| `GET /users`, `GET /users/:id` | `app/users/users.blood` | `users_tests` |
| `GET /users/admin` | `app/users/users.blood` | `users_tests` |
| `POST`, `GET`, `PUT` and `DELETE` on `/posts`. Changing a post takes its author or an admin | `app/posts/posts.blood` | `posts_tests` |
| `GET /health` | `app/health/health.blood` | `health_tests` |
| `GET /documentation` and `/documentation-json` | `app/docs/docs.blood` | `docs_tests` |

## Server

| Original | Now | Proof |
|---|---|---|
| CORS with allowed origins | `aorta.Options.cors` | `aorta/response_tests` |
| Helmet | `aorta/response.blood`, with Helmet 8's default headers | `aorta/response_tests` |
| `compression` | `aorta/response.blood` | `aorta/response_tests` |
| `morgan` | The access log in `aorta/app.blood`, without query strings | `aorta/access_log_tests` |
| `trust proxy` | `BEHIND_PROXY`, off by default | `aorta/rate_limit_tests` |
| `@nestjs/throttler` | `aorta.RateLimiter` | `aorta/rate_limit_tests` |
| Route versions (`@Version`) | A mount at `/v1` in `app/root.blood` | `auth_tests` |
| Shutdown hooks | `aorta.serve` finishes open requests | Tried by hand |
| `ConfigModule`, `ApiConfigService` | `app/settings.blood`, `aorta.config` | `aorta/config_tests` |
| Request context (`nestjs-cls`) | `aorta.RequestScope` | `aorta/scope_tests` |

## Requests and responses

| Original | Now | Proof |
|---|---|---|
| `ValidationPipe` with a whitelist | `@derive(aorta.Input)` | `aorta/input_tests` |
| Field decorators for text, numbers, booleans, enums, dates, nested objects and lists | Field types; a rule is a refined type | `aorta/input_tests` |
| Email, password, phone, URL, UUID and `tmp/` keys | `aorta.Email`, `Password`, `Phone`, `Url`, `Id`, `TmpKey` | `aorta/input_tests` |
| LinkedIn, Facebook, Instagram, Twitter, YouTube and website fields | `type LinkedIn = str where aorta.is_page_on(self, "linkedin.com")` | `aorta/input_tests` |
| `Trim`, `ToLowerCase`, `ToUpperCase`, `LinkCleanupTransform`, `PhoneNumberSerializer` | `@aorta.Input(lower, upper, bare_link, compact)`; text is always trimmed | `aorta/input_tests` |
| `ToBoolean`, `ToInt`, `ToArray` | Query parameters are read as the field's type | `aorta/input_tests` |
| `SameAs`, `Exists`, `Unique` | `aorta.refuse_field` in the handler, which can look at anything | `aorta/scope_tests` |
| DTO classes and `toDto` | `@derive(aorta.Output)` | `aorta/docs_tests` |
| `PageOptionsDto`, `PageDto`, `PageMetaDto`, `paginate`, `searchByString` | `app/common/page.blood` | `users_tests` |
| Exception filters and error codes such as `error.userNotFound` | `aorta.refuse` | `aorta/scope_tests` |
| Constraint names to `error.unique.email` | `app/auth/auth.blood` | `auth_tests` |
| File uploads (`@ApiFile`) | `aorta.read_form` | `aorta/form_tests` |
| Swagger decorators | Derived from the types, access rules and comments | `aorta/docs_tests` |

## Users, posts and languages

| Original | Now | Proof |
|---|---|---|
| JWT with a key pair | `app/auth/tokens.blood`, [with EdDSA](adr/0002-sign-tokens-with-eddsa.md) | `auth_tests` |
| Password hashing on save | `app/auth/passwords.blood`, with Argon2id | `auth_tests` |
| `@Auth`, `RolesGuard`, `@PublicRoute` | `@aorta.roles`, `@aorta.signed_in`, `@aorta.public`; a route without one doesn't compile | `aorta/guard_tests`, `aorta/refusals` |
| `@AuthUser` | `aorta.CurrentUser` | `aorta/guard_tests` |
| Commands and queries (`@nestjs/cqrs`) | `UserCommands`, `PostCommands` and `PostQueries`: services, without a bus | `posts_tests` |
| `nestjs-i18n`, `TranslationService` | `app/i18n` | `users_tests` |
| Choosing a language from headers or `?lang` | `aorta.CurrentLanguage` | `aorta/scope_tests` |
| A text in every language (`@TranslationsField`) | `app/posts/posts.blood` | `posts_tests` |
| Translated entities | `app/posts/posts.blood` | `posts_tests` |
| `AwsS3Service`, `ValidatorService` | `app/images/images.blood`, `aorta.s3` | `images_tests`, `aorta/s3_tests` with Amazon's own examples |
| S3 URL helpers | `Bucket.public_url` and `Bucket.key_of` | `aorta/s3_tests` |
| Ids, codes and passwords (`GeneratorProvider`) | `aorta.Id`, `aorta.verification_code`, `random_password`, `random_text` | `aorta/random_tests` |

## Database and other services

| Original | Now | Proof |
|---|---|---|
| PostgreSQL through TypeORM | Blood's `sql` and `sql.pg`, with queries written as SQL | Every test in `app/` |
| Entities with ids and timestamps | `Account` and `PostRow` | `users_tests`, `posts_tests` |
| `@Transactional` | `sql.tx_write` | `auth_tests` |
| Migrations on start; run, revert and show | `app/database/migrations.blood`, `app.tools.migrate` | `migrations_tests` |
| Query logging | `ENABLE_ORM_LOGS` | Tried by hand |
| Asking other services through NATS | `aorta.nats` | `aorta/nats_tests`, and tried against a real server |

## Tools

| Original | Now |
|---|---|
| Resource generator | `blood run app.tools.generate.main -- Book books` |
| `docker-compose.yml`, `Dockerfile` | The same names |
| ESLint, Biome, Prettier | `blood lint` |
| Husky and commitlint | `.githooks` |
| `release-it` | `scripts/release.sh` |
| GitHub workflow and Dependabot | `.github` |
| Unit and end-to-end tests | `sh scripts/test.sh` |
| Using the API from an AI assistant | Still works: point the OpenAPI MCP server at `/documentation-json` |

## Not carried over

| Original | Why |
|---|---|
| About 20 packages that no code imports, such as Stripe, Firebase, BullMQ and the AI SDKs | There's nothing to port |
| The `agent` and `chat` modules in its README | They aren't in the repository |
| Node, Bun and Deno | Blood compiles to a program of its own |
| Hot reload with Vite | Blood has no equivalent. Restart after a change |
| Generating migrations from entities | There are no entities to compare with. The generator writes a first migration |
| `docker-compose_mysql.yml` | Blood's `sql` has no MySQL adapter |
| Listening for NATS messages | The original connects, but has no handlers |
| `findByUsernameOrEmail`, `fullName` | Nothing calls them, and `username` isn't a column |
| `ETag` headers, which Express adds by itself | Not implemented |
| The documentation site and editor settings | This folder and the READMEs replace the parts that still apply |

## What answers differently

- **Errors** have one shape: `{"title":"Not Found","status":404,"code":"error.userNotFound"}`. The codes are the same as before.
- **Wrong input** gets 422 with one entry per field.
- **An id that isn't a UUID** gets 404 instead of 400.
- **`POST /auth/login`** returns the user and the token. The original answered `{}` when we ran it, although its code describes the same fields.
- **`GET /posts/:id`** includes the title and description.
- **Dates in requests** need the form `2026-12-27` or `2026-12-27T18:30:00Z`.
- **Admins** can use everything users can.
- **`info` on a post** is translated.
- **Phone numbers** are checked for their shape, not against each country's numbering plan.
- **`/health`** only checks NATS when it's enabled.
