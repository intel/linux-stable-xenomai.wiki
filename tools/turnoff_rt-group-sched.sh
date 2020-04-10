#!/bin/bash

sudo sysctl -w kernel.sched_rt_runtime_us=-1

sysctl kernel.sched_rt_runtime_us
