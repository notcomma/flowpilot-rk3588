#!/bin/bash
if [ -n "$PATH" ];then
  export PATH=/home/orangepi/.local/bin:/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin:/usr/games:/usr/local/games:/snap/bin:/home/orangepi/Android/Sdk/cmdline-tools/latest/bin:/home/orangepi/.local/share/virtualenvs/flowpilot-O5KHQAo6/bin
fi
set -e

# exit if no usb camera connected
lsusb |grep -i camera > /dev/null
if [ "$?" -ne "0" ];then
  exit 1
fi

ROADCAM_ID=$(ls -l /dev/v4l/by-id/ |grep index0|grep Generic|awk -F'video' '{print $NF}')
DRIVERCAM_ID=$(ls -l /dev/v4l/by-id/ |grep index0|grep Sonix|awk -F'video' '{print $NF}')

source ./.env
export DISPLAY=:0
#export WIDE_ROAD_CAMERA_SOURCE="/dev/video${ROADCAM_ID}" # no affect on android
export ROAD_CAMERA_SOURCE="/dev/video${ROADCAM_ID}" # no affect on android
export USE_GPU="1" # no affect on android, gpu always used on android
export PASSIVE="0"
export NOSENSOR="1"
#export MSGQ="1"
#export USE_PARAMS_NATIVE="1"
export ZMQ_MESSAGING_PROTOCOL="TCP" # TCP, INTER_PROCESS, SHARED_MEMORY

#export DISCOVERABLE_PUBLISHERS="1" # if enabled, other devices on same network can access sup/pub data.
#export DEVICE_ADDR="127.0.0.1" # connect to external device running flowpilot over same network. useful for livestreaming.

export SIMULATION="1"
export FINGERPRINT="HONDA CIVIC 2016"
#export FINGERPRINT="TOYOTA COROLLA HYBRID TSS2 2019"

## android specific ##
export USE_SNPE="0" # only works for snapdragon devices.
export SKIP_FW_QUERY=1

## For rknn
export USE_RKNN="1"

if ! command -v tmux &> /dev/null
then
    echo "tmux could not be found, installing.."
    sudo apt-get update
    sudo apt-get install tmux
    echo "set -g mouse on" >> .tmux.conf # enable mouse scrolling in tmux
fi

if [ -f hs_err_pid*.log ];then
  rm hs_err_pid*.log
fi

if pgrep -x "flowinit" > /dev/null
    then
        echo "another instance of flowinit is already running"
        exit
    else
        # start a tmux pane
        flowinit
fi

while true; do sleep 1; done
