# Data Engineering Journey

Практический репозиторий по Data Engineering: Python, PostgreSQL, SQL и разработка надёжных ETL-пайплайнов.

Моя цель — стать Data Engineer, способным самостоятельно проектировать, разрабатывать, тестировать и поддерживать процессы обработки данных. Открыт к стажировкам и Junior Data Engineer позициям.

## Tech Stack

| Направление | Технологии и навыки |
|---|---|
| Programming | Python, Pandas, Psycopg 3 |
| Databases | PostgreSQL, SQL, PL/pgSQL |
| Data Engineering | ETL/ELT, Incremental Loading, Watermarks, UPSERT, Idempotency |
| Reliability | Transactions, Concurrency, Data Quality, Error Handling, Logging |
| Testing | pytest, Unit & Integration Testing |
| Tools | Git, GitHub, VS Code, python-dotenv |

## Repository Structure

| Каталог | Назначение |
|---|---|
| [`data-engineering/`](data-engineering/) | SQL, ETL, обработка данных и инженерная практика |
| [`python-core/`](python-core/) | Python, структуры данных, функции, файлы и тестирование |
| [`data-engineering/WC + SR/`](data-engineering/WC%20%2B%20SR/) | Weekly Challenges и самостоятельные задания |
| [`sql/`](sql/) | SQL-скрипты |

## Selected Work

| Практическая работа | Реализованные механизмы |
|---|---|
| [Day 108 — Python Transaction Handling](data-engineering/day108/day108.py) | Psycopg, COMMIT/ROLLBACK, обработка исключений, Data Quality Gates, параметризованные запросы |
| [Day 106 — Pipeline Concurrency](data-engineering/day106/queries_day106.sql) | Row-level locking, конкурентное выполнение, атомарность, recovery и lock timeout |
| [Day 74 — Incremental Loading](data-engineering/day74/queries_day74.sql) | Composite Watermark, UPSERT, идемпотентность и quarantine |
| [Day 72 — Data Quality](data-engineering/WC%20%2B%20SR/day72_WC/queries.sql) | Сопоставление ожидаемых и фактических данных, SQL-проверки качества |
| [Day 33 — Python Data Pipeline](data-engineering/day33/) | CSV ingestion, Pandas, validation, transformation, quarantine и pytest |

Репозиторий содержит учебные реализации и эксперименты, а не готовые production-системы. Ранние работы сохранены для демонстрации развития навыков.

## Local Setup

Требования: Git, Python 3.14 и PostgreSQL для заданий, использующих базу данных.

### Database Baseline

[Transaction Pipeline Setup](sql/setup_transaction_pipeline.sql) — актуальная структура и тестовые данные для продолжения практики Python + PostgreSQL.

Baseline обновляется по пятницам для синхронизации учебного окружения между компьютерами.

Первоначальный Setup предназначен для базы, в которой соответствующие таблицы ещё не существуют. Существующие данные не перезаписываются.

### 1. Установка (Windows / PowerShell)

```powershell
git clone https://github.com/satu1ka/data-career-journey.git
cd data-career-journey
py -3.14 -m venv .venv
.\.venv\Scripts\Activate.ps1
python -m pip install -r requirements-dev.txt
python -m pip check
```

### 2. Настройка PostgreSQL

Создайте локальный `.env` на основе шаблона, если файл ещё не существует:

```powershell
if (-not (Test-Path data-engineering/.env)) {
    Copy-Item data-engineering/.env.example data-engineering/.env
}
```

Укажите параметры подключения к своему PostgreSQL. Перед запуском упражнений подготовьте необходимые таблицы и тестовые данные с помощью соответствующих SQL-скриптов.

`.env`, виртуальное окружение и сгенерированные отчёты не публикуются в Git. Секреты загружаются через environment variables. Содержимое локальной базы данных не синхронизируется через Git.

## Current Focus

Интеграция Python и PostgreSQL, переиспользуемые транзакционные операции, Data Quality, обработка ошибок и тестирование пайплайнов.
