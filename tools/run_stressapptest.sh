#!/bin/bash

mem_size="8192" # MB, set to 50% to 75% of board's mem size
t_num="4" # thread number
period_seconds="345600"

##########################################################

./stressapptest -s $period_seconds -M $mem_size -m $t_num -i $t_num -C $t_num -W
