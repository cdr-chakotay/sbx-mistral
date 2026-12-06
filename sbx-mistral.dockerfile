# Project: sbx-mistral
# File: sbx-mistral.dockerfile
# Author: Florian Künzig
# License: MIT

FROM docker/sandbox-templates:shell-docker

USER agent

RUN curl -LsSf https://mistral.ai/vibe/install.sh | bash

ENV PATH=/home/agent/.local/bin:${PATH} \
    VIBE_ENABLE_TELEMETRY=false \
    VIBE_ENABLE_AUTO_UPDATE=false \
    GIT_TERMINAL_PROMPT=0

WORKDIR /home/agent/workspace

ENTRYPOINT ["vibe", "--trust", "--approval-policy", "auto-approve"]
CMD []
