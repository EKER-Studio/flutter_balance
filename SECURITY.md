# Security Policy

## Supported Versions

Only the latest released version of Balance receives security updates.

| Version | Supported          |
| ------- | ------------------ |
| 1.3.x   | :white_check_mark: |
| < 1.3   | :x:                |

## Reporting a Vulnerability

We take the security and privacy of user health data very seriously.

If you believe you have discovered a security vulnerability in Balance, please do NOT create a public issue on GitHub. Instead, report it privately:

1. Send an email to **security@ekerstudio.com** (or open a private security advisory on GitHub).
2. Include a detailed description of the vulnerability, steps to reproduce, and potential impact.
3. Allow up to 48 hours for an initial response from the development team.
4. We will coordinate a fix and release before any public disclosure.

## Security Architecture Highlights

- **Local-First & Offline:** Health data (weight records, heights, notes) never leaves the device unless explicitly exported by the user.
- **AES-256 Field Encryption:** Weight values and notes are encrypted with AES-256 before they are written to Isar; encryption keys are isolated in platform-native hardware keychains (Android Keystore / iOS Keychain). The Isar database file itself is not encrypted, and record IDs plus measurement timestamps remain stored in plaintext to support indexed queries.
- **Local Settings:** UI preferences persisted through `HydratedBloc` (including height and target weight) are stored unencrypted on the device and are not covered by the field-level encryption above.
- **Privacy-First Analytics:** Telemetry events never log sensitive biometric or health indicators (weight values, BMI, target goals).

## Plaintext Settings: Risk Acceptance

The `HydratedBloc` JSON file lives in the application documents directory. Android cloud backup and device transfer are disabled, and iOS excludes that directory from iCloud/iTunes backup before Isar opens. The file nevertheless stores the following attributes in clear text:

- Height and target weight.
- Weight goal mode, measurement unit, weekly pace window, and preferred first day of week.
- Health-sync enablement, transient API availability, and the last successful sync timestamp.
- Biometric-lock, onboarding, notification, and telemetry preferences.

**Why this is accepted**

- The complete measurement history, including weight values and free-text notes, remains encrypted with AES-256 field encryption. The plaintext settings are coarse attributes rather than a record of the user's health over time.
- `HydratedBloc` must be readable before the rest of the app initializes, including before the Isar database and its hardware-backed key flow are available. Encrypting the settings file would introduce a second key/bootstrap dependency and a migration risk for existing users.
- The file is protected by the Android/iOS application sandbox, and platform backups are disabled as described above. An attacker who can read it already has code execution or filesystem access within the app sandbox.

**Residual risk**

On a rooted or jailbroken device, or through an OS-level sandbox escape, an attacker could read the plaintext settings. That exposure is limited to the attributes listed above; it does not reveal the encrypted measurement history or encryption keys.

**Review triggers**

Revisit this acceptance if any of the following change: measurement-level health data is added to the settings file, backups are re-enabled, HydratedBloc storage moves outside the sandboxed documents directory, or the app begins storing additional sensitive identifiers. At that point, encrypt the settings payload with the existing secure-key flow and plan a migration for existing installs.

