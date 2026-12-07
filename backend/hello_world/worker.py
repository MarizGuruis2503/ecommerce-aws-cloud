
import json
import os

import boto3

dynamodb = boto3.resource("dynamodb")
orders_table = dynamodb.Table(os.environ["ORDERS_TABLE"])


def process_order(event, context):
    for record in event.get("Records", []):
        message = json.loads(record["body"])
        order_id = message["orderId"]

        # Mark the order as processing
        orders_table.update_item(
            Key={"orderId": order_id},
            UpdateExpression="SET #status = :processing",
            ExpressionAttributeNames={
                "#status": "status"
            },
            ExpressionAttributeValues={
                ":processing": "PROCESSING"
            }
        )

        # Simulate successful order processing
        orders_table.update_item(
            Key={"orderId": order_id},
            UpdateExpression="SET #status = :confirmed",
            ExpressionAttributeNames={
                "#status": "status"
            },
            ExpressionAttributeValues={
                ":confirmed": "CONFIRMED"
            }
        )

        print(f"Order {order_id} processed successfully")

    return {"statusCode": 200}
