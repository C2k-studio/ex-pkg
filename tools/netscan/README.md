# netscan

Shows which TCP ports are open on your own device or your own network. Part of the controlled security tools of Jexcmp: it cannot be pointed at the internet.

```
netscan 127.0.0.1                 the common ports of this device
netscan 192.168.1.5 -p 22,80,8000-8100
netscan 10.0.0.2 -p all           ports 1-1024
```

**The rule:** loopback and private addresses (`127.x`, `10.x`, `172.16-31.x`, `192.168.x`, `169.254.x`) are free to scan. Any other address is refused (exit 2) unless you add `--own`: that says the server is yours, or you have written permission to test it. Then only one address and at most 1024 ports. A name is never looked up. Scanning what is not yours may be a crime in your country: the flag is your word, not a permission.

```
netscan 203.0.113.7 --own -p 22,80,443
```

Exit codes: 0 done, 2 wrong command line or refused address. License: MPL-2.0.
