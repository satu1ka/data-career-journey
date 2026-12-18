import os
import psycopg
from dotenv import load_dotenv

def build_db_config(raw_config):
    if not isinstance(raw_config, dict):
        raise ValueError('Config not a dict')

    required_keys = [
        'DB_HOST',
        'DB_PORT',
        'DB_NAME',
        'DB_USER',
        'DB_PASSWORD'
    ]

    missing_keys = []

    for key in required_keys:
        if key not in raw_config:
            missing_keys.append(key)

    if missing_keys:
        raise ValueError(f'Missing required keys: {missing_keys}')

    for item in required_keys:
        if not isinstance(raw_config[item], str) or raw_config[item].strip() == "":
            raise ValueError(f'Config value for {item} should be STR and not empty')

    try:
        port = int(raw_config['DB_PORT'])
    except ValueError:
        raise ValueError('Invalid DB_PORT: must be an integer')

    if not (1 <= port <= 65535):
        raise ValueError('Port should be in 1-65535')

    config = {
        "host" : raw_config['DB_HOST'].strip(),
        "port" : port,
        "dbname" : raw_config['DB_NAME'].strip(),
        "user" : raw_config['DB_USER'].strip(),
        "password" : raw_config['DB_PASSWORD'].strip()
    }

    return config

def validate_max_amount(max_amount):
    if type(max_amount) is not int:
        raise ValueError('Max amount should be INT')

    if max_amount <= 0:
        raise ValueError('Max amount should be positive and greater than 0')

    return None

    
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
    try:
        validate_max_amount(max_amount)
        validate_batch(orders)

        load_dotenv()
        raw_config = {
            "DB_HOST": os.getenv("DB_HOST"),
            "DB_PORT": os.getenv("DB_PORT"),
            "DB_NAME": os.getenv("DB_NAME"),
            "DB_USER": os.getenv("DB_USER"),
            "DB_PASSWORD": os.getenv("DB_PASSWORD")
        }
        
        config = build_db_config(raw_config)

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


