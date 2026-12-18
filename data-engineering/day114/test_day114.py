import pytest
import psycopg

from day113.day113 import validate_max_amount, build_db_config, main

def test_correct_value_one():
    max_amount = 3000

    assert validate_max_amount(max_amount) is None

def test_correct_value_two():
    max_amount = 1

    assert validate_max_amount(max_amount) is None

def test_zero_value():
    max_amount = 0

    with pytest.raises(ValueError):
        validate_max_amount(max_amount)

def test_negative_value():
    max_amount = -100

    with pytest.raises(ValueError):
        validate_max_amount(max_amount)

def test_string_value():
    max_amount = "3000"

    with pytest.raises(ValueError):
        validate_max_amount(max_amount)

def test_float_value():
    max_amount = 3000.0

    with pytest.raises(ValueError):
        validate_max_amount(max_amount)

def test_true_value():
    max_amount = True

    with pytest.raises(ValueError):
        validate_max_amount(max_amount)

def test_false_value():
    max_amount = False

    with pytest.raises(ValueError):
        validate_max_amount(max_amount)

def test_none_value():
    max_amount = None

    with pytest.raises(ValueError):
        validate_max_amount(max_amount)

def test_correct_db_config():
    raw_config = {
        "DB_HOST" : 'localhost',
        "DB_PORT" : '5432',
        "DB_NAME" : 'postgres',
        "DB_USER" : 'postgres',
        "DB_PASSWORD" : 'password'
    }

    expected_config = {
        "host" : 'localhost',
        "port" : 5432,
        "dbname" : 'postgres',
        "user" : 'postgres',
        "password" : 'password'
    }

    config = build_db_config(raw_config)

    assert config == expected_config

def test_none_config():
    raw_config = None

    with pytest.raises(ValueError):
        build_db_config(raw_config)

def test_no_host_config():
    raw_config = {
        "DB_PORT" : '5432',
        "DB_NAME" : 'postgres',
        "DB_USER" : 'postgres',
        "DB_PASSWORD" : 'password'
    }

    with pytest.raises(ValueError):
        build_db_config(raw_config)

def test_empty_name_config():
    raw_config = {
        "DB_HOST" : 'localhost',
        "DB_PORT" : '5432',
        "DB_NAME" : '',
        "DB_USER" : 'postgres',
        "DB_PASSWORD" : 'password'
    }

    with pytest.raises(ValueError):
        build_db_config(raw_config)

def test_empty_user_config():
    raw_config = {
        "DB_HOST" : 'localhost',
        "DB_PORT" : '5432',
        "DB_NAME" : 'postgres',
        "DB_USER" : '   ',
        "DB_PASSWORD" : 'password'
    }

    with pytest.raises(ValueError):
        build_db_config(raw_config)

def test_int_port_config():
    raw_config = {
        "DB_HOST" : 'localhost',
        "DB_PORT" : 5432,
        "DB_NAME" : 'postgres',
        "DB_USER" : 'postgres ',
        "DB_PASSWORD" : 'password'
    }

    with pytest.raises(ValueError):
        build_db_config(raw_config)

def test_incorrect_port_config():
    raw_config = {
        "DB_HOST" : 'localhost',
        "DB_PORT" : 'hello',
        "DB_NAME" : 'postgres',
        "DB_USER" : 'postgres',
        "DB_PASSWORD" : 'password'
    }

    with pytest.raises(ValueError):
        build_db_config(raw_config)

def test_zero_port_config():
    raw_config = {
        "DB_HOST" : 'localhost',
        "DB_PORT" : '0',
        "DB_NAME" : 'postgres',
        "DB_USER" : 'postgres',
        "DB_PASSWORD" : 'password'
    }

    with pytest.raises(ValueError):
        build_db_config(raw_config)

def test_high_port_config():
    raw_config = {
        "DB_HOST" : 'localhost',
        "DB_PORT" : '65536',
        "DB_NAME" : 'postgres',
        "DB_USER" : 'postgres',
        "DB_PASSWORD" : 'password'
    }

    with pytest.raises(ValueError):
        build_db_config(raw_config)

def test_second_correct_db_config():
    raw_config = {
        "DB_HOST" : 'localhost',
        "DB_PORT" : '65535',
        "DB_NAME" : 'postgres',
        "DB_USER" : 'postgres',
        "DB_PASSWORD" : 'password'
    }

    expected_config = {
        "host" : 'localhost',
        "port" : 65535,
        "dbname" : 'postgres',
        "user" : 'postgres',
        "password" : 'password'
    }

    config = build_db_config(raw_config)

    assert config == expected_config

# def test_incorrect_max_amount():
#     orders = [
#         (1004, 2400),
#         (1007, 1200),
#         (1012, 650)
#     ]

#     max_amount = 0

#     with pytest.raises(ValueError, match="Max amount should be positive"):
#         main(orders, max_amount)

def test_incorrect_max_amount(monkeypatch):
    def forbidden_connect(**kwargs):
        raise AssertionError("Database connection was attempted")

    monkeypatch.setattr(psycopg, "connect", forbidden_connect)
    
    orders = [
        (1004, 2400),
        (1007, 1200),
        (1012, 650)
    ]

    max_amount = 0

    with pytest.raises(ValueError, match="Max amount should be positive"):
        main(orders, max_amount)

# Quest 1 — Invalid DB Configuration → No Connection
def test_invalid_db_port_no_connection(monkeypatch):
    def forbidden_connect(**kwargs):
        raise AssertionError("Database connection was attempted")
    
    monkeypatch.setattr(psycopg, "connect", forbidden_connect)

    monkeypatch.setenv("DB_PORT", "")
    
    orders = [
        (1004, 2400),
        (1007, 1200),
        (1012, 650)
    ]

    max_amount = 3000

    with pytest.raises(ValueError, match="Config value for DB_PORT should be STR and not empty"):
        main(orders, max_amount)