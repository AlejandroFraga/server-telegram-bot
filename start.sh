#!/bin/bash

# Change the working directory to the one storing the file to avoid problems
cd ${0%/*}

# Stop the bot before launching a new one, or there will be problems polling the updates
./stop.sh

printf "\nLaunching the Bot..."

# Get the private data variables values and pass them to the bot through the environment, so they aren't visible in the process list
source ".private/data.txt"
export bot_userId bot_apiToken

cd bot
source venv/bin/activate
python3 bot.py &

printf "\n\n"
