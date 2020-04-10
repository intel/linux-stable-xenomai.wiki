#!/bin/bash

amount="8"

##################################

i="0"
while [ $i -lt $amount ]
do
	glmark2 --run-forever &
	i=$[$i+1]
done

