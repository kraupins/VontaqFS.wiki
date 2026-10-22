# Версия 0.2.6

**Language:** [EN](Release-0.2.6) | [RU](Release-0.2.6-RU)

---

**Desktop / Runtime 0.2.6 · TypeScript SDK 0.2.5.**

Основные изменения актуальной линейки:

- Улучшен учёт операций Runtime: долговечная идентичность, receipts, scoped history и escrow квоты во **внутренней Registry v3**.
- Безопаснее lifecycle: startup recovery до допуска запросов, ограниченная очистка, корректный shutdown/drain и события по владельцу.
- Управление через Desktop: отзыв pairing/папок, удаление spaces и приложений, Repair, диагностика, snapshots/backups, защита состояния updater.
- SDK: потоковый JSON encoder, ограниченные batch/read методы и явные resume/status методы. Публичная архитектура не привязана к хосту.
- HTTP protocol **v1** и переносимый Storage Format **v1** не изменились. **Production `durableReplay` выключен**; наличие внутренней v3 registry не равно публичной гарантии.

История: [0.2.4](Release-0.2.4-RU) и [0.2.3](Release-0.2.3-RU). [Changelog](https://github.com/kraupins/VontaqFS/blob/main/CHANGELOG.md).

---

[Главная](Home-RU) · [English home](Home)
