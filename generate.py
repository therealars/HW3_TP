import csv
import random
import os
import sys

NUM_ROWS = 50


COLUMNS = [
    'MODEL',
    'LINE',
    'COLORWAY',
    'SIZE_US',
    'RETAIL_PRICE_USD',
    'STOCK_COUNT',
]

MODELS = [
    ('Air Max 1', 'Air Max', 150),
    ('Air Max 90', 'Air Max', 140),
    ('Air Max Plus', 'Air Max', 175),
    ('Air Jordan 1', 'Air Jordan', 180),
    ('Air Jordan 3', 'Air Jordan', 200),
    ('Air Jordan 4', 'Air Jordan', 215),
    ('Air Jordan 5', 'Air Jordan', 210),
    ('Air Force 1', 'Air Force', 115),
    ('Dunk Low', 'Dunk', 125),
    ('SB Dunk Low', 'Nike SB', 135),
    ('Blazer Mid \'77', 'Blazer', 105),
    ('Cortez', 'Cortez', 90),
    ('Pegasus 41', 'Pegasus', 140),
    ('Zoom Vomero 5', 'Vomero', 160),
]

COLORWAYS = [
    'White/Black',
    'University Red',
    'Royal Blue',
    'Panda',
    'Triple White',
    'Chicago',
    'Bred',
    'Volt',
    'Sail/Gum',
    'Metallic Silver',
]

SIZE_US = [round(6 + step * 0.5, 1) for step in range(15)]


def generate_row():
    model, line, base_price = random.choice(MODELS)
    price_shift = random.choice([-20, -10, 0, 10, 20, 30])
    return {
        'MODEL': model,
        'LINE': line,
        'COLORWAY': random.choice(COLORWAYS),
        'SIZE_US': random.choice(SIZE_US),
        'RETAIL_PRICE_USD': base_price + price_shift,
        'STOCK_COUNT': random.randint(0, 250),
    }

OUTPUT_DIR = sys.argv[1] if len(sys.argv) > 1 else '/data'
OUTPUT_FILE = os.path.join(OUTPUT_DIR, 'data.csv')

os.makedirs(OUTPUT_DIR, exist_ok=True)

rows = [generate_row() for _ in range(NUM_ROWS)]

with open(OUTPUT_FILE, 'w', newline='', encoding='utf-8') as f:
    writer = csv.DictWriter(f, fieldnames=COLUMNS)
    writer.writeheader()
    writer.writerows(rows)
