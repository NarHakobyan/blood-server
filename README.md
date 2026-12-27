# blood-server

An example HTTP application in [Blood](https://github.com/anomalyco/blood), and the workspace where its framework, [aorta](https://github.com/NarHakobyan/aorta), is developed. The framework is a git submodule in `aorta/`.

> **Experimental.** Blood is pre-alpha and changes without backward compatibility. Don't use this in production.

## Run it

You need Blood 0.0.25 and Clang 16 or newer.

```sh
git clone --recurse-submodules https://github.com/NarHakobyan/blood-server.git
cd blood-server
blood pkg fetch
blood test
blood run app.main
curl http://localhost:8080/health   # in another terminal
```

If you cloned without `--recurse-submodules`, run `git submodule update --init`.

## Work on the framework

Edits in `aorta/` reach the app straight away. Commit and push inside `aorta/` first, then commit the updated submodule here. [Why it's one submodule](docs/adr/0001-mount-the-framework-as-one-submodule.md).

## Status

Today the app serves `GET /health`. It will become a notes API with users and an admin role, kept in memory, that uses every feature of aorta v0.1.

## License

MIT
