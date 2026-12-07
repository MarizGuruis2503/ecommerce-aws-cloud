
import json
import boto3
from decimal import Decimal
from pathlib import Path

# AWS configuration
session = boto3.Session(
    profile_name="ecommerce-cloud",
    region_name="eu-north-1"
)

dynamodb = session.resource("dynamodb")
table = dynamodb.Table("ecommerce-products")

# Read sample products
project_root = Path(__file__).resolve().parent.parent
products_file = project_root / "data" / "products.json"

with open(products_file, "r", encoding="utf-8") as file:
    products = json.load(file, parse_float=Decimal)

# Insert products into DynamoDB
with table.batch_writer() as batch:
    for product in products:
        batch.put_item(Item=product)

print(f"Successfully inserted {len(products)} products.")
