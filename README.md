# DUSTX Connect

Restores the reverse SSH tunnel from a DUSTX Windows PC to its server when the normal link is down.

1. Download `DUSTX-Connect.cmd` from [the latest release](../../releases/latest).
2. Run it and press **Yes** when Windows asks for administrator rights.
3. Keep the window open. `CONNECTED` means it works.

It tries a direct connection first. If that fails, it takes the [DUSTX Free Proxy](https://github.com/onlystean/dustx-free-proxy) list, checks the proxies from your own network and uses one that works. It reconnects by itself.

**Security.** This is a remote access tool for the owner's own PCs: the owner of the server gets administrator access to the PC. Do not run it if the server is not yours. The server key is pinned, so a proxy operator cannot read or change the SSH traffic. The program contains no passwords or private keys.
