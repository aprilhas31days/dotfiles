#!/bin/bash
# Outputs brightness percentage
brightnessctl get | awk -v max=$(brightnessctl max) '{printf "%d", $1/max*100}'
