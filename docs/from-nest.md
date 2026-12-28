# Where everything from the NestJS boilerplate went

This application is a port of [awesome-nest-boilerplate](https://github.com/NarHakobyan/awesome-nest-boilerplate) at commit `8686be8`. Each row is something that repository does, where it lives now, and what proves that it works. Tests are named by file; `aorta/` is the framework.

We also ran both servers and sent them the same requests, with the original at commit `28bc9bb`. Users, posts and pages have the same fields in both. The main differences in what clients receive are listed at the end.

## Files

`src/` has the same folders and files as the original, with their names in snake_case, as `blood guide naming` asks: `post.controller.ts` is `post_controller.blood`, `auth.controller.spec.ts` is `auth_controller_tests.blood`, and `health-checker/` is `health_checker/`. These files are somewhere else, or have no equivalent:

| Original | Now |
|---|---|
| `src/decorators/`, `src/guards/`, `src/interceptors/`, `src/validators/`, `src/providers/` | In the framework, `aorta` |
| `src/filters/bad-request.filter.ts`, `src/modules/auth/public.strategy.ts` | In the framework, `aorta` |
| `src/filters/constraint-errors.ts` | Handled where a user is registered, in `src/modules/auth/auth_controller.blood` |
| `src/common/abstract-client.service.ts`, `src/exceptions/page-type.exception.ts` | `aorta.nats` |
| `ormconfig.ts` | `entities()` in `src/database/migrations.blood`, and the settings |
| `src/entity-subscribers/user-subscriber.ts` | `hash_password` in `src/common/utils.blood`, called when registering |
| `src/shared/services/generator.service.ts` | `aorta.Id` |
| `src/database/migrations/` | The same folder, with short numbers instead of timestamps. `src/database/migrations.blood` runs them |
| `src/modules/post/commands/`, `src/modules/user/commands/` | `post_commands.blood` and `user_commands.blood` in the same folders: a command and its handler are one function |
| `src/modules/post/queries/` | `post_queries.blood` in the same folder |
| `src/common/dto/page.dto.ts` | `UserPage` and `PostPage`, beside `UserView` and `PostView` |
| `src/modules/post/dtos/post-page-options.dto.ts`, `src/modules/user/dtos/users-page-options.dto.ts` | Both only extended `src/common/dto/page_options_dto.blood`, which is used directly |
| `src/modules/post/dtos/update-post.dto.ts` | `create_post_dto.blood`: an update replaces all texts |
| `src/common/dto/page-options.dto.spec.ts` | `src/modules/user/user_controller_tests.blood` |
| `src/common/request-validation.spec.ts` | Not needed: a type without rules can't be a request body |
| `src/modules/health-checker/health-checker.module.ts`, `src/shared/shared.module.ts` | `src/app_module.blood`, because these parts are made with settings |
| `src/common/abstract.entity.ts`, `src/common/dto/abstract.dto.ts`, `src/common/dto/base.dto.ts` | No base classes in Blood: each struct lists its fields |
| `src/interfaces/`, `src/types.ts`, `src/boilerplate.polyfill.ts`, `src/metadata.ts`, `src/snake-naming.strategy.ts`, `src/test.ts` | Only needed by TypeScript or TypeORM |
| `test/` | The `_tests.blood` files send real requests to the whole application |

Only here: `src/tools/` has the command-line programs, and `src/test_support_tests.blood` has what tests share.

## Routes

| Original | Now | Proof |
|---|---|---|
| `POST /auth/register`, JSON or a form with an `avatar` | `src/modules/auth/auth_controller.blood` | `auth_controller_tests`, `aws_s3_service_tests` |
| `POST /auth/login` | `src/modules/auth/auth_controller.blood` | `auth_controller_tests` |
| `GET /v1/auth/me` | `src/modules/auth/auth_controller.blood` | `auth_controller_tests` |
| `GET /users`, `GET /users/:id` | `src/modules/user/user_controller.blood` | `user_controller_tests` |
| `GET /users/admin` | `src/modules/user/user_controller.blood` | `user_controller_tests` |
| `POST`, `GET`, `PUT` and `DELETE` on `/posts`. Changing a post takes its author or an admin | `src/modules/post/post_controller.blood` | `post_controller_tests` |
| `GET /health` | `src/modules/health_checker/health_checker_controller.blood` | `health_checker_controller_tests` |
| `GET /documentation` and `/documentation-json` | `src/setup_swagger.blood` | `setup_swagger_tests` |

## Server

| Original | Now | Proof |
|---|---|---|
| CORS with allowed origins | `aorta.Options.cors` | `aorta/response_tests` |
| Helmet | `aorta/response.blood`, with Helmet 8's default headers | `aorta/response_tests` |
| `compression` | `aorta/response.blood` | `aorta/response_tests` |
| `morgan` | The access log in `aorta/app.blood`, without query strings | `aorta/access_log_tests` |
| `trust proxy` | `BEHIND_PROXY`, off by default | `aorta/rate_limit_tests` |
| `@nestjs/throttler` | `aorta.RateLimiter` | `aorta/rate_limit_tests` |
| Route versions (`@Version`) | A mount at `/v1` in `src/app_module.blood` | `auth_controller_tests` |
| Shutdown hooks | `aorta.serve` finishes open requests | Tried by hand |
| `ConfigModule`, `ApiConfigService` | `src/shared/services/api_config_service.blood`, `aorta.config` | `aorta/config_tests` |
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
| `PageOptionsDto`, `PageDto`, `PageMetaDto`, `paginate`, `searchByString` | `src/common/dto/`, `src/modules/user/user_service.blood` | `user_controller_tests` |
| Exception filters and error codes such as `error.userNotFound` | `aorta.refuse`, `src/exceptions/` | `aorta/scope_tests` |
| Constraint names to `error.unique.email` | `src/modules/auth/auth_controller.blood` | `auth_controller_tests` |
| File uploads (`@ApiFile`) | `aorta.read_form` | `aorta/form_tests` |
| Swagger decorators | Derived from the types, access rules and comments | `aorta/docs_tests` |

## Users, posts and languages

| Original | Now | Proof |
|---|---|---|
| JWT with a key pair | `src/modules/auth/auth_service.blood` and `jwt_strategy.blood`, [with EdDSA](adr/0002-sign-tokens-with-eddsa.md) | `auth_controller_tests` |
| Password hashing on save | `src/common/utils.blood`, with Argon2id | `auth_controller_tests` |
| `@Auth`, `RolesGuard`, `@PublicRoute` | `@aorta.roles`, `@aorta.signed_in`, `@aorta.public`; a route without one doesn't compile | `aorta/guard_tests`, `aorta/refusals` |
| `@AuthUser` | `aorta.CurrentUser` | `aorta/guard_tests` |
| Commands and queries (`@nestjs/cqrs`) | `UserCommands`, `PostCommands` and `PostQueries`: services, without a bus | `post_controller_tests` |
| Events (`@nestjs/cqrs`) | `aorta.events`, ready to use. Nothing here publishes one, as in the original | `aorta/bus_tests`, `aorta/handler_tests` |
| `nestjs-i18n`, `TranslationService` | `src/shared/services/translation_service.blood`, `src/i18n/` | `user_controller_tests` |
| Choosing a language from headers or `?lang` | `aorta.CurrentLanguage` | `aorta/scope_tests` |
| A text in every language (`@TranslationsField`) | `src/modules/post/post_service.blood` | `post_controller_tests` |
| Translated entities | `src/modules/post/post_translation_entity.blood` | `post_controller_tests` |
| `AwsS3Service`, `ValidatorService` | `src/shared/services/aws_s3_service.blood` and `validator_service.blood`, `aorta.s3` | `aws_s3_service_tests`, `aorta/s3_tests` with Amazon's own examples |
| S3 URL helpers | `Bucket.public_url` and `Bucket.key_of` | `aorta/s3_tests` |
| Ids, codes and passwords (`GeneratorProvider`) | `aorta.Id`, `aorta.verification_code`, `random_password`, `random_text` | `aorta/random_tests` |

## Database and other services

| Original | Now | Proof |
|---|---|---|
| PostgreSQL through TypeORM | `aorta.orm`, on Blood's `sql` and `sql.pg` | Every test in `src/` |
| Entities with ids, timestamps and relations | `@derive(aorta.orm.Entity)` on `UserEntity`, `UserSettingsEntity`, `PostEntity` and `PostTranslationEntity` | `aorta/table_tests`, `migrations_tests` |
| The query builder: `leftJoinAndSelect`, `where`, `orWhere`, `skip`, `take` | `query()` with `with`, `filter`, `any_of` and `page` | `aorta/query_tests` |
| `save`, `merge` and `remove` | `insert`, `change` and `delete`, which name what they write | `aorta/write_tests` |
| `TypeOrmModule.forRoot`, `forFeature` and `@InjectRepository` | `provide { sql.pg.Pooled(pool) }`, and functions with `needs { sql.Db }` | Every test in `src/` |
| `@Transactional` | `sql.tx_write` | `auth_controller_tests` |
| Migrations on start; run, revert and show | `src/database/migrations.blood`, `app.tools.migrate`, `aorta.orm` | `migrations_tests`, `aorta/migration_tests` |
| `migration:generate`, also with `--check` | `app.tools.migrate`, with `generate` and `check` | `aorta/compare_tests`, `migrations_tests` |
| `migration:run --fake` | `app.tools.migrate`, with `mark` | `aorta/migration_tests`, `migrations_tests` |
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
| `save()` that finds out what changed, cascades in the application, subscribers and lazy relations | [Entities don't track changes](../aorta/docs/adr/0003-entities-dont-track-changes.md) |
| Entity inheritance and `synchronize` | [They're left out on purpose](../aorta/docs/adr/0007-cover-what-applications-need.md). [What to do instead of these and others](../aorta/README.md#coming-from-typeorm) |
| Sagas and aggregate roots of `@nestjs/cqrs` | The original has none. [An event handler can run commands](../aorta/README.md#coming-from-nestjscqrs), and [entities don't track changes](../aorta/docs/adr/0003-entities-dont-track-changes.md) |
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
