#!/bin/bash
echo "CI_COMMIT_SHA=$CI_COMMIT_SHA"
sed -i "s/tag:.*/tag: $CI_COMMIT_SHA/" helm-chart/values.yaml
echo "Tag mis a jour: $CI_COMMIT_SHA"
