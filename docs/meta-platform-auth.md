# Meta Platform authentication and online play

Venture already has a Meta account sign-in path. The launcher obtains the account credential through Meta's sign-in flow, keeps it in its credential store, and supplies it to the runtime through the launcher/runtime broker. For a game with a known Meta app ID, the Platform provider obtains the app-scoped identity and application token, then serves the Platform SDK's user and User Proof requests. The runtime logs only response status and field names; it must never log an account token, app token, or nonce value.

## What User Proof means

Meta documents `GetUserProof()` as a nonce-based identity check for the game's own backend:

1. The client obtains a User Proof nonce and its Meta user ID.
2. The game sends both to its backend.
3. The backend validates the nonce with Meta's `user_nonce_validate` server-to-server API, using the game's own server credential.
4. The nonce is single-use. Validation confirms the Meta identity; it does not replace the game's entitlement check.

See Meta's [User Verification guide](https://developers.meta.com/vr/documentation/android-apps/ps-ownership/) and [Platform SDK GetUserProof reference](https://developers.meta.com/vr/reference/platform/v209/function_o_v_r_requests_user_8h_ovr_user_get_user_proof/).

## What this does not provide

A Meta access token or User Proof nonce is not a universal PlayFab, Photon, EOS, or game-account token. Each title may combine Meta identity verification with its own account service, server-issued session, entitlement checks, anti-cheat or device-integrity checks. A successful Meta Platform login therefore does not guarantee that the game's multiplayer backend will accept the session.

Venture must not invent a Meta token, reuse a single-use nonce, expose the account token to a game backend, or pretend that a desktop environment passed Quest-only device-integrity checks. When multiplayer fails, diagnose the specific game's next authentication step from its logs and use the service's supported integration. The Meta token and nonce stay inside the Meta Platform compatibility path.
