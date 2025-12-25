#!/bin/bash

# Confirm a Cognito user created for testing purposes
# Replace the placeholders before running in AWS CloudShell

aws cognito-idp admin-confirm-sign-up \
  --user-pool-id <USER_POOL_ID> \
  --username <USERNAME>
