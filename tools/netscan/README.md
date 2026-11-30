# netscan

Shows which TCP ports are open on your own device or your own network. Part of the controlled security tools of Jexcmp: it cannot be pointed at the internet.

```
netscan 127.0.0.1                 the common ports of this device
netscan 192.168.1.5 -p 22,80,8000-8100
netscan 10.0.0.2 -p all           ports 1-1024
```

**The rule (no flag changes it):** only loopback and private addresses are allowed (`127.x`, `10.x`, `172.16-31.x`, `192.168.x`, `169.254.x`). Any other address, and any name, is refused with exit code 2; a name is never looked up. Scan only what you own or have permission to test.

Exit codes: 0 done, 2 wrong command line or refused address. License: MPL-2.0.
