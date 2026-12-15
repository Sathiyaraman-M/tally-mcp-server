# Run the MCP server with Docker Desktop

From the repository root, with Docker Desktop running Linux containers.
Docker compiles TypeScript in a build stage; the runtime image contains only
compiled output, production dependencies, and the OAuth login page.

```powershell
docker build -t tally-mcp-server:http .
# Test-only random password for this local container:
$env:PASSWORD = [guid]::NewGuid().ToString("N")
docker run --rm -d --name tally-mcp-http-test -e PASSWORD -p 127.0.0.1:3000:3000 tally-mcp-server:http
# After the local test:
# docker stop tally-mcp-http-test
# Remove-Item Env:PASSWORD
```

The Docker image uses Streamable HTTP. On the same machine as Docker, point
an OAuth-capable MCP client at `http://localhost:3000/mcp`. When it opens the
browser login, use the value of `$env:PASSWORD`; do not put that password in
the client configuration. If you change the host-side port, set
`MCP_DOMAIN` to the new origin (without `/mcp`) at container startup.

Keep the port bound to loopback. The container requires a non-default
password and defaults to `BLOCK_WRITE=1`. This disables voucher and ledger
writes and master deletion, but is not a read-only security boundary:
`set-company` and `set-period` remain available, and reports can contain
sensitive records. Leave Tally disconnected when testing OAuth or listing
tools, and use only a dummy company for any later data tests. Do not treat
this local test setup as an internet-ready deployment.

The upstream non-Docker stdio entry point is unchanged. The existing
`tally-mcp-server:local` image and Codex configuration are not replaced by
the commands above.
