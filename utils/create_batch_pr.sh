#!/usr/bin/env bash

# THIS IS A CONCEPT
# Todo:
#  - [ ] Python implementation
#  - [ ] what happens if BASE_BRANCH does not exist?

# Be sure to be on the feature branch (not main)
# Example
# BASE_BRANCH="branch-to-compare-against" ISSUE="https://github.com/michimussato/OpenStudioLandscapes/issues/34" bash ./utils/create_batch_pr.sh


# Known Issues:
#
# repo = /home/michael/git/repos/OpenStudioLandscapes/.features/OpenStudioLandscapes-Watchtower
# pull request create failed: GraphQL: Head sha can't be blank, Base sha can't be blank, No commits between main and 66-migrate-to-multi-code-location, Head ref must be a branch (createPullRequest)
# result =
#
# -> Branch does not exist on remote. Push branch and re-run.


if [ -z ${ISSUE+x} ];
  then
    echo "Var ISSUE is not set"
    exit 1
fi


declare -a PULL_REQUESTS


CURRENT_BRANCH=$(git rev-parse --abbrev-ref HEAD)
# --template vs --body-file
# https://docs.github.com/en/communities/using-templates-to-encourage-useful-issues-and-pull-requests/creating-a-pull-request-template-for-your-repository
# TEMPLATE="/home/michael/git/repos/OpenStudioLandscapes/media/git/pr_template.md"
#BODY_FILE="/home/michael/git/repos/OpenStudioLandscapes/media/git/pr_template.md"
#BODY_STRING=$(cat "${BODY_FILE}")
SUBSTITUTE_FROM="[]"
SUBSTITUTE_TO=""


# Checkboxes:
# https://gist.github.com/TheMatt2/1360af52468714370c753cfa2fe50783
# https://stackoverflow.com/a/60687493/2207196
# https://www.toptal.com/designers/htmlarrows/symbols/
# Box:      &#x2610;
# Checked:  &#x2611;
# Crossed:  &#x2612;


## Open web
#gh PR create \
#    --head="${CURRENT_BRANCH}" \
#    --base="main" \
#    --title="${CURRENT_BRANCH//${SUBSTITUTE_FROM}/${SUBSTITUTE_TO}}" \
#    --assignee="@me" \
#    --web \
#    --body="${BODY_STRING}" \
##    --body-file="${BODY_FILE}" \
##    --template="${TEMPLATE}" \


pushd () {
    command pushd "$@" > /dev/null || exit 1
}

popd () {
    command popd > /dev/null || exit 1
}


function create_pr() {
  # Returns:
  #   Web URL of the created PR
  working_directory="${1}"
  body_string="${2}"
  base_branch="${BASE_BRANCH:=main}"
#  args="${*}"
  # or pure CLI
  # formatting:
  #  https://cli.github.com/manual/gh_help_formatting
  pushd "${working_directory}" || exit 1
  # 1 Get open PR URL if there is one
  # 2 Create PR if there is a diff between branches
  # 3 return `NO_PR_CREATED` if none is applicable
  RESULT=$(gh pr view "${CURRENT_BRANCH}" --json url --jq .url) \
    || RESULT=$(gh pr create \
        --head="${CURRENT_BRANCH}" \
        --base="${base_branch}" \
        --title="${CURRENT_BRANCH//${SUBSTITUTE_FROM}/${SUBSTITUTE_TO}}" \
        --assignee="@me" \
        --draft \
        --body="${body_string}" \
        --dry-run \
  #      ${args}
  #      --body-file="${BODY_FILE}" \
    #    --template="${TEMPLATE}" \
    ) \
    || RESULT='`NO_PR_CREATED`'

  # Return string "REPO_LINK | PR"
  _repo_name="$(basename $(git rev-parse --show-toplevel))"
  echo "[https://github.com/michimussato/${_repo_name}](${_repo_name}) | ${RESULT}"

  popd || exit 1
}


function iterate_features() {
  working_directory="${1}"

  echo ${working_directory}

  pushd ${working_directory} || exit 1
  if [[ ! -d ./.features ]]; then
    echo "No .features dir found in current working directory. Exitting."
    popd || exit 1 && exit 1
  fi

  for d in ./.features/*
  do
    echo "repo = $(realpath $(pwd)/${d})"
    result="$(create_pr "${d}" "Links ${ISSUE}")"
    echo "result = ${result}"
    PULL_REQUESTS+=("${result}")
  done
  popd || exit 1

#  for PR in "${PULL_REQUESTS[@]}"
#  do
#    echo "${PR}"
#  done
#  popd || exit 1
##  return "${PULL_REQUESTS[@]}"
}


iterate_features $(pwd)
#pull_requests=$(iterate_features)

md=$(echo -e "Implements [${ISSUE}](${ISSUE})")
md+="\n\n"
md+="---\n"
md+="\n"
md+="Current Work in Progress:\n"
md+="\n"
#  md+="| Repository | PR Created | PR Status | Link |\n"
md+="| PR Created | Repo | Link |\n"
md+="| ---------- | ---- | ---- |\n"

for PR in "${PULL_REQUESTS[@]}"
do
  if [[ "${PR}" == *' | `NO_PR_CREATED`' ]]; then
    md+="| &#x2610; | ${PR} |\n"
  else
    md+="| &#x2611; | ${PR} |\n"
  fi
done

result_main="$(create_pr "$(pwd)" "${md}")"

echo "${result_main}"

echo "${md}"

unset ISSUE
