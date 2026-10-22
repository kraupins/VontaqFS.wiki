# Версия 0.2.3 (история)

**Language:** [EN](Release-0.2.3) | [RU](Release-0.2.3-RU)

---

**Историческая версия**, актуальная — [0.2.6](Release-0.2.6-RU).

0.2.3 добавила авторизованную бинарную передачу PUT/POST для отдельных подключений и status/reconciliation потока. Методы объявляются при pairing и выбираются в Desktop Settings согласно политике. Старый PUT-only pairing не получает POST без повторного разрешения, автоматического обходного fallback нет. Тогда появилась registry v2; в текущем Runtime используется **Registry v3**. Публичный HTTP protocol и переносимый Storage Format оставались v1.

См. [Транспорт и восстановление](PUT-POST-Transport-and-Recovery-RU) и [Changelog](https://github.com/kraupins/VontaqFS/blob/main/CHANGELOG.md).

---

[Главная](Home-RU) · [English home](Home)
