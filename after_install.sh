#!/bin/bash
# Sync deployed code and pip install the ml-template package (includes requirements.txt deps)
#

if [[ "$DEPLOYMENT_GROUP_NAME" = *Alpha ]]
then
    BRANCH=$(aws ssm get-parameter --name ml-template-alpha-branch --region us-east-1 | sed -E -n 's/.*"Value": "(.*)".*/\1/p')
    sudo mkdir /opt/cubs/code/$BRANCH
    sudo rsync -a --delete /opt/cubs/code/tmp/ml-template/ /opt/cubs/code/$BRANCH/ml-template
    /usr/bin/pip3.12 install --upgrade pip==23.2.1
    /usr/bin/pip3.12 install --upgrade setuptools==80.9.0
    /usr/bin/pip3.12 install /opt/cubs/code/$BRANCH/ml-template
else
    sudo mkdir /opt/cubs/code/ml-template
    sudo rsync -a --delete /opt/cubs/code/tmp/ml-template/ /opt/cubs/code/ml-template
    /usr/bin/pip3.12 install --upgrade pip==23.2.1
    /usr/bin/pip3.12 install --upgrade setuptools==80.9.0
    /usr/bin/pip3.12 install -r /opt/cubs/code/ml-template/requirements.txt
    /usr/bin/pip3.12 install /opt/cubs/code/ml-template
fi
