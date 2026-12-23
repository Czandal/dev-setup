#!/usr/bin/env bash
# desc: recreate local soko AWS profiles in ~/.aws/config (no keys)
. "$(dirname "$0")/lib.sh" "$@"

CONFIG_FILE="${AWS_CONFIG_FILE:-$HOME/.aws/config}"
CREDS_FILE="${AWS_SHARED_CREDENTIALS_FILE:-$HOME/.aws/credentials}"

if ! have aws; then
    echo "aws CLI is not installed; run ./setup tools" >&2
    exit 1
fi

# set_profile <name> <key=value>...
set_profile() {
    local profile="$1" pair key value
    shift
    for pair in "$@"; do
        key="${pair%%=*}"
        value="${pair#*=}"
        run aws configure set "profile.${profile}.${key}" "$value"
    done
}

# True when the credentials file has a non-empty access key for the profile.
# Prints nothing from the file.
has_access_key() {
    local profile="$1"
    [ -f "$CREDS_FILE" ] || return 1
    awk -v p="$profile" '
        $0 ~ "^\\[" p "\\]" { in_profile = 1; next }
        /^\[/ { in_profile = 0 }
        in_profile && $1 == "aws_access_key_id" {
            sub(/^[^=]*=[[:space:]]*/, "")
            if (length($0) > 0) found = 1
        }
        END { exit found ? 0 : 1 }
    ' "$CREDS_FILE"
}

step "soko AWS profiles"
say "writes $CONFIG_FILE only; access keys stay in $CREDS_FILE"

confirm "Write soko AWS profiles to $CONFIG_FILE?" || exit 0

run mkdir -p "$(dirname "$CONFIG_FILE")"
if [ ! -f "$CONFIG_FILE" ]; then
    run touch "$CONFIG_FILE"
fi

set_profile soko \
    region=us-east-1 \
    login_session=arn:aws:iam::202077713830:user/radek@sokoads.com

set_profile soko-dev \
    source_profile=soko \
    role_arn=arn:aws:iam::113831183720:role/OrganizationAccountAccessRole \
    region=eu-west-1

set_profile soko-prod \
    source_profile=soko \
    role_arn=arn:aws:iam::101166217324:role/OrganizationAccountAccessRole \
    region=us-east-1

set_profile soko-experian \
    source_profile=soko \
    role_arn=arn:aws:iam::101166217324:role/SokoCrossS3Role \
    region=us-east-1 \
    output=json \
    role_session_name=radek-experian-read

set_profile soko-soundstack-bucket \
    region=eu-central-1 \
    output=json

set_profile soko-soundstack-bucket-probe \
    role_arn=arn:aws:iam::113831183720:role/soko-soundstack-exchange \
    role_session_name=worker-identity-enrich-radek-debug \
    source_profile=soko-soundstack-bucket

if [ "$DRY_RUN" != 1 ]; then
    run chmod 600 "$CONFIG_FILE"
fi

say "profiles: soko soko-dev soko-prod soko-experian soko-soundstack-bucket soko-soundstack-bucket-probe"

if [ "$DRY_RUN" != 1 ]; then
    has_access_key soko || warn "no access key for profile soko in $CREDS_FILE"
    has_access_key soko-soundstack-bucket || warn "no access key for profile soko-soundstack-bucket in $CREDS_FILE"
fi

say "check: aws sts get-caller-identity --profile soko-dev"
say "check: aws s3 ls s3://tapad-soko/graph/ --profile soko-experian"
