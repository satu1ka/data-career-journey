import os
import psycopg
from dotenv import load_dotenv

def validate_batch(orders):
    if not isinstance(orders, list):
        raise ValueError('Batch not a list')
    
    if len(orders) == 0:
        raise ValueError('Batch is empty')
    
    for order in orders:
        if not isinstance(order, tuple) or len(order) != 2:
            raise ValueError('Batch contains invalid order format')

    for order_id, amount in orders:
        if type(order_id) is not int or type(amount) is not int:
            raise ValueError('Order ID and amount must be integers')
        if order_id <= 0 or amount <= 0:
            raise ValueError('Batch contains non-positive values')

    order_ids = []
    for element in orders:
        order_ids.append(element[0])

    if len(order_ids) != len(set(order_ids)):
        raise ValueError('Batch contains duplicate order IDs')
    
    return None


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
    (1004, 2400),
    (1007, 1200),
    (1012, 650)
]

max_amount = 3000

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
        validate_batch(orders)
    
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


