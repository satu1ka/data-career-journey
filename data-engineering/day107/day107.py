# Quest 4 — First Independent Database Connection
# Задание
# Самостоятельно напиши Python-скрипт, который:
# 1. Подключается к нашей PostgreSQL.
# 2. Создаёт Cursor.
# 3. Получает и выводит название текущей базы данных.
# 4. Получает и выводит количество записей в day102_fact_orders.
# 5. Корректно завершает транзакцию и закрывает Cursor и Connection.

# 1
import os

import psycopg

# Set PGPASSWORD in your local environment before running this exercise.
pg_password = os.environ.get("PGPASSWORD")
if not pg_password:
    raise SystemExit("Set PGPASSWORD before running this script.")

conn = psycopg.connect(
    host="localhost",
    port=5432,
    dbname="postgres",
    user="postgres",
    password=pg_password,
)

# 2
cur = conn.cursor()

# # 3
# cur.execute("SELECT current_database()")

# db_name = cur.fetchone()

# print(f'Database: {db_name[0]}')

# # 4
# cur.execute("SELECT COUNT(*) FROM day102_fact_orders")

# db_orders = cur.fetchone()

# print(f'Fact rows: {db_orders[0]}')

# # 5
# conn.commit()
# cur.close()
# conn.close()

# # Quest 5 — Transaction Management
# cur.execute("""
# SELECT amount 
# FROM day102_fact_orders 
# WHERE order_id = 1004
# """)

# amount_before_update = cur.fetchone()
# print(f'Before UPDATE: {amount_before_update[0]}')

# cur.execute("""
#     UPDATE day102_fact_orders
#     SET amount = 5000
#     WHERE order_id = 1004
# """)

# cur.execute("""
# SELECT amount 
# FROM day102_fact_orders 
# WHERE order_id = 1004
# """)

# amount_after_update = cur.fetchone()
# print(f'After UPDATE: {amount_after_update[0]}')

# conn.rollback()

# cur.execute("""
# SELECT amount 
# FROM day102_fact_orders 
# WHERE order_id = 1004
# """)

# amount_after_rollback = cur.fetchone()
# print(f'After ROLLBACK: {amount_after_rollback[0]}')

# conn.commit()
# cur.close()
# conn.close()

# Quest 6 — Transactional Exception Handling
element_select = """
    SELECT amount 
    FROM day102_fact_orders 
    WHERE order_id = 1004
    """

try:
    cur.execute("""
        UPDATE day102_fact_orders
        SET amount = 5000
        WHERE order_id = 1004
    """)

    cur.execute(element_select)

    amount_after_update = cur.fetchone()
    print(f'After UPDATE: {amount_after_update[0]}')   

    raise ValueError("Data Quality Gate failed")

except ValueError as e:
    conn.rollback()
    print(f'{e}')
    cur.execute(element_select)

    amount_after_rollback = cur.fetchone()
    print(f'After ROLLBACK: {amount_after_rollback[0]}')
    
    conn.rollback()

else:
    conn.commit()

finally:
    cur.close()
    conn.close()    
    print('Pipeline finished')


