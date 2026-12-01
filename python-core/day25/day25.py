# Python Core — Day 25 | Automated Testing
# # Quest 1 — First Assertion
# def multiply(a, b):
#     return a * b

# assert multiply(5, 4) == 20
# assert multiply(10, 0) == 0
# assert multiply(-3, 5) == -15

# print('All tests passed')

# # Quest 2 — Failed Assertion
# def multiply(a, b):
#     return a + b

# assert multiply(5, 4) == 20
# assert multiply(10, 0) == 0
# assert multiply(-3, 5) == -15

# print('All tests passed')

# # Quest 3 — First Unit Tests
def multiply(a, b):
    return a * b

# Quest 4 — pytest Setup
# # Quest 6 — Understanding Test Failures
# def multiply(a, b):
#     return a + b

# Quest 7 — Testing Function Contracts
def validate_quantity(quantity):
    if type(quantity) is not int:
        return False

    if quantity <= 0:
        return False

    return True

# Quest 8 — Exception Testing
def divide(a, b):
    if b == 0:
        raise ValueError('Division by zero is not allowed')

    return a / b

# Quest 10 — Independent Testing
def validate_price(price):
    if type(price) not in (int, float):
        return False

    if price < 0:
        return False

    return True