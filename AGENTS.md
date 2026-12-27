This is a Blood workspace (`workspace.blood` lists member packages).
Run `blood guide` for syntax/laws, `blood guide std` for typed stdlib signatures, and `blood guide list` for all topics.
Run `blood check` after edits, and `sh scripts/test.sh` for the tests: they need the database it starts.

`aorta/` is a git submodule with its own repository. Commit and push there first, then commit the new submodule pointer here.
Use the words in `aorta/GLOSSARY.md`. Read `docs/adr/` and `aorta/docs/adr/` before changing the design.
`src/` keeps the folders and file names of awesome-nest-boilerplate, such as `post.controller.blood`, even where `blood guide naming` advises snake_case. `docs/from-nest.md` says which files differ and why.
Never change a migration that has run anywhere. Add a new file to `src/database/migrations/` and list it in `src/database/migrations.blood`.
