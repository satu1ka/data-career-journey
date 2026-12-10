# Quest 2 — Independent Transaction Handling
import os
import psycopg
from dotenv import load_dotenv

load_dotenv()

conn = psycopg.connect(
    host=os.environ["DB_HOST"],
    port=int(os.environ["DB_PORT"]),
    dbname=os.environ["DB_NAME"],
    user=os.environ["DB_USER"],
    password=os.environ["DB_PASSWORD"]
)

cur = conn.cursor()

# Quest 2-3 — Multi-parameter SQL
orders = [
    (1004, 2400),
    (1007, 1200),
    (1012, 650)
]

update_sql = """
    UPDATE day102_fact_orders
    SET amount = %s
    WHERE order_id = %s
"""

select_sql = """
    SELECT amount
    FROM day102_fact_orders 
    WHERE order_id = %s
"""

try:
    for order_id, amount in orders:
        cur.execute(update_sql, (amount, order_id))
        affected_rows = cur.rowcount

        if affected_rows != 1:
            raise ValueError(f'Expected 1 updated row, got {affected_rows}')

        cur.execute(select_sql, (order_id,))
        selected_row = cur.fetchone()

        if selected_row is None:
            raise ValueError(f'Order {order_id}: Not found')
                    
        if selected_row[0] > 3000:
             raise ValueError('Amount more than 3000 - error')
        
        print(f'Order ID: {order_id}, Affected rows: {affected_rows}')

    conn.commit()

except (psycopg.Error, ValueError) as e:
    conn.rollback()
    print(e)
    raise

finally:
    cur.close()
    conn.close()