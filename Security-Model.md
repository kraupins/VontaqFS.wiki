# Security Model / Модель безопасности

> **Since VontaqFS 0.2.3 / Начиная с 0.2.3:** Authorized binary PUT/POST streaming and status-based recovery require compatible Runtime/Desktop/SDK versions (0.2.3 or newer). Previously approved pairings remain PUT-only until reauthorization. [Transport & Recovery](PUT-POST-Transport-and-Recovery) explains permissions and registry v2 migration.


## EN

VontaqFS is designed around a narrow local boundary rather than arbitrary filesystem access.

## Application isolation

Pairing and storage are scoped to the application identity. An integration should use a stable `externalId`; unrelated applications do not share pairing credentials or application-owned spaces by default.

## Loopback runtime identity

The SDK does not trust any HTTP service merely because it answers on localhost. Connection discovery includes runtime identity verification and protocol checks before saved credentials are reused.

## Pairing credentials

The client-local `stateStore` holds SDK pairing state. VontaqFS stores credential verification material rather than exposing plaintext pairing secrets through diagnostics/backups.

A revoked pairing surfaces `AUTH_REVOKED` and invalidates active runtime access.

## No arbitrary OS paths

Normal SDK calls work with logical VontaqFS paths. Native filesystem interaction is mediated by user selection and opaque directory grant IDs.

Integrations should never build hidden APIs around absolute Windows/macOS paths to bypass the grant model.

## Opaque bytes

Binary/custom payloads can be marked `opaque`. VontaqFS preserves payload bytes; format metadata is presentation metadata and does not authorize parsing arbitrary content.

## Backup/security boundary

Portable storage backup intentionally excludes pairing credentials. Restoring user data must not silently restore application trust credentials.

## Recommendations for integrations

- keep `stateStore` private to the application;
- use stable application IDs;
- feature-detect optional capabilities;
- validate data before deserializing application-defined formats;
- use CAS/ETag options for concurrent state;
- use snapshots before destructive migrations;
- surface user-visible permission/revocation events rather than hiding them.

---

---

## RU

VontaqFS строится вокруг узкой локальной trust boundary, а не произвольного доступа к файловой системе.

## Изоляция приложений

Pairing и storage имеют scope application identity. Интеграция должна использовать стабильный `externalId`; разные приложения по умолчанию не делят pairing credentials и application-owned spaces.

## Проверка identity локального runtime

SDK не доверяет HTTP-сервису только потому, что тот отвечает на localhost. Discovery включает runtime identity verification и protocol checks до повторного использования сохранённых credentials.

## Pairing credentials

Client-local `stateStore` хранит SDK pairing state. VontaqFS хранит verification material и не раскрывает plaintext pairing secrets через diagnostics/backups.

Отозванный pairing возвращает `AUTH_REVOKED` и немедленно прекращает активный runtime access.

## Нет произвольных путей ОС

Обычные SDK-вызовы используют логические VontaqFS paths. Native filesystem interaction проходит через выбор пользователя и opaque directory grant IDs.

Интеграциям нельзя строить скрытые API на абсолютных Windows/macOS paths для обхода grant model.

## Непрозрачные bytes

Binary/custom payload можно пометить `opaque`. VontaqFS сохраняет bytes без изменения; format metadata — presentation metadata и не даёт runtime разрешения интерпретировать произвольное содержимое.

## Граница backup/security

Portable storage backup намеренно исключает pairing credentials. Restore пользовательских данных не должен молча восстанавливать application trust.

## Рекомендации интеграциям

- хранить `stateStore` как приватное состояние приложения;
- использовать стабильные application IDs;
- проверять optional capabilities через `capabilities()`;
- валидировать данные перед десериализацией application-defined formats;
- использовать CAS/ETag options при конкурентной записи;
- создавать snapshots перед destructive migrations;
- показывать пользователю permission/revocation events, а не скрывать их;
- не использовать `Math.random()` или timestamps как замену cryptographically secure random source;
- не обходить SDK endpoint identity verification и pairing.
