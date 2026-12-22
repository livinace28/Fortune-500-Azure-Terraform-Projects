import json
import time
import random
from datetime import datetime, timezone

from azure.eventhub import EventHubProducerClient, EventData
from azure.identity import DefaultAzureCredential

# Azure Event Hubs configuration
FULLY_QUALIFIED_NAMESPACE = "evh-ns-telemetry-dev.servicebus.windows.net"
EVENT_HUB_NAME = "eh-machine-telemetry"

# Authenticate using your Azure CLI account
credential = DefaultAzureCredential()

producer = EventHubProducerClient(
    fully_qualified_namespace=FULLY_QUALIFIED_NAMESPACE,
    eventhub_name=EVENT_HUB_NAME,
    credential=credential,
)


def generate_telemetry(device_id):
    """Generate sample machine telemetry."""

    return {
        "deviceId": device_id,
        "temperature": round(random.uniform(60, 85), 2),
        "humidity": round(random.uniform(30, 70), 2),
        "timestamp": datetime.now(timezone.utc).isoformat(),
    }


def send_telemetry():
    """Generate and send telemetry events."""

    try:
        with producer:
            print("Connected to Azure Event Hubs.")
            print("Sending machine telemetry. Press Ctrl+C to stop.\n")

            while True:
                event_batch = producer.create_batch()

                telemetry = generate_telemetry("machine-001")

                event_batch.add(EventData(json.dumps(telemetry)))

                producer.send_batch(event_batch)

                print(f"Sent: {json.dumps(telemetry)}")

                time.sleep(5)

    except KeyboardInterrupt:
        print("\nProducer stopped by user.")

    except Exception as error:
        print(f"Error sending telemetry: {error}")
        raise

    finally:
        credential.close()


if __name__ == "__main__":
    send_telemetry()
