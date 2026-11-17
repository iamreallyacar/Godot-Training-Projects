# API

The interfaces between the host, its clients and the real connection. Who may send what is in [[ARCHITECTURE#Design]]; where a new message, request or action goes is in [[ARCHITECTURE#Extending]].

## Messages

- Client messages and results are plain Dictionaries with a `type`
- A client sends an action with `GameClient.send_action`

## Results

- `GameClient.receive_result` takes each result

## Requests

- A request is a Dictionary that asks the host something
- A client asks with `GameClient.ask` or `send_request`, and the host answers with `GameClient.receive_reply`

## Connection

- What host and client say to each other over a real connection is a plain Dictionary with a `kind`, defined in `LinkMessage`
- Packets are read directly with `put_var` and `get_var`, not `@rpc`; the reasons are in the top comment of `HostLink`
