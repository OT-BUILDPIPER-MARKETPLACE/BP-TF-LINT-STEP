#!/bin/bash

source  functions.sh
source  log-functions.sh
source  str-functions.sh
source  file-functions.sh
source  aws-functions.sh

# Common events helper (BP-BASE-SHELL-STEPS/events.sh) for the "All Events" panel.
# Keep the step working even if it is missing from the image.
[ -f events.sh ] && source events.sh
if ! declare -F events_init >/dev/null 2>&1; then
    logInfoMessage "[EVENTS] events.sh not found. Events will not be published."
    events_init() { :; }
    events_add() { :; }
fi
events_init

code="$WORKSPACE/$CODEBASE_DIR"
echo "${code}/${CODE_PATH}"

logInfoMessage "I'll lint tf code repository"
sleep $SLEEP_DURATION
logInfoMessage "Executing command"
logInfoMessage "Linting tf code repository"

if [ -d "${code}/${CODE_PATH}" ]; then
    events_add "CODE PATH VALIDATION" "Successful" "Path Found" "Terraform code found at ${CODE_PATH}"
else
    events_add "CODE PATH VALIDATION" "Failed" "CODE_PATH_NOT_FOUND" "Directory ${code}/${CODE_PATH} does not exist"
fi

cd $code/${CODE_PATH}
output=`tflint -f ${FORMAT_ARG}`
tflint_rc=$?
echo "${output}"

# Report the lint result as an event (the step exit code is left unchanged).
if [ "${tflint_rc}" -eq 0 ]; then
    events_add "TFLINT EXECUTION" "Successful" "No Issues Found" "tflint completed without issues"
elif [ "${tflint_rc}" -eq 2 ]; then
    issue_count=$(printf '%s\n' "${output}" | grep -c . || true)
    events_add "TFLINT EXECUTION" "Failed" "TFLINT_ISSUES_FOUND" "tflint reported issues (${issue_count} line(s) of output), see logs"
else
    events_add "TFLINT EXECUTION" "Failed" "TFLINT_ERROR" "tflint exited with code ${tflint_rc}, see logs"
fi
