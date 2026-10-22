# Документация VontaqFS

**Language:** [EN](Home) | [RU](Home-RU)

---

**VontaqFS** — локальный Runtime и Windows-приложение для хранения данных независимых приложений и плагинов. Все интеграции используют единый публичный SDK `@vontaq/fs` независимо от своего хоста. Пользователь управляет сопряжениями, разрешениями на папки, данными и удалением через Desktop.

**Версии:** Desktop/Runtime **0.2.6** · SDK **0.2.5** · HTTP protocol **v1** · переносимый формат **v1** · внутренняя SQLite registry **v3**.

### С чего начать

| Нужно… | Раздел |
|---|---|
| Научиться пользоваться программой | [README пользователя](https://github.com/kraupins/VontaqFS#readme), [Desktop: руководство](Desktop-User-Guide-RU) |
| Подключить приложение | [Быстрый старт](Getting-Started-RU), [Сопряжение и доступ](Connection-and-Pairing-RU) |
| Хранить файлы и данные | [Файлы, KV и spaces](Files-KV-and-Spaces-RU), [Потоки](Large-Files-Progress-and-Cancellation-RU) |
| Работать с папками ОС | [Импорт и экспорт](Native-Import-Export-RU), [Форматы и профили](Custom-Formats-and-Export-RU) |
| Обработать частичный результат | [Batch и writeTree](Batch-and-WriteTree-RU), [Восстановление](PUT-POST-Transport-and-Recovery-RU) |
| Узнать ограничения | [Возможности и лимиты](Capabilities-and-Limits-RU), [Безопасность](Security-Model-RU) |
| Решить ошибку | [Диагностика](Troubleshooting-RU), [Справочник ошибок](Errors-and-Troubleshooting-RU) |
| Найти метод SDK | [Справочник API](API-Reference-RU) |

### Как устроен продукт

`Приложение или плагин → публичный SDK → авторизованный локальный Runtime → изолированное space`.

Каждое приложение имеет собственную идентичность и набор пространств; разрешения на обычные папки ОС выдаются через системный диалог. Неавторизованный HTTP-клиент не получает доступ к чужому хранилищу.

> Отзыв доступа **не** удаляет данные. Удаление space или приложения — отдельное действие Desktop. Потерянный ответ не доказывает неуспех записи. Production `durableReplay` не включён.

[Репозиторий](https://github.com/kraupins/VontaqFS) · [SDK в npm](https://www.npmjs.com/package/@vontaq/fs) · [Ошибки и предложения](https://github.com/kraupins/VontaqFS/issues)

---

[Главная](Home-RU) · [English home](Home)
