#!/bin/bash
cd /home/container

# Make internal Docker IP address available to processes.
INTERNAL_IP=$(ip route get 1 | awk '{print $(NF-2);exit}')
export INTERNAL_IP

# Print Node.js Version
node -v

# Replace Startup Variables
MODIFIED_STARTUP=$(echo -e ${STARTUP} | sed -e 's/{{/${/g' -e 's/}}/}/g')
echo "nodo@nellyx:/home/container$ ${MODIFIED_STARTUP}"

if [ -f package.json ] && [ ! -d node_modules ]; then
    printf '\033[1;38;2;209;65;36m\n  Faltan dependencias\033[0m \033[38;2;216;210;195m(package.json sin node_modules)\033[0m\n\n'
    printf '  \033[38;2;216;210;195mSi es intencional, el servidor arranca igual.\033[0m\n'
    printf '  \033[38;2;216;210;195mSi no, apágalo y ejecuta \033[1mReinstall\033[0m\033[38;2;216;210;195m.\033[0m\n\n'
    for s in 5 4 3 2 1; do printf '\r  \033[38;2;216;210;195mContinuando en %ss…\033[0m ' "$s"; sleep 1; done
    printf '\n'
fi

# Run the Server
eval ${MODIFIED_STARTUP}
