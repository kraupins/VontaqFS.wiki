# Коды ошибок и восстановление

**Language:** [EN](Errors-and-Troubleshooting) | [RU](Errors-and-Troubleshooting-RU)

---

`VontaqFSError.code` — программный контракт ошибки. **Не** сравнивайте англоязычный текст. Точный код зависит от маршрута и состояния; таблица — ориентир, не полный перечень.

| Категория / пример | Что делать |
|---|---|
| `RUNTIME_UNREACHABLE` / timeout | Проверьте Desktop/endpoint; выполнявшаяся запись могла успеть завершиться |
| Pairing отозван / доступ запрещён | Попросите пользователя подтвердить приложение заново; файлы не удаляйте |
| Конфликт / `ifMatch` / `ifVersion` | Перечитайте значение; согласуйте изменение |
| Недостаточно места / квоты | Освободите место, проверьте исходную операцию перед повтором |
| `PARTIALLY_APPLIED` | Учитывайте подтверждённый префикс и неопределённые шаги |
| `RECOVERY_REQUIRED`, `RECONCILING`, `NEEDS_REPAIR` | Сохраните доказательства, используйте статус/Repair; не выдавайте фиктивный успех |
| Отмена | Запрос отмены — не доказательство отката или терминального статуса |
| Отмена системного диалога | Отнеситесь как к решению пользователя; не подставляйте другое разрешение |

```ts
import { isVontaqFSError } from '@vontaq/fs';
try { await fs.files.writeText('/notes.txt', 'hello'); }
catch (error) {
  if (isVontaqFSError(error)) console.error(error.code);
  throw error;
}
```

После потерянного stream commit проверьте `writer.status()`. Для long job используйте исходные IDs и статус/resume; отсутствие ACK не равно доказанному отказу. Пользователь может выгрузить обезличенный отчёт: **Settings → Diagnostics → Export diagnostic report**. [Пошаговая диагностика](Troubleshooting-RU).

---

[Главная](Home-RU) · [English home](Home)
