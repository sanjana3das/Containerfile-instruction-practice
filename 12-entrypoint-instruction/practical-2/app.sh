#!/bin/bash

echo "CloudNova application started"
echo "PID: $$"
echo "Arguments: $@"

trap 'echo "SIGTERM received. Shutting down gracefully..."; exit 0' TERM

while true
do
    sleep 5 &
    wait $!
done
