# Quest-first launch and authentication preflight

This is the first, deliberately limited stage of a Quest-assisted authentication
workflow. Venture can find an ADB-connected headset, confirm that a game's
Android package is installed, and launch the original package on the headset.
The user can then complete the game's normal Meta sign-in and entitlement flow
on the genuine device.

## Commands

From a terminal, using the built `venture-cli.exe`:

```powershell
venture-cli quest devices
venture-cli quest inspect "Gorilla Tag"
venture-cli quest launch "Gorilla Tag"
```

When more than one device is connected, select one explicitly:

```powershell
venture-cli quest launch "Gorilla Tag" --serial YOUR_ADB_SERIAL
```

USB debugging must be enabled and the headset must authorize this computer.
The ADB executable can be selected with:

```powershell
venture-cli settings set adb "C:\\Android\\Sdk\\platform-tools\\adb.exe"
```

## What this stage verifies

- ADB can see the Quest and the device is in the `device` state.
- The selected game's package is installed on that Quest.
- The package version code and installed APK count/size can be inspected.
- Android can be asked to launch the installed package's own launcher activity.

Package presence is **not** proof of Store ownership. This stage does not claim
that entitlement, user identity, Device Application Integrity, or multiplayer
authentication succeeded.

## Why Venture does not copy an app token out of the Quest

Meta's Device Application Integrity API is called by the Android application
itself using `getIntegrityToken(challengeNonce)`. The challenge is supplied by
the application's trusted backend; the returned JWT is bound to the integrity
claims for the requesting package/signing certificate and the supplied nonce.
The backend must validate the JWT and the nonce. See:

- <https://developers.meta.com/vr/documentation/android-apps/ps-attestation-api/>
- <https://developers.meta.com/vr/reference/platform-android/v77/classcom_meta_horizon_platform_ovr_requests_device_application_integrity/>
- <https://developers.meta.com/vr/resources/protecting-your-app/>

Meta User Proof is a separate mechanism. Its nonce is single-use and is
validated server-to-server; it is not a reusable login token:
<https://developers.meta.com/vr/documentation/android-apps/ps-ownership/>.

For these reasons, merely launching a third-party game on the Quest does not
give Venture a supported way to read that game's private tokens, obtain the
backend's challenge, or replay its attestation later from Windows. Venture does
not inspect another app's private process memory, private files, or credential
store, and it does not fabricate Meta tokens.

## What is needed for a real Quest-to-PC multiplayer handoff

A reusable PC session requires cooperation from the game's backend (or an
official SDK/service integration supported by that game). A safe flow would
look like this:

1. The game's backend creates a short-lived, one-time pairing challenge.
2. The authentic Quest app completes its own user, entitlement, and device
   integrity checks and submits the results to its backend.
3. The backend verifies those proofs and explicitly authorizes a PC session.
4. Venture exchanges the one-time pairing code with that backend through the
   game's documented integration and receives a PC-scoped session.
5. The backend can revoke or expire that PC session independently.

The attestation JWT itself is not a generic bearer token for every game's
multiplayer service. If a game's backend does not offer a PC session handoff,
Venture cannot create one client-side. In that case the game can still be
launched and authenticated natively on the Quest, but online play from Windows
remains unsupported unless the developer provides an integration.

## Current implementation boundary

The `quest devices`, `quest inspect`, and `quest launch` commands implement
device discovery, package inspection, and native launch only. They do not yet
create a multiplayer authorization profile or persist authentication material.
This boundary is intentional: no credential is saved unless a game's backend
provides a documented, verifiable handoff protocol.
