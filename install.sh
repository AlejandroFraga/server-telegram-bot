#!/bin/bash

# Change the working directory to the one storing the file to avoid problems
cd ${0%/*}

# Some variables
project="server-telegram-bot"
launch_file="start.sh"
private_file=".private/data.txt"
start_server="/etc/init.d/start-server.sh"
start_server_url="https://gist.githubusercontent.com/AlejandroFraga/54bd4378a95c5623f761543991d9b83f/raw/start-server.sh"
welcome="Welcome to the installation of the server-telegram-bot. Press enter to start..."

# Welcome message
read -p "$welcome" -s -r REPLY; echo # Jump line

# Check if we are inside the server-telegram-bot directory
if [ "${PWD##*/}" != "$project" ]; then

	# Install git to clone the repository
	printf "\nInstalling git...\n\n"
	sudo apt-get install git

	# Clone the repository
	printf "\nCloning the GitHub repository...\n\n"
	git clone https://github.com/AlejandroFraga/$project

	# Remove the install file outside the repository
	rm -- "$0"

	# Move inside the project directory
	cd $project
fi

# Install python3
printf "\nInstalling python3...\n\n"
sudo apt-get install python3

# Install python3 pip and venv to manage packages
printf "\nInstalling python3 pip and venv...\n\n"
sudo apt-get install python3-pip python3-venv

# Creating virtual env to manage libraries
printf "\nCreating virtual env\n\n"
python3 -m venv bot/venv
source bot/venv/bin/activate

# Install python-telegram-bot, emoji, psutil, requests and job-queue packages
printf "\nInstalling pip packages...\n\n"
python3 -m pip install python-telegram-bot --upgrade
python3 -m pip install emoji --upgrade
python3 -m pip install psutil --upgrade
python3 -m pip install requests --upgrade
python3 -m pip install "python-telegram-bot[job-queue]" --upgrade

# Prepare to install speedtest
printf "\nInstalling speedtest...\n\n"
sudo apt-get install curl
curl -s https://packagecloud.io/install/repositories/ookla/speedtest-cli/script.deb.sh | sudo bash
sudo apt-get install speedtest

# Change permissions to only allow the owner to read, write and execute the server-telegram-bot files
printf "\nChanging permissions...\n\n"
chmod -R go-rwx .
chmod u+x *.sh

# Get the current private data, if any, to keep the values not introduced again
[ -f $private_file ] && source $private_file

# Set the user id to talk to the telegram-bot-server
read -p "Please insert the telegram user id which will talk to the telegram-bot-server: " -r REPLY; echo # Jump line
[ -n "$REPLY" ] && bot_userId=$REPLY

# Set the api token of the telegram-bot-server, hidden while typing
read -p "Please insert the Telegram Bot API Token: " -s -r REPLY; echo # Jump line
[ -n "$REPLY" ] && bot_apiToken=$REPLY

# Store the private data only readable by the owner
printf "\nCreating the private data file...\n\n"
install -D -m 600 /dev/null $private_file
printf "# Bot private info\nbot_userId=%q\nbot_apiToken=%q\n" "$bot_userId" "$bot_apiToken" > $private_file

# Create the server start script from the template if it doesn't exist (the other project may have created it)
if [ ! -f $start_server ]; then
	printf "\nCreating the server start script...\n\n"
	wget -q $start_server_url -O start-server.sh && sudo install -m 755 start-server.sh $start_server && sudo update-rc.d start-server.sh defaults
	rm -f start-server.sh
fi

# Add the bot launch to the server start script if it isn't already
if [ -f $start_server ] && ! grep -q "/$project/$launch_file" $start_server; then
	printf "\nAdding the bot to the server start...\n\n"
	echo "sudo -u $USER $PWD/$launch_file" | sudo tee -a $start_server > /dev/null
fi

printf "\nInstallation process ended\n\n"

read -p "Do you want to launch the bot? " -n 1 -r REPLY; echo # Jump line
if [[ $REPLY =~ ^[Yy]$ ]]
then
    ./$launch_file
fi
