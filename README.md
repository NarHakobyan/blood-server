# blood-server

A web application in [Blood](https://github.com/anomalyco/blood) to start your own from: sign-up, sign-in, roles, posts in several languages, uploads, a PostgreSQL database and generated API documentation. It's a port of [awesome-nest-boilerplate](https://github.com/NarHakobyan/awesome-nest-boilerplate), and [this list](docs/from-nest.md) shows where each of its features went.

It's also where its framework, [aorta](https://github.com/NarHakobyan/aorta), is developed. The framework is a git submodule in `aorta/`.

> **Experimental.** Blood is pre-alpha and changes without backward compatibility. Its cryptography is unaudited, including the package that connects it to [AWS-LC](docs/adr/0003-use-aws-lc-for-cryptography.md), and a runtime trap in any handler stops the whole server. Don't use this in production.

## Run it

You need Blood 0.0.28, Clang 16 or newer, and Docker for the database.

```sh
git clone --recurse-submodules https://github.com/NarHakobyan/blood-server.git
cd blood-server
cp .env.example .env
blood pkg fetch
blood run app.tools.new_key.main     # put the line it prints into .env
```

Choose a `DB_PASSWORD` in `.env` too, then:

```sh
docker compose up -d --wait postgres
blood run app.main
```

The API is at [localhost:3000](http://localhost:3000/health) and its documentation at [localhost:3000/documentation](http://localhost:3000/documentation). The database is brought up to date on every start.

To run everything in containers instead, use `docker compose up`. If you cloned without `--recurse-submodules`, run `git submodule update --init` first.

## Everyday commands

| Command | What it does |
|---|---|
| `sh scripts/test.sh` | Runs all tests against a throwaway PostgreSQL in Docker |
| `blood check && blood lint` | Checks types and style |
| `blood run app.tools.generate.main -- Book books` | Writes a new module with its entity and tests, and says where to plug it in |
| `blood run app.tools.migrate.main -- generate add_price` | Writes the migration that makes the database match the entities |
| `blood run app.tools.migrate.main -- show` | Lists migrations; `run` and `revert` apply and undo them, and `check` says whether the entities and the database agree |
| `blood run app.tools.migrate.main -- mark 4` | Says that the migrations up to 4 have run, for a database that has their tables already. Then use `check` |
| `git config core.hooksPath .githooks` | Checks code and commit messages before each commit |
| `sh scripts/release.sh 1.2.3` | Makes a release commit and tag |

## Find your way

`src/` is laid out like [awesome-nest-boilerplate](https://github.com/NarHakobyan/awesome-nest-boilerplate), with the same folders and files, named in snake_case:

```
src/
├── main.blood                starts the server
├── app_module.blood          where each controller is mounted, and what a request is given
├── setup_swagger.blood       API documentation
├── common/                   paging, hashing and other shared code
│   └── dto/
├── constants/                roles, languages, order
├── database/
│   └── migrations/           one file for each migration
├── exceptions/  filters/     errors, and what clients are told about database errors
├── i18n/                     texts in each language
├── modules/
│   ├── auth/                 controller, service, JWT strategy, dto/
│   ├── health_checker/       controller, health_indicators/
│   ├── post/                 controller, service, entities, commands/, queries/, dtos/, exceptions/
│   └── user/                 controller, service, entity, commands/, dtos/
├── shared/services/          settings, translations, uploads to S3
└── tools/                    command-line programs
```

Decorators, guards, interceptors and validators are the framework's job, so they're in `aorta/`. [This list](docs/from-nest.md#files) covers every other file that moved.

Tests sit next to the code they test, in `*_tests.blood`.

## Change a table

1. Change its entity, such as `src/modules/post/post_entity.blood`. If you rename a field or a table, say what it was called: `@aorta.orm.Entity(was: "old_name")`.
2. Write the migration with `blood run app.tools.migrate.main -- generate <name>`. The database has to be running and up to date.
3. Read the file it wrote, and add it to the list in `src/database/migrations.blood`.

A new entity also goes in the list of `entities` in that file. A test fails while the entities and the migrations disagree. [How entities work](aorta/README.md#tables).

## Work on the framework

Edits in `aorta/` reach the app straight away. Commit and push inside `aorta/` first, then commit the updated submodule here. [Why it's one submodule](docs/adr/0001-mount-the-framework-as-one-submodule.md).

## License

MIT
