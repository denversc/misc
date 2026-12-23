#!/bin/zsh

set -e -u -o pipefail

usage() {
  cat <<'EOF'
Usage: github_repo_setup.zsh [owner/repo | github-url]

Configures a GitHub repository with standard merge settings and an active
ruleset named "main" targeting ~DEFAULT_BRANCH.

If no repository argument is given, detects it from the current directory's
git remote via `gh repo view`.
EOF
}

if [[ $# -gt 1 ]]; then
  usage >&2
  exit 1
fi

if [[ $# -eq 1 && ( "$1" == "-h" || "$1" == "--help" ) ]]; then
  usage
  exit 0
fi

normalize_repo() {
  local raw="$1"
  raw="${raw%.git}"
  raw="${raw%/}"

  case "$raw" in
    https://github.com/*)
      print -r -- "${raw#https://github.com/}"
      ;;
    http://github.com/*)
      print -r -- "${raw#http://github.com/}"
      ;;
    git@github.com:*)
      print -r -- "${raw#git@github.com:}"
      ;;
    ssh://git@github.com/*)
      print -r -- "${raw#ssh://git@github.com/}"
      ;;
    */*)
      print -r -- "$raw"
      ;;
    *)
      print -u2 "Error: unrecognized repository format: $1"
      exit 1
      ;;
  esac
}

if [[ $# -eq 1 ]]; then
  repo="$(normalize_repo "$1")"
else
  repo="$(gh repo view --json nameWithOwner --jq '.nameWithOwner')"
fi

print -r -- "Configuring repository: ${repo}"

print -r -- "Updating repository merge settings..."
gh api -X PATCH "repos/${repo}" \
  -F allow_auto_merge=true \
  -F allow_merge_commit=false \
  -F allow_rebase_merge=false \
  -F allow_squash_merge=true \
  -F allow_update_branch=true \
  -F delete_branch_on_merge=true \
  -f squash_merge_commit_title=PR_TITLE \
  -f squash_merge_commit_message=BLANK \
  --jq '{
    name: .full_name,
    allow_auto_merge,
    allow_merge_commit,
    allow_rebase_merge,
    allow_squash_merge,
    allow_update_branch,
    delete_branch_on_merge,
    squash_merge_commit_title,
    squash_merge_commit_message
  }'

ruleset_payload="$(cat <<'EOF'
{
  "name": "main",
  "target": "branch",
  "enforcement": "active",
  "conditions": {
    "ref_name": {
      "exclude": [],
      "include": [
        "~DEFAULT_BRANCH"
      ]
    }
  },
  "rules": [
    {
      "type": "deletion"
    },
    {
      "type": "non_fast_forward"
    },
    {
      "type": "required_linear_history"
    },
    {
      "type": "pull_request",
      "parameters": {
        "required_approving_review_count": 0,
        "dismiss_stale_reviews_on_push": false,
        "required_reviewers": [],
        "require_code_owner_review": false,
        "require_last_push_approval": false,
        "required_review_thread_resolution": true,
        "require_extra_approval_for_unattributed_changes": true,
        "allowed_merge_methods": [
          "squash"
        ]
      }
    }
  ],
  "bypass_actors": []
}
EOF
)"

existing_ruleset_id="$(
  gh api "repos/${repo}/rulesets" \
    --jq '.[] | select(.name == "main") | .id' \
    | head -n 1
)"

if [[ -n "$existing_ruleset_id" ]]; then
  print -r -- "Updating existing 'main' ruleset (${existing_ruleset_id})..."
  print -r -- "$ruleset_payload" | gh api -X PUT \
    "repos/${repo}/rulesets/${existing_ruleset_id}" \
    --input - \
    --jq '{id, name, target, enforcement, rules}'
else
  print -r -- "Creating 'main' ruleset..."
  print -r -- "$ruleset_payload" | gh api -X POST \
    "repos/${repo}/rulesets" \
    --input - \
    --jq '{id, name, target, enforcement, rules}'
fi

print -r -- "Done."
