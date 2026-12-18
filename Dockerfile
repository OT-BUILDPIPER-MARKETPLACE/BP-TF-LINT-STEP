FROM python:3.7-alpine

# System packages (events.sh needs python3 or jq, both available)
RUN apk add --no-cache --upgrade bash \
    && apk add --no-cache jq

# tflint
ADD https://github.com/terraform-linters/tflint/releases/latest/download/tflint_linux_amd64.zip /usr/local/bin
RUN unzip /usr/local/bin/tflint_linux_amd64.zip -d /usr/local/bin \
    && rm -f /usr/local/bin/tflint_linux_amd64.zip

# Non-root user (same uid/gid and home as the other BuildPiper steps)
RUN addgroup -g 65522 buildpiper \
    && adduser -D -h /home/buildpiper -u 65522 -G buildpiper buildpiper \
    && mkdir -p /home/buildpiper \
    && chown -R buildpiper:buildpiper /home/buildpiper

WORKDIR /home/buildpiper

# build.sh and the shared shell functions (functions.sh, events.sh, ...)
# are copied next to each other because build.sh sources them by name.
COPY --chown=buildpiper:buildpiper build.sh .
COPY --chown=buildpiper:buildpiper BP-BASE-SHELL-STEPS .
RUN chmod +x build.sh

ENV ACTIVITY_SUB_TASK_CODE BP-TFLINT-TASK
ENV FORMAT_ARG compact
ENV CODE_PATH network_skeleton
ENV SLEEP_DURATION 5s

USER buildpiper

ENTRYPOINT [ "./build.sh" ]
