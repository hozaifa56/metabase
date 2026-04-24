#!/usr/bin/env bash

export NVM_DIR="$HOME/.nvm"
source "$NVM_DIR/nvm.sh"

nvm use

export JAVA_HOME=/usr/lib/jvm/java-21-openjdk-amd64
export PATH="$JAVA_HOME/bin:$HOME/.bun/bin:$HOME/.local/bin:$PATH"

export NODE_OPTIONS=--max_old_space_size=4096
export JAVA_OPTS="-Xmx4g"
export CI=true

echo "Node: $(node -v)"
echo "Bun: $(bun -v)"
echo "Java: $(java -version 2>&1 | head -n 1)"
echo "uv: $(uv --version)"
