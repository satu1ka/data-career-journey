# Quest 3 — Extract Layer
import json 

def read_json(file_path):
    with open(file_path, 'r') as file:
        data = json.load(file)

    if not isinstance(data, list):
        raise ValueError('Error, JSON need to be list')

    return data

# Quest 4 — Validation Layer
def validate_pipeline(order):
    required_columns = {'order_id', 'quantity', 'price', 'status'}

    if not isinstance(order, dict):
        return False

    columns_name = set(order)

    difference = required_columns - columns_name

    if difference:
        return False

    if (
        type(order['order_id']) is not int
        or type(order['quantity']) is not int
        or type(order['price']) is not int
        or type(order['status']) is not str
    ):
        return False

    if (
        order['order_id'] <= 0
        or order['quantity'] <= 0
        or order['price'] < 0
        or order['status'] not in {'completed', 'cancelled', 'pending'}
    ):
        return False

    return True

# Quest 5 — Clean & Quarantine
def distribution_of_orders(data):
    clean_orders = []
    quarantine_orders = []

    for order in data:       
        if validate_pipeline(order):
            clean_orders.append(order)
        else:
            quarantine_orders.append(order)

    return clean_orders, quarantine_orders

# Quest 6 — Revenue Calculation
def calculate_revenue(clean_orders):
    revenue = 0
    for order in clean_orders:
        if order['status'] != 'completed':
            continue
        revenue += order['quantity'] * order['price']

    return revenue

# Quest 7 — Load Layer
def write_json(file_path, data):
    with open(file_path, 'w') as file:
        json.dump(data, file, indent=4)

# Quest 8 — Orchestration
def main(file_path):
    try:
        data = read_json(file_path)

        clean_orders, quarantine_orders = distribution_of_orders(data)

        if len(data) != len(clean_orders) + len(quarantine_orders):
            raise ValueError('Wrong numbers!')

        revenue = calculate_revenue(clean_orders)

        write_json('clean_orders.json', clean_orders)
        write_json('quarantine_orders.json', quarantine_orders)

        print(f'Input records: {len(data)}')
        print(f'Clean orders: {len(clean_orders)}')
        print(f'Quarantine orders: {len(quarantine_orders)}')
        print(f'Total revenue: {revenue}')
        print('Record completeness: PASS')

    except FileNotFoundError:
        print('No json to open')
    except json.JSONDecodeError as error:
        print(f'Error: {error}')
    except ValueError as error:
        print(f'Validation error: {error}')

main('orders.json')