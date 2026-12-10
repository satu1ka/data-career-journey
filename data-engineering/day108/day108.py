# Quest 2 — Independent Transaction Handling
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

cur = conn.cursor()

element_select4 = """
    SELECT amount 
    FROM day102_fact_orders 
    WHERE order_id = 1004
    """

element_select7 = """
    SELECT amount 
    FROM day102_fact_orders 
    WHERE order_id = 1007
    """

# try:
#     cur.execute("""
#         UPDATE day102_fact_orders
#         SET amount = 2800
#         WHERE order_id = 1004
#     """)

#     cur.execute(element_select)
#     amount_after_update = cur.fetchone()
    
#     if amount_after_update[0] <= 3000:
#         conn.commit()
#     else:
#         raise ValueError('Amount more than 3000 - error')

# except ValueError as e:
#     conn.rollback()
#     print(e)
#     raise 
        

# finally:
#     cur.close()
#     conn.close()

# # Quest 4.2 — Psycopg Exceptions
# try:
#     cur.execute("""
#         UPDATE day102_fact_orders
#         SET amount = 2600
#         WHERE order_id = 1004
#     """)

#     cur.execute("SELECT 1 / 0")

#     cur.execute(element_select)
#     amount_after_update = cur.fetchone()
    
#     if amount_after_update[0] <= 3000:
#         conn.commit()
#     else:
#         raise ValueError('Amount more than 3000 - error')

# except (psycopg.Error, ValueError) as e:
#     conn.rollback()
#     print(e)
#     raise 

# finally:
#     cur.close()
#     conn.close()

# # Quest 6.1 — Missing Record Guard
# try:
#     cur.execute("""
#         UPDATE day102_fact_orders
#         SET amount = 2600
#         WHERE order_id = 9999
#     """)

#     # cur.execute("SELECT 1 / 0")

#     cur.execute(element_select)
#     amount_after_update = cur.fetchone()

#     if amount_after_update is None:
#         raise ValueError('Required order not found')
    
#     if amount_after_update[0] <= 3000:
#         conn.commit()
#     else:
#         raise ValueError('Amount more than 3000 - error')

# except (psycopg.Error, ValueError) as e:
#     conn.rollback()
#     print(e)
#     raise 

# finally:
#     cur.close()
#     conn.close()

# # Quest 7 — Client-side Row Count
# try:
#     cur.execute("""
#         UPDATE day102_fact_orders
#         SET amount = 2600
#         WHERE order_id = 1004
#     """)

#     affected_rows = cur.rowcount
#     if affected_rows != 1:
#         raise ValueError(f'Expected 1 updated row, got {affected_rows}')

#     cur.execute(element_select)
#     amount_after_update = cur.fetchone()

#     if amount_after_update is None:
#         raise ValueError('Required order not found')
    
#     if amount_after_update[0] <= 3000:
#         conn.commit()
#     else:
#         raise ValueError('Amount more than 3000 - error')

# except (psycopg.Error, ValueError) as e:
#     conn.rollback()
#     print(e)
#     raise 

# finally:
#     cur.close()
#     conn.close()

# # Quest 8 — Atomicity: Multiple Operations
# try:
#     cur.execute("""
#         UPDATE day102_fact_orders
#         SET amount = 2400
#         WHERE order_id = 1004
#     """)

#     affected_rows4 = cur.rowcount
#     if affected_rows4 != 1:
#         raise ValueError(f'Expected 1 updated row, got {affected_rows4}')

#     cur.execute("""
#     UPDATE day102_fact_orders
#     SET amount = 1200
#     WHERE order_id = 1007
#     """)

#     affected_rows7 = cur.rowcount
#     if affected_rows7 != 1:
#         raise ValueError(f'Expected 1 updated row, got {affected_rows7}')

#     cur.execute(element_select4)
#     amount_after_update4 = cur.fetchone()

#     cur.execute(element_select7)
#     amount_after_update7 = cur.fetchone()

#     if amount_after_update4 is None or amount_after_update7 is None:
#         raise ValueError('Required order not found')
    
#     if amount_after_update4[0] <= 3000 and amount_after_update7[0] <= 3000:
#         conn.commit()
#     else:
#         raise ValueError('Amount more than 3000 - error')

# except (psycopg.Error, ValueError) as e:
#     conn.rollback()
#     print(e)
#     raise 

# finally:
#     cur.close()
#     conn.close()

# Quest 10 — Parameterized SQL Queries
order_ids = [1004, 9999, 1012]

amount_sql = """
    SELECT amount
    FROM day102_fact_orders
    WHERE order_id = %s
"""
try:
    for order in order_ids:
        cur.execute(amount_sql, (order,))
        amount = cur.fetchone()
        if amount is None:
            print(f'Order {order}: Not found')
        else:
            print(f'Order {order}: {amount[0]}')

    conn.commit()

finally:
    cur.close()
    conn.close()    
