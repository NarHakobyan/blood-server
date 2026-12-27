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
```

Then, in another terminal:

```sh
curl localhost:8080/health
curl -H 'Authorization: Bearer bob-token' -H 'Content-Type: application/json' -d '{"text":"milk"}' localhost:8080/notes
curl -H 'Authorization: Bearer bob-token' localhost:8080/notes
curl -X DELETE -H 'Authorization: Bearer ada-token' localhost:8080/notes/1
```

| Route | Who may call it |
|---|---|
| `GET /health` | Anyone |
| `GET /notes`, `POST /notes` | Any signed-in user |
| `DELETE /notes/{id}` | Admins |

The example knows two users: `ada-token` is an admin and `bob-token` isn't. Both tokens are public, so they protect nothing.

If you cloned without `--recurse-submodules`, run `git submodule update --init`.

## Work on the framework

Edits in `aorta/` reach the app straight away. Commit and push inside `aorta/` first, then commit the updated submodule here. [Why it's one submodule](docs/adr/0001-mount-the-framework-as-one-submodule.md).

## Status

A notes API with users and an admin role. Notes are kept in memory, so they're gone when the server stops. It will use every feature of aorta v0.1 as they arrive.

## License

MIT
