#!/bin/bash
cd /home/container

# Make internal Docker IP address available to processes.
INTERNAL_IP=$(ip route get 1 | awk '{print $(NF-2);exit}')
export INTERNAL_IP

# Print current Python version
python --version

# Convert all of the "{{VARIABLE}}" parts of the command into the expected shell
# variable format of "${VARIABLE}" before evaluating the string and automatically
# replacing the values.
PARSED=$(echo "$STARTUP" | sed -e 's/{{/${/g' -e 's/}}/}/g')

# Display the command we're running in the output, and then execute it with eval
printf "\033[1m\033[33mnodo@nellyx~ \033[0m"
echo "$PARSED"
if [ -f "${REQUIREMENTS_FILE:-requirements.txt}" ] && [ ! -d .local/lib ]; then
    printf '\033[1;38;2;209;65;36m\n  Faltan dependencias\033[0m \033[38;2;216;210;195m(%s sin .local/lib)\033[0m\n\n' "${REQUIREMENTS_FILE:-requirements.txt}"
    printf '  \033[38;2;216;210;195mSi es intencional, el servidor arranca igual.\033[0m\n'
    printf '  \033[38;2;216;210;195mSi no, apágalo y ejecuta \033[1mReinstall\033[0m\033[38;2;216;210;195m.\033[0m\n\n'
    for s in 5 4 3 2 1; do printf '\r  \033[38;2;216;210;195mContinuando en %ss…\033[0m ' "$s"; sleep 1; done
    printf '\n'
fi

# shellcheck disable=SC2086
eval "$PARSED"
