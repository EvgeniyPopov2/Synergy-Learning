# Кейс-задача №4 — WEB-приложение регистрации заявок

Тема приложения — регистрация обращений сотрудников в ИТ-службу. Пользователь
заполняет небольшую форму, после чего заявка сохраняется в MS SQL Server. На
главной странице выводятся последние обращения, а сотрудник ИТ может изменить
их статус.

Проект сделан как ISAPI-приложение WebBroker для Delphi 10.2. В IIS оно
публикуется как библиотека `HelpDesk.dll`. Работа с MS SQL Server выполняется
через FireDAC.

## Что реализовано

- создание заявки с обязательными полями;
- вывод последних 100 заявок;
- изменение статуса заявки;
- приоритеты `low`, `normal`, `high`, `critical`;
- проверка длины и состава входных значений;
- параметризованные SQL-запросы;
- экранирование данных перед выводом в HTML;
- Windows Authentication в IIS;
- подключение к SQL Server без пароля в исходном коде.

Это учебный прототип. Он показывает общую архитектуру и не заменяет готовую
ITSM-систему: в нём пока нет каталога услуг, SLA, базы знаний, вложений и
разделения ролей внутри приложения.

## Структура

```text
task4/
├── analysis.md                 анализ готовых WEB-систем
├── database/
│   └── schema.sql              схема MS SQL Server
├── deploy/
│   ├── app.ini.example         настройки подключения
│   ├── deployment.md           порядок публикации
│   └── web.config              настройки IIS
├── src/
│   ├── HelpDesk.dpr            ISAPI-библиотека
│   ├── RequestRepository.pas   работа с MS SQL Server
│   └── WebModuleUnit.pas       маршруты и HTML-интерфейс
└── test-plan.md                проверки приложения
```

## Маршруты

| Метод | Адрес | Назначение |
|---|---|---|
| `GET` | `/HelpDesk.dll/` | форма и список заявок |
| `POST` | `/HelpDesk.dll/requests` | создание заявки |
| `POST` | `/HelpDesk.dll/requests/status` | изменение статуса |

## Быстрый запуск

1. Выполнить `database/schema.sql` в SQL Server Management Studio.
2. Открыть `src/HelpDesk.dpr` в Delphi 10.2 и собрать конфигурацию Release Win64.
3. Создать каталог `C:\inetpub\PracticeHelpDesk\bin` и скопировать в него DLL.
4. Скопировать `deploy/app.ini.example` под именем `app.ini`, указать SQL Server.
5. Настроить IIS по инструкции `deploy/deployment.md`.
6. Открыть `http://localhost/PracticeHelpDesk/HelpDesk.dll/`.

Пароль к базе данных в файлах проекта не хранится. Приложение использует
Windows Integrated Authentication от имени пула IIS.

## Материалы кейса

- [Анализ готовых решений](analysis.md)
- [Инструкция по развертыванию](deploy/deployment.md)
- [План проверки](test-plan.md)

