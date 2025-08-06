#!/bin/bash -x
#

kernel_list="base opt1 opt2 opt3 opt4"

for kernel in $kernel_list
do
        if [ `grep -c $kernel state_machine` -eq '0' ]; then
                ./run-mmtests.sh --no-monitor --config configs/config-scheduler-schbench $kernel  \
                && echo "$kernel" >> state_machine
                exit
        fi
done
