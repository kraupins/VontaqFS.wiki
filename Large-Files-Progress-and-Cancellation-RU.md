# Большие файлы, прогресс и отмена

**Language:** [EN](Large-Files-Progress-and-Cancellation) | [RU](Large-Files-Progress-and-Cancellation-RU)

---

`writeFile()` самостоятельно выбирает прямой или потоковый режим. Для постепенной работы с большими файлами используйте stream API; содержимое остаётся непрозрачным набором байтов.

```ts
const writer = await fs.files.createWriter('/large/output.bin');
try { await writer.write(partA); await writer.write(partB); await writer.commit(); }
catch (error) {
  // Результат commit может быть неизвестен; не повторяйте с новым ID вслепую.
  const status = await writer.status().catch(() => null);
  console.warn('Нужна сверка статуса', status, error);
  throw error;
}
const reader = await fs.files.createReader('/large/output.bin');
try {
  for (;;) { const chunk = await reader.read(); if (chunk === null) break; consume(chunk); }
} finally { await reader.close(); }
```

Используйте `OperationOptions.progress`, `presentation: 'silent' | 'client'` и `AbortSignal` для запроса отмены. **Отмена не гарантирует откат**. Если сеть пропала при `write`/`commit`/`abort`, выясните статус той же операции. Отсутствие ответа — не подтверждение отмены.

Ориентир прямой записи: **256 КиБ**, максимум stream chunk **512 КиБ**, лимит materialization **64 МиБ**, максимальный файл **16 ГиБ**. Берите значения из экспортируемых констант `VONTAQ_FS_*`. Большие файлы лучше читать частями. Подробности PUT/POST: [Транспорт и восстановление](PUT-POST-Transport-and-Recovery-RU).

---

[Главная](Home-RU) · [English home](Home)
