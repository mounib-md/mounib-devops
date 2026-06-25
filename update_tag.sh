#!/bin/bash
echo "CI_COMMIT_SHA=$CI_COMMIT_SHA"
echo "Avant:"
cat helm-chart/values.yaml
sed -i "s/tag:.*/tag: $CI_COMMIT_SHA/" helm-chart/values.yaml
echo "Apres:"
cat helm-chart/values.yaml
