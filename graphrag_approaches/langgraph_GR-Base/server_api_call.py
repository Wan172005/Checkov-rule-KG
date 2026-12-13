from langgraph_sdk import get_sync_client

client = get_sync_client(url="http://localhost:2024")

# Use wait instead of stream to get only the final response
final_response = client.runs.wait(
    thread_id=None,  # Threadless run
    assistant_id="terraform_agent",  # Name of assistant defined in langgraph.json
    input={
        "query": "Set up a record that maps a domain name to an IPv4 address using Route 53 resources",
    }
).get('response', None)

print("Final response:")
print(final_response)