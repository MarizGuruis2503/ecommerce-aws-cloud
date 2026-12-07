
import json
import os
import uuid
from datetime import datetime, timezone
from decimal import Decimal

import boto3
from boto3.dynamodb.conditions import Key

dynamodb = boto3.resource("dynamodb")
sqs = boto3.client("sqs")

products_table = dynamodb.Table(os.environ["PRODUCTS_TABLE"])
orders_table = dynamodb.Table(os.environ["ORDERS_TABLE"])
orders_queue = os.environ["ORDERS_QUEUE"]


def decimal_to_float(value):
    if isinstance(value, Decimal):
        return float(value)
    raise TypeError


def response(status_code, body):
    return {
        "statusCode": status_code,
        "headers": {
            "Content-Type": "application/json",
            "Access-Control-Allow-Origin": "*",
            "Access-Control-Allow-Headers": "Content-Type,Authorization",
            "Access-Control-Allow-Methods": "GET,POST,OPTIONS"
        },
        "body": json.dumps(body, default=decimal_to_float)
    }


def get_customer_id(event):
    authorizer = event.get("requestContext", {}).get("authorizer", {})
    claims = authorizer.get("claims", {})
    return claims.get("sub")


def lambda_handler(event, context):
    method = event.get("httpMethod", "")
    path = event.get("path", "")

    if method == "OPTIONS":
        return response(200, {"message": "OK"})

    customer_id = get_customer_id(event)

    if not customer_id:
        return response(401, {"error": "Authentication required"})

    try:
        if method == "GET" and path.endswith("/products"):
            result = products_table.scan()
            return response(200, result.get("Items", []))

        if method == "POST" and path.endswith("/orders"):
            try:
                body = json.loads(event.get("body") or "{}")
            except json.JSONDecodeError:
                return response(400, {"error": "Invalid JSON body"})

            items = body.get("items", [])

            if not isinstance(items, list) or not items:
                return response(400, {
                    "error": "Order must contain items"
                })

            order_items = []
            total = Decimal("0")

            for item in items:
                product_id = str(item.get("productId", ""))

                try:
                    quantity = int(item.get("quantity", 0))
                except (TypeError, ValueError):
                    return response(400, {
                        "error": "Invalid product quantity"
                    })

                if not product_id or quantity <= 0:
                    return response(400, {
                        "error": "Invalid order item"
                    })

                product = products_table.get_item(
                    Key={"productId": product_id}
                ).get("Item")

                if not product:
                    return response(404, {
                        "error": f"Product {product_id} was not found"
                    })

                price = Decimal(str(product["price"]))
                total += price * quantity

                order_items.append({
                    "productId": product_id,
                    "title": product.get("title", ""),
                    "price": price,
                    "quantity": quantity
                })

            order_id = str(uuid.uuid4())

            order = {
                "orderId": order_id,
                "customerId": customer_id,
                "items": order_items,
                "total": total,
                "status": "PENDING",
                "createdAt": datetime.now(timezone.utc).isoformat()
            }

            orders_table.put_item(Item=order)

            sqs.send_message(
                QueueUrl=orders_queue,
                MessageBody=json.dumps({
                    "orderId": order_id
                })
            )

            return response(202, {
                "message": "Order received successfully",
                "orderId": order_id,
                "total": float(total),
                "status": "PENDING"
            })

        if method == "GET" and path.endswith("/orders"):
            result = orders_table.query(
                IndexName="CustomerOrdersIndex",
                KeyConditionExpression=Key("customerId").eq(customer_id)
            )
            return response(200, result.get("Items", []))

        return response(404, {"error": "Route not found"})

    except Exception as error:
        print(f"API error: {str(error)}")
        return response(500, {"error": "Internal server error"})
