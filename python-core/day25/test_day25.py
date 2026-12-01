import pytest
from day25 import multiply, validate_quantity, divide, validate_price

def test_multiply_positive():
    assert multiply(3,4) == 12

def test_multiply_zero():
    assert multiply(1231, 0) == 0

def test_multiply_negative():
    assert multiply(-1, 10) == -10

def test_validate_quantity_positive():
    assert validate_quantity(10) is True

def test_validate_quantity_zero():
    assert validate_quantity(0) is False

def test_validate_quantity_negative():
    assert validate_quantity(-5) is False

def test_validate_quantity_not_int():
    assert validate_quantity('10') is False

def test_validate_quantity_bool():
    assert validate_quantity(True) is False

def test_divide_positive():
    assert divide(20, 4) == 5

def test_divide_by_zero():
    with pytest.raises(ValueError):
        divide(20, 0)

def test_validate_price_float():
    assert validate_price(2.5) is True

def test_validate_price_int():
    assert validate_price(1) is True

def test_validate_negative_price():
    assert validate_price(-1) is False

def test_validate_zero_price():
    assert validate_price(0) is True

def test_validate_price_string():
    assert validate_price('Kva?') is False

def test_validate_price_complex():
    assert validate_price(2 + 3j) is False

def test_validate_price_list():
    assert validate_price([]) is False

def test_validate_price_bool():
    assert validate_price(True) is False