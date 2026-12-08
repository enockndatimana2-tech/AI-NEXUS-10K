# AI NEXUS 10K Privacy Policy

**Effective date: 8 December 2026**

This policy explains what the current AI NEXUS 10K app and backend are designed to process. It should be reviewed and updated whenever the app adds new providers, analytics, storage, or permissions.

## 1. Information we process

- **Account details:** email address, account identifier, account creation time, and a password hash and salt. The backend hashes passwords using PBKDF2-HMAC-SHA256; it does not store the original password in the users table.
- **Basic usage events:** account registration and login, dashboard opens, chat sends, integration searches, and discovery views. These events are associated with the signed-in account and used for the account activity summary and platform analytics. The event records do not contain the text of the chat message.
- **AI chat content:** when you send a message, the app sends the conversation messages needed for that request to the AI provider configured by the service operator. The current chat route does not write the message text to the app's account database. The provider processes the request under its own terms and privacy practices.
- **Local terminal bridge:** if you choose to use the Termux bridge, the app sends the selected, allowlisted diagnostic command and authentication token to the bridge on the same Android device through localhost. The bridge returns command output to the app. The bridge is intended to listen only on 127.0.0.1 and is not intended to expose a shell over the public internet.
- **Optional device unlock:** if you enable biometric unlock, Android's system authentication prompt verifies a biometric or device credential locally. AI NEXUS receives only the success/failure result; biometric templates and face images are not accessed or uploaded by this feature. The setting is stored in Android secure storage on the device.
- **Optional voice features:** if you use speech input, the app requests microphone access and uses Android speech-recognition services. Spoken replies use the device's text-to-speech service. Processing may depend on your Android device and selected speech service.

## 2. How information is used

We use this information to create and authenticate accounts, provide AI chat, display account activity, operate the integration catalogue, protect the service, and troubleshoot reliability and security issues.

## 3. Sharing and service providers

- Account and usage data are processed by the AI NEXUS 10K backend host and its configured database/storage provider.
- Chat messages are sent to the AI provider configured by the service operator. The operator may configure an OpenAI-compatible provider endpoint. Review that provider's privacy terms before sending confidential information.
- Android speech-recognition and text-to-speech services may process voice input according to the provider and device settings you choose.
- The app does not sell personal information as a feature of the current implementation. We do not intentionally disclose account details to advertisers.

## 4. Storage and security

Passwords are stored as salted password hashes, not plaintext. Authentication uses signed bearer sessions with a seven-day expiry. The mobile app uses secure device storage for its session, local bridge credentials, and the optional biometric-unlock preference where supported. Android performs biometric/device-credential verification locally; the app does not store biometric templates. The backend database is stored by the hosting environment and may use its persistent storage.

No internet-connected service or device is guaranteed to be completely secure. Do not submit passwords, API keys, financial details, private records, or other sensitive information in AI chat or terminal commands.

## 5. Retention and account requests

Account and usage records remain in the backend database until they are deleted by the service operator or removed under an applicable retention process. The current app does not yet provide a self-service account deletion or data export control. To ask about access, correction, or deletion, contact the app publisher through the contact details published with the official app distribution. Requests may require verification.

Chat content is forwarded to the configured AI provider. The current backend chat route does not save chat message text in the AI NEXUS account database; provider-side retention is governed by that provider's policies and settings.

## 6. Your choices

You can choose not to create an account, not to enable biometric unlock, not to use voice features, and not to connect the local Termux bridge. You can disable biometric unlock in Profile → Biometric unlock & security. You can stop using the app and sign out. Android settings can be used to revoke microphone permission. Do not connect the bridge unless you understand and trust the commands it permits.

## 7. Children

The service is not designed to knowingly collect personal information from children in circumstances where parental consent is required. If you believe a child has provided personal information, contact the app publisher using the official distribution contact details.

## 8. Changes

This policy may change as the app develops. The effective date above will be updated when material changes are made. Continued use after an update is subject to the revised policy where permitted by law.

## 9. Contact

For privacy questions or requests, contact the AI NEXUS 10K project publisher through the contact details published with the official app distribution.

**Important:** This policy describes the current implementation and is not legal advice. The publisher should obtain a jurisdiction-specific legal review and publish a monitored privacy contact before public release.
