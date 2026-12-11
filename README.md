# Server [Telegram Bot][python-telegram-bot]

A [Telegram][telegram] bot to monitor the load, status and security of your server, that sends you messages informing about any problems or warnings

## Table of contents

- [Description](#description)
- [Download and Installation](#download-and-installation)
- [Requirements](#requirements)
- [Commands](#commands)
- [Security warnings](#security-warnings)
- [Possible future improvements](#possible-future-improvements)
- [Tools and libraries](#tools-and-libraries)

## Description

After I manually configured my personal server, I thought about the best way to monitor it.
The first thing that came to my mind was the utopia that the server monitored itself.
It would tell me who (at least the IP address) is trying to connect to the server as it happens, without me having to log in and check every time.
It would even give me the option to turn off or restart the server remotely at any time, but especially when such fraudulent behaviour is detected.
I would be able to do internet speed tests, to test latency and bandwidth.
I would be able to retrieve live information on running processes and system utilization (CPU, memory, disks, network, sensors).
And all of this, without having to create my own webpage, app or portal in which to see this information, saving me a lot of time and work creating and maintaining it.

## Download and Installation

```sh
wget https://raw.githubusercontent.com/AlejandroFraga/server-telegram-bot/main/install.sh -O install.sh
sudo chmod u+x install.sh
./install.sh
```

The installation downloads the project, installs python3 with the needed packages in a virtual env (`bot/venv`) and the [Speedtest CLI][speedtest-cli].
Then it asks for the Telegram user id which will talk to the bot (any other user is ignored) and the Bot API token (given by [@BotFather][botfather] when creating the bot), and stores them in `.private/data.txt`, only readable by you.
It also adds the bot to `/etc/init.d/start-server.sh`, creating it if no other project (like the [dns-checker][dns-checker]) did, so it's launched on every server start.

Run `./install.sh` again inside the project folder to change the data (leave a value empty to keep it), `./start.sh` and `./stop.sh` to launch and stop the bot, and `./uninstall.sh` to remove it (it asks before uninstalling each package, as other software may still need it).

The bot logs its warnings and errors in `bot/logs/`.

## Requirements

- A Debian based server, as the installation uses `apt-get` and `update-rc.d`
- The user running the bot must be able to read the system journal to detect the access tries, for example being in the `adm` group: `sudo usermod -aG adm $USER`
- The user running the bot must be able to run `iptables` and `shutdown` with `sudo` without a password, to block IPs and restart or shut down the server. For example, adding with `sudo visudo -f /etc/sudoers.d/server-telegram-bot`:
  ```
  your_user ALL=(root) NOPASSWD: /usr/sbin/iptables, /usr/sbin/shutdown
  ```

## Commands

- `/start`: Bot manual (same as `/help`)
- `/status`: Status of the server (cores, threads, free RAM and disk), with buttons to see the CPUs, temperatures, RAM, processes, network and disks
- `/speedtest`: Internet speed test with the Speedtest CLI by Ookla
- `/top`: Top access tries to the server, by IP
- `/block <ip>`: Block an IP with iptables, after confirming it
- `/restart`: Restart the server, after confirming it
- `/shutdown`: Shut down the server, after confirming it
- `/help`: Bot manual

## Security warnings

Every 5 seconds the bot reads the SSH log of the current boot (`journalctl -u ssh.service -b`), and sends a warning for every new line with an IP, with a link to its location and buttons to block it or shut down the server.
Local IPs (`127.0.0.1`, `0.0.0.0` and `192.168.x.x`) are ignored.

## Possible future improvements

- [ ] Command to see the access tries in detail
- [ ] Control message length limits

## Tools and libraries

All of them are installed by `install.sh`.

- [python-telegram-bot][python-telegram-bot], with its job-queue extra: Python interface for the Telegram Bot API, used to talk with you and to schedule the security checks
- [psutil][psutil]: Information on running processes and system utilization (CPU, memory, disks, network, sensors), used by `/status`
- [emoji][emoji]: Emoji codes for the messages
- [requests][requests]: HTTP library, used to get the public IP of the server
- [Speedtest CLI][speedtest-cli]: Official Speedtest command line application by Ookla, used by `/speedtest`


[//]: # (All links)

[botfather]: <https://t.me/BotFather>
[dns-checker]: <https://github.com/AlejandroFraga/dns-checker>
[emoji]: <https://github.com/carpedm20/emoji>
[python-telegram-bot]: <https://github.com/python-telegram-bot/python-telegram-bot>
[psutil]: <https://github.com/giampaolo/psutil>
[requests]: <https://github.com/psf/requests>
[server]: <http://alejandrofraga.me>
[speedtest-cli]: <https://www.speedtest.net/apps/cli>
[telegram]: <https://en.wikipedia.org/wiki/Telegram_(software)>
