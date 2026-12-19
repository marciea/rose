---
authors: 
  - marciea
date: 2026-12-15
---

# Configuring Zeek on Ubuntu server
<!-- more -->

## Environment

**Operating System**: Ubuntu 24.04.5 LTS

**Host**: `virt-home-srv-ubnt-02`

## Install
For easier installation I simply copied the [code block from the Zeek docs](https://docs.zeek.org/en/master/install.html#linux), for the latest Zeek 8.0 LTS release on Ubuntu 24.04 this can be replaced by editing the code block for the proper opensuse link.


## Configuration
*"The primary install prefix for binary packages is `/opt/zeek`"* 

I recommend going into a root interactive shell with `sudo -i` then for easier interaction with some commands later, I'd recommend running `export PATH="/opt/zeek/bin:$PATH"`to add the zeek binaries to your path. If you prefer to add this Permanently add that same line into your `.bashrc` file located in the home directory.

In `/opt/zeek/etc` you'll find `networks.cfg` where you should configure the list of local network in CIDR notation that you wish to monitor.

```
...
10.0.30.0/24 #Lab network
```

You'll also find `node.cfg` where you configure (assuming a standalone configuration) the interface that will be doing the monitoring. `ip a` should give you yours.
```
[zeek]
type=standalone
host=localhost
interface=enp6s18
```

I will also be configuring an elastic agents to ship these rich logs in order to view them in Kibana. 

In order to do this properly, and this applies for anytime you setup Zeek in order to export its logs for a SIEM, its data should be in JSON, as Zeek's default is tab separated, and that does read nicer (IMO) for people, data ingestors/machines prefer JSON.  in `/opt/zeek/share/zeek/site` you'll have a single `local.zeek`. 

```
@load policy/tuningjson-logs.zeek
```

I also recommend, in the same file, adding the following: 
```
event zeek_unit() {
	Log::disable_stream(Syslog::LOG);
}
```

This disables the massive amount of individual syslog traffic that Zeek picks up on. You still retain the traffic originator and destination, as well as the amount of traffic, but you don't get the huge ingest of every single event, since you are (assuming you also are setting up an agent on say a Windows host), taking in Syslog traffic. Got this specifically from [this BHIS WebCast](https://youtu.be/FdWr5N0JAGU?t=2155). There are some other useful tidbits of information in this WebCast which should be taken a look at if you have the time.

To make sure you haven't accidentally messed something up within that `local.zeek` file, make sure to run a `zeekctl check` and a `zeek scripts are ok.` you should be met with (hopefully).


And finally run and check with: 
```bash
zeekctl deploy; zeekctl status
```
