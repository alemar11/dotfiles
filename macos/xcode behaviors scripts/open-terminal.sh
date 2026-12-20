#!/bin/bash
set -eu

# Xcode Behaviors may only provide the workspace path.
path="${XcodeProjectPath:-${XcodeWorkspacePath:-}}"
if [[ -z "$path" ]]; then
  echo "Xcode did not provide a project or workspace path." >&2
  exit 1
fi

# A standalone project can contain its own internal workspace.
case "$path" in
  *.xcodeproj/project.xcworkspace) path="${path%/project.xcworkspace}" ;;
esac

exec open -a Rex "$(dirname "$path")"
