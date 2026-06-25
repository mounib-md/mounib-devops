#!/bin/bash
sed -i "s/tag:.*/tag: $CI_COMMIT_SHA/" helm-chart/values.yaml
