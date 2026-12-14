# Run the MCP server with Docker Desktop

From the repository root, with Docker Desktop running Linux containers:

```powershell
docker build -t tally-mcp-server:local .
```

This image uses MCP over standard input/output, not HTTP. Configure your
desktop MCP client to launch it. Do not add a TTY (`-t`) or publish a port.

```json
{
  "mcpServers": {
    "tally-demo": {
      "command": "docker",
      "args": ["run", "--rm", "-i", "--network", "none", "tally-mcp-server:local"]
    }
  }
}
```

The client can initialize and list tools without connecting to Tally.
`--network none` makes this a smoke test only: queries that need Tally will
not work. The container is created per client session and removed at exit.

The image defaults to `BLOCK_WRITE=1`, which disables voucher and ledger
writes and master deletion. It is not a read-only security boundary:
`set-company` and `set-period` remain available, and reports can contain
sensitive records. If you later test actual queries, use a dummy company
with live books closed. The container's localhost is not the Windows
host; a separately configured network and Tally endpoint are needed.
No local `.env` file or credentials are included in the image.