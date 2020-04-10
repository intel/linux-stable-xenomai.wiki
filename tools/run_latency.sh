#!/bin/bash

cpu="1"
cycle="250"
xenomai_dir="/opt/xenomai-3.1"
time_total="345600"

####################################################################

taskset -c $cpu $xenomai_dir/bin/latency -g ./latency.histo.log -s -p $cycle -c $cpu -P 99 -T $time_total 2>&1 | tee ./latency.log
