import pytest

from day112.day112 import validate_batch

# 1
def test_validate_batch_positive():
    orders = [(1004, 2500), (1007, 1300)]

    assert validate_batch(orders) is None

# 2
def test_none_batch():
    orders = None

    with pytest.raises(ValueError):
        validate_batch(orders)

# 3
def test_empty_batch():
    orders = []

    with pytest.raises(ValueError):
        validate_batch(orders)

# 4
def test_one_element_batch():
    orders = [1004]

    with pytest.raises(ValueError):
        validate_batch(orders)

# 5
def test_one_tuple_element_batch():
    orders = [(1004,)]

    with pytest.raises(ValueError):
        validate_batch(orders)

# 6
def test_not_tuple_element_batch():
    orders = [[1004, 2500]]

    with pytest.raises(ValueError):
        validate_batch(orders)

# 7
def test_incorrect_types_batch():
    orders = [(1004, "2500")]

    with pytest.raises(ValueError):
        validate_batch(orders)

# 8
def test_true_boolean_types_batch():
    orders = [(True, 2500)]

    with pytest.raises(ValueError):
        validate_batch(orders)

# 9
def test_false_boolean_types_batch():
    orders = [(1004, False)]

    with pytest.raises(ValueError):
        validate_batch(orders)

# 10
def test_zero_types_batch():
    orders = [(1004, 0)]

    with pytest.raises(ValueError):
        validate_batch(orders)

# 11
def test_negative_types_batch():
    orders = [(-1004, 2500)]

    with pytest.raises(ValueError):
        validate_batch(orders)

# 12
def test_duplicate_order_ids_batch():
    orders = [(1004, 2500), (1004, 2800)]

    with pytest.raises(ValueError):
        validate_batch(orders)

# 13
def test_positive_types_batch():
    orders = [(1, 1)]

    assert validate_batch(orders) is None