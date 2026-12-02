from orders_pipeline import calculate_revenue, validate_pipeline, distribution_of_orders

def test_validate_pipeline_positive():
    order = {
        'order_id': 1001,
        'quantity': 2,
        'price': 50,
        'status': 'completed'
    }

    assert validate_pipeline(order) is True

def test_validate_pipeline_dict():
    order = []

    assert validate_pipeline(order) is False

def test_validate_pipeline_columns():
    order = {
        'order_id': 1001,
        'quantity': 2,
        'price': 50
    }

    assert validate_pipeline(order) is False

def test_validate_pipeline_not_int():
    order = {
        'order_id': '1001',
        'quantity': 2,
        'price': 50,
        'status': 'completed'
    }

    assert validate_pipeline(order) is False

def test_validate_pipeline_not_str():
    order = {
        'order_id': 1001,
        'quantity': 2,
        'price': 50,
        'status': 1
    }

    assert validate_pipeline(order) is False

def test_validate_pipeline_wrong_status():
    order = {
        'order_id': 1001,
        'quantity': 2,
        'price': 50,
        'status': 'Error'
    }

    assert validate_pipeline(order) is False

def test_validate_pipeline_wrong_order_id():
    order = {
        'order_id': -1,
        'quantity': 2,
        'price': 50,
        'status': 'completed'
    }

    assert validate_pipeline(order) is False

def test_validate_pipeline_wrong_quantity():
    order = {
        'order_id': 1001,
        'quantity': -1,
        'price': 50,
        'status': 'completed'
    }

    assert validate_pipeline(order) is False

def test_validate_pipeline_wrong_price():
    order = {
        'order_id': 1001,
        'quantity': 2,
        'price': -1,
        'status': 'completed'
    }

    assert validate_pipeline(order) is False

def test_validate_pipeline_zero_order_id():
    order = {
        'order_id': 0,
        'quantity': 2,
        'price': 50,
        'status': 'completed'
    }

    assert validate_pipeline(order) is False

def test_validate_pipeline_zero_quantity():
    order = {
        'order_id': 1001,
        'quantity': 0,
        'price': 50,
        'status': 'completed'
    }

    assert validate_pipeline(order) is False

def test_validate_pipeline_zero_price():
    order = {
        'order_id': 1001,
        'quantity': 2,
        'price': 0,
        'status': 'completed'
    }

    assert validate_pipeline(order) is True

def test_distribution_mixed_orders():
    data = [
            {
            'order_id': 1001,
            'quantity': 2,
            'price': 50,
            'status': 'completed'
        },
        {
            'order_id': 1002,
            'quantity': -2,
            'price': 50,
            'status': 'completed'
        }
    ]

    clean_orders, quarantine_orders = distribution_of_orders(data) 

    assert clean_orders == [{
                'order_id': 1001,
                'quantity': 2,
                'price': 50,
                'status': 'completed'
            }]

    assert quarantine_orders == [{
                'order_id': 1002,
                'quantity': -2,
                'price': 50,
                'status': 'completed'
            }]
