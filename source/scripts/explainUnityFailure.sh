#!/bin/bash

#--------------------------------------------------------------------
# Print a readable cause for a failed batchmode Unity run.
# Source this file, then call: explain_unity_failure <exitCode> "<logFile>"
#--------------------------------------------------------------------

explain_unity_failure() {
    local exitCode="$1"
    local logFile="$2"

    # Unity quits with 198 before opening the project when it has no valid license
    if [ "$exitCode" = "198" ]; then
        echo "Unity could not find a valid license, so no tests ran."
        echo "Open Unity Hub, sign in and check Settings > Licenses has an active license,"
        echo "then open the project once in this editor version and run the tests again:"
        echo "  $UNITY_PATH"
        grep -E "Licensing::.*Error" "$logFile" 2>/dev/null | sed 's/^/  log: /'
    fi
}
