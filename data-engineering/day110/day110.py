import os
import psycopg
from dotenv import load_dotenv

# Quest 3 — Refactoring: Single Responsibility
def update_order(cur, order_id, amount):
    update_sql = """
        UPDATE day102_fact_orders
        SET amount = %s
        WHERE order_id = %s
    """

    cur.execute(update_sql, (amount, order_id))
    affected_rows = cur.rowcount

    if affected_rows != 1:
        raise ValueError(f'Expected 1 updated row, got {affected_rows}')
    
    return affected_rows

# Quest 3.2 — Validation Function
def validate_order(cur, order_id, max_amount):
    select_sql = """
        SELECT amount 
        FROM day102_fact_orders
        WHERE order_id = %s
    """

    cur.execute(select_sql, (order_id,))
    selected_row = cur.fetchone()

    if selected_row is None:
        raise ValueError('There is no data to validate')

    if selected_row[0] > max_amount:
        raise ValueError(f'Current amount: {selected_row[0]}, supposed to be less or equal {max_amount}')

    return selected_row[0]

# Quest 3.3 — Orchestration
orders = [
    (1004, 2400),
    (1007, 1200),
    (1012, 650)
]

max_amount = 3000

max_amount = 3000

def main(orders, max_amount):
    load_dotenv()

    conn = psycopg.connect(
        host=os.environ["DB_HOST"],
        port=int(os.environ["DB_PORT"]),
        dbname=os.environ["DB_NAME"],
        user=os.environ["DB_USER"],
        password=os.environ["DB_PASSWORD"]
    )

    cur = conn.cursor()

    try:
        for order_id, amount in orders:
            affected_rows = update_order(cur, order_id, amount)
            actual_amount = validate_order(cur, order_id, max_amount)

            print(f'Order ID: {order_id}')
            print(f'Affected row: {affected_rows}')
            print(f'Amount: {actual_amount}')

        input("Transaction is open. Press Enter to commit...")
        conn.commit()

    except (psycopg.Error, ValueError) as e:
        conn.rollback()
        print(e)
        raise

    finally:
        cur.close()
        conn.close()

if __name__ == "__main__":
    main(orders, max_amount)


