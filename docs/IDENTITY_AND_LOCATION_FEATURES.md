# Consent-Based Identity and Phone Location Features

Status: draft implementation. Phase 1 (optional local Android biometric/device-credential unlock) has been added to this feature branch and is awaiting CI and real-device verification. It is not merged or deployed. The remaining location and face-matching capabilities are not implemented.

## Scope

This feature set covers six user-requested capabilities:
1. Verification of an enrolled account holder.
2. Optional app unlock using Android device biometrics.
3. One-to-one face matching only when the person being checked has explicitly enrolled and consented.
4. Finding the signed-in owner's own phone.
5. Explicit, revocable location sharing with trusted contacts.
6. Location history only while the owner has enabled it.

## Security and privacy requirements

- Never identify an unknown person from a public image, camera feed, or photo collection.
- Never track a phone without the device owner's informed, revocable permission.
- Never expose a public location endpoint or accept a location update without an authenticated owner session.
- Require a clear foreground permission explanation before requesting location access. Background location is a separate opt-in and must not be required for basic app use.
- Show a persistent in-app sharing state, the recipient, and a one-tap stop-sharing control.
- Trusted contacts must accept an invitation; sharing must expire automatically unless renewed.
- Do not store raw face images or face embeddings on the backend. Prefer Android BiometricPrompt for app unlock; it verifies the device credential/biometric locally and does not provide the app with a reusable face identity.
- If actual face matching is added, keep matching on-device, use an established liveness-capable implementation, obtain separate explicit consent from each enrolled participant, and provide deletion/re-enrollment controls. Do not claim liveness from a simple blink or selfie check.
- Encrypt sensitive location records at rest, restrict access by owner and recipient grants, minimize precision/retention, and audit share creation/revocation without logging raw coordinates.
- Do not place biometric or location data in analytics, crash reports, logs, or AI prompts.
- Provide account deletion and data deletion workflows before production launch of these capabilities.

## Proposed architecture

### Android / Flutter
- Add an Identity & Privacy settings area.
- Use Android BiometricPrompt through a maintained Flutter plugin for optional local app unlock. Device support may be fingerprint, face, or PIN/pattern depending on Android hardware; the app must not promise face-only unlock.
- For phone location, request foreground location first. Add background location only for a clearly explained, user-enabled lost-phone or sharing mode.
- Use a foreground service with a persistent notification for active background sharing where Android requires it.
- Add a map view, last-updated timestamp, accuracy indicator, sharing recipient list, expiry, and Stop Sharing control.
- Make permission denial a supported state; the rest of the app must continue to work.

### FastAPI backend
- Add authenticated endpoints for device registration, owner location updates, current owner location, trusted-contact invitations, invitation acceptance, share revocation, and owner-authorized history retrieval.
- Every read must verify either owner identity or an active recipient grant. A random unguessable URL alone is not authorization.
- Enforce expiry, rate limits, coordinate validation, maximum history window, and deletion on revocation/retention expiry.
- Store minimal location records in a dedicated table; never expose admin-wide location browsing.
- Use a production database with migrations and encrypted storage before enabling this in a public deployment. Current SQLite persistence is not sufficient for a multi-user location-sharing service at scale.

### Face verification distinction
- Account authentication should remain email/password or supported passkeys.
- Device biometric unlock is local device authentication, not server-side face recognition.
- Consent-based one-to-one face matching is a separate, optional feature and must not be used to search for or identify strangers.
- A production liveness system requires a vetted SDK and security review; it must not be approximated with a basic camera snapshot.

## Delivery phases and acceptance checks

1. **Foundation:** design and privacy requirements are documented in this file.
2. **Local unlock:** implemented on this feature branch using Android's system authentication prompt, fallback to device credential, explicit opt-in/out, secure local preference storage, and a password sign-out fallback. CI and physical-device testing are still pending. No biometric data is sent to the backend.
3. **Owner phone location:** foreground location, owner-only map, accuracy/updated time, revoke permission handling.
4. **Trusted sharing:** invitation acceptance, expiry, active-sharing notification, immediate revocation, authorization tests.
5. **History:** explicit opt-in, bounded retention, owner-only history and deletion.
6. **Face enrollment/matching:** only after selecting and reviewing a vetted on-device/liveness provider, explicit participant consent, deletion, spoof-resistance testing, and privacy/security review.

## Release gate

Do not merge or deploy these features as production-ready until Android build and device tests pass. Location and face-matching phases additionally require API authorization tests, data-retention/deletion tests, and an independent security review.
