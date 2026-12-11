#!/bin/bash

# Change the working directory to the one storing the file to avoid problems
cd ${0%/*}

# Check if we are inside the server-telegram-bot directory
if [ "${PWD##*/}" == "server-telegram-bot" ]; then

	# Stop the bot before uninstalling
	./stop.sh
	cd ../
else
	# Stop the bot before uninstalling
	./server-telegram-bot/stop.sh
	rm -- "$0"
fi

# Remove the bot launch from the server start script
if [ -f /etc/init.d/start-server.sh ]; then
	sudo sed -i "\|/server-telegram-bot/start.sh|d" /etc/init.d/start-server.sh
fi

# Remove the installed packages, asking before each one as other software may still need it
for package in speedtest python3-venv python3-pip python3 git; do
	read -p "Do you want to uninstall $package? " -n 1 -r REPLY; echo # Jump line
	if [[ $REPLY =~ ^[Yy]$ ]]; then
		printf "\nUninstalling $package...\n\n"
		sudo apt-get remove $package
	fi
done

# Remove the repository
rm -rfv server-telegram-bot
