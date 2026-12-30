# Per-app Dev Identity

Dev Identity is a local compatibility mode for imported development builds and apps that do not use the Meta Store.

## Enable it

- Open an imported game's page, open **More options**, and choose **Use dev identity**.
- A package with a `.dev` namespace segment may prompt once before its first launch.
- From the command line: `venture-cli play GAME --dev-identity`.
- Disable it with `venture-cli play GAME --no-dev-identity`, or use **Turn off dev identity** in the game's menu.

The setting is saved per app. It is intentionally limited to unlinked local imports; Store-linked games keep the normal Meta account, entitlement and purchase path.

## What it provides

The runtime supplies a local Developer user, a stable numeric ID, a dummy local access token and nonce, empty purchase history, and local responses for supported identity, leaderboard, achievement and social calls. A few environment variables can adjust the local test identity and answer latency:

- `VENTURE_DEV_USER_ID`
- `VENTURE_DEV_USER_ALIAS`
- `VENTURE_DEV_USER_NAME`
- `VENTURE_DEV_LATENCY_MS`

The dummy token and nonce are not Meta credentials. Dev Identity does not contact Meta, validate ownership, or create a login accepted by a game's online backend. It is not a multiplayer workaround. Use the normal Meta sign-in for Store titles and for testing real Meta user verification.
