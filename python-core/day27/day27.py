# # Python Core — Collections & Comprehension
# numbers = [1, 2, 3, 4, 5]
# result = []

# for number in numbers:
#     result.append(number * 2)

# # same as

# numbers = [1, 2, 3, 4, 5]

# result = [number * 2 for number in numbers]

# # [expression for item in iterable]

# # Quest 1 — Basic List Comprehension
# amounts = [100, 250, 400, 150, 500]

# result = []
# for amount in amounts:
#     result.append(round(amount * 1.1, 1))

# print(result)

# result = [round(amount * 1.1, 1) for amount in amounts]

# print(result)

# # Quest 2 — List Comprehension + Filtering
# # [expression for item in iterable if condition]
# amounts = [100, -50, 250, 0, 400, -20, 150, 500]

# result = []

# for amount in amounts:
#     if amount >= 250:
#         result.append(amount)

# print(result)

# result = [amount for amount in amounts if amount >= 250]

# print(result)

# # Quest 3 — Filtering + Transformation
# amounts = [100, -50, 250, 0, 400, -20, 150, 500]

# result = [round(amount * 1.1, 1) for amount in amounts if amount >= 250]
# print(result)

# # Quest 4 — List Comprehension с dictionaries
# orders = [
#     {'order_id': 1001, 'amount': 250, 'status': 'completed'},
#     {'order_id': 1002, 'amount': 500, 'status': 'cancelled'},
#     {'order_id': 1003, 'amount': 150, 'status': 'completed'},
#     {'order_id': 1004, 'amount': 400, 'status': 'completed'},
#     {'order_id': 1005, 'amount': 300, 'status': 'pending'}
# ]

# # # completed_ids = []

# # # for order in orders:
# # #     if order['status'] == 'completed':
# # #         completed_ids.append(order['order_id'])

# # completed_ids = [order['order_id'] for order in orders if order['status'] == 'completed']

# # print(completed_ids)

# # Quest 5 — List Comprehension + Tuple
# completed_orders = [
#     (order['order_id'], order['amount']) 
#     for order in orders 
#     if order['status'] == 'completed' and order['amount'] >= 200]

# print(completed_orders)

# # Quest 6 — Основы распаковки
# orders = [
#     (1001, 250),
#     (1002, 500),
#     (1003, 150),
#     (1004, 400)
# ]

# # for order_id, amount in orders:
# #     print(f'Order {order_id}: {amount}')

# # Quest 7 — List Comprehension + Tuple Unpacking
# result = []

# # for order_id, amount in orders:
# #     if amount >= 300:
# #         result.append(order_id)

# # print(result)

# result = [order_id for order_id, amount in orders if amount >= 300]

# print(result)

# Блок 3 — Set
# Quest 9 — Unique Values & Duplicates
order_ids = [1001, 1002, 1002, 1003, 1003, 1003, 1004]

# total_count = len(order_ids)
# unique_count = len(set(order_ids))
# duplicate_count = total_count - unique_count

# print(total_count)
# print(unique_count)
# print(duplicate_count)

# # Quest 10 — Detect Duplicate Keys
# seen = set()
# duplicates = set()

# for order_id in order_ids:
#     if order_id not in seen:
#         seen.add(order_id)
#     else:
#         duplicates.add(order_id)

# print(seen)
# print(duplicates)

# # Quest 11 — Set Operations
# source_ids = {1001, 1002, 1003, 1004, 1005}
# target_ids = {1001, 1003, 1004, 1006}

# missing_ids = source_ids - target_ids
# unexpected_ids = target_ids - source_ids
# matched_ids = source_ids & target_ids
# all_ids = source_ids | target_ids
# mismatched_ids = source_ids ^ target_ids

# print(missing_ids)
# print(unexpected_ids)
# print(matched_ids)
# print(all_ids)
# print(mismatched_ids)

# Quest 12 — Combined DE Challenge
batch = [
    (1001, 250),
    (1002, 500),
    (1003, -100),
    (1004, 400),
    (1002, 500),
    (1005, 0),
    (1006, 750),
    (1006, 800)
]

target_ids = {1001, 1002, 1007}

valid_orders = [(order_id, amount) for order_id, amount in batch if amount > 0]
print(f'valid orders: {valid_orders}')
quarantine_orders = [(order_id, amount) for order_id, amount in batch if amount <= 0]
print(f'quarantine orders: {quarantine_orders}')

valid_ids = set()
duplicates = set()

for order_id, amount in valid_orders:
    if order_id not in valid_ids:
        valid_ids.add(order_id)
    else:
        duplicates.add(order_id)

print(f'valid ids: {valid_ids}')
print(f'duplicates ids: {duplicates}')

new_ids = valid_ids - target_ids
existing_ids = target_ids & valid_ids
print(f'New ids: {new_ids}')
print(f'Existing ids: {existing_ids}')