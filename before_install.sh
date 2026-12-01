#!/bin/sh
# Remove the ml-template dir in the tmp dir meant to be run before install.sh
# runs to avoid the "file exists" failure in codedeploy

sudo rm -rf /opt/cubs/code/tmp/ml-template

