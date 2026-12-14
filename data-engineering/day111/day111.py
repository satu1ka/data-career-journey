import os
import psycopg
from dotenv import load_dotenv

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

orders = [
    (1004, 2500),
    (1007, 1300),
    (1012, 750)
]

max_amount = 3000

# Quest 4 — Pipeline Refactoring
def main(orders, max_amount):
    load_dotenv()

    config = {
        "host": os.environ["DB_HOST"],
        "port": int(os.environ["DB_PORT"]),
        "dbname": os.environ["DB_NAME"],
        "user": os.environ["DB_USER"],
        "password": os.environ["DB_PASSWORD"]
    }

    try:
        with psycopg.connect(**config) as conn:
            with conn.cursor() as cur:
                for order_id, amount in orders:
                    affected_rows = update_order(cur, order_id, amount)
                    actual_amount = validate_order(cur, order_id, max_amount)

                    print(f'Order ID: {order_id}')
                    print(f'Affected row: {affected_rows}')
                    print(f'Amount: {actual_amount}')

    except (psycopg.Error, ValueError) as e:
        print(e)
        raise


if __name__ == "__main__":
    main(orders, max_amount)


