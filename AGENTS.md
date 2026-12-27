This is a Blood workspace (`workspace.blood` lists member packages).
Run `blood guide` for syntax/laws, `blood guide std` for typed stdlib signatures, and `blood guide list` for all topics.
Run `blood check` after edits, and `sh scripts/test.sh` for the tests: they need the database it starts.

`aorta/` is a git submodule with its own repository. Commit and push there first, then commit the new submodule pointer here.
Use the words in `aorta/GLOSSARY.md`. Read `docs/adr/` and `aorta/docs/adr/` before changing the design.
`src/` keeps the folders and files of awesome-nest-boilerplate, named in snake_case: `post.controller.ts` is `post_controller.blood`. `docs/from-nest.md` says which files differ and why.
Never change a migration that has run anywhere. To change a table, change its entity, run `blood run app.tools.migrate.main -- generate <name>` against a database that is up to date, read the file it writes to `src/database/migrations/` and list it in `src/database/migrations.blood`. New entities go in `entities()` there.
