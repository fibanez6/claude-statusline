
#!/bin/zsh

# ==========================================
# AWS CLI - Custom ZSH Functions
# ==========================================

# Configuration
export AWS_DEFAULT_REGION="us-east-1"

AWS_SSO_SESSION="<sso-session>"
AWS_SSO_LOGIN_PROFILE="<profile>"
AWS_INTERACTIVE_PROFILE="interactive"

# ------------------------------------------
# Internal: Get cached SSO access token
# Matches the token against the configured SSO start URL
# ------------------------------------------
_aws-sso-token() {
  local session="$AWS_SSO_SESSION"
  local config="$HOME/.aws/config"
  local cache_dir="$HOME/.aws/sso/cache"

  local start_url
  start_url=$(awk -v section="[sso-session $session]" '
    $0 == section { found=1; next }
    /^\[/ { found=0 }
    found && /^[[:space:]]*sso_start_url[[:space:]]*=/ {
      sub(/^[^=]*=[[:space:]]*/, "")
      print
      exit
    }
  ' "$config")

  if [[ -z "$start_url" ]]; then
    echo "SSO session '$session' not found." >&2
    return 1
  fi

  local file
  for file in "$cache_dir"/*.json(N); do
    if jq -e --arg url "$start_url" \
      '.startUrl == $url and .accessToken != null' \
      "$file" >/dev/null 2>&1; then

      jq -r '.accessToken' "$file"
      return 0
    fi
  done

  return 1
}

# ------------------------------------------
# AWS Account Information
# ------------------------------------------
aws-whoami() {
  local profile="${1:-${AWS_PROFILE:-default}}"

  aws sts get-caller-identity --profile "$profile" \
    --query '{Account:Account, ARN:Arn}' \
    --output table
}

# ------------------------------------------
# AWS SSO Login
# ------------------------------------------
aws-sso() {
  local profile="${1:-management}"

  echo "Logging into AWS profile: $profile"

  aws sso login --profile "$profile" || return 1

  aws-whoami "$profile"
}

# ------------------------------------------
# Interactive AWS SSO Account / Role Selector
# ------------------------------------------
aws-login() {
  local session="$AWS_SSO_SESSION"
  local profile="$AWS_INTERACTIVE_PROFILE"

  echo "Fetching AWS accounts..."

  # Get existing SSO token
  local token
  token=$(_aws-sso-token)

  # Login if no cached token exists
  if [[ -z "$token" ]]; then
    echo "SSO authentication required."
    aws-sso "$AWS_SSO_LOGIN_PROFILE" || return 1
    token=$(_aws-sso-token) || return 1
  fi

  # Retrieve accounts
  local accounts
  accounts=$(aws sso list-accounts \
    --access-token "$token" \
    --output json) || {
      echo "SSO token expired. Authenticating again..."
      aws-sso "$AWS_SSO_LOGIN_PROFILE" || return 1
      token=$(_aws-sso-token) || return 1

      accounts=$(aws sso list-accounts \
        --access-token "$token" \
        --output json) || return 1
    }

  local count
  count=$(echo "$accounts" | jq '.accountList | length')

  if (( count == 0 )); then
    echo "No AWS accounts available."
    return 1
  fi

  echo "\nSelect AWS account:"
  echo "$accounts" | jq -r '.accountList | to_entries[] |
    "\(.key + 1)) \(.value.accountName) (\(.value.accountId))"'

  local selection
  read "selection?Account number (q to cancel): "

  [[ "$selection" == "q" ]] && return 0
  [[ "$selection" =~ '^[0-9]+$' ]] || {
    echo "Invalid selection."
    return 1
  }

  local account_id
  account_id=$(echo "$accounts" | jq -r \
    --argjson n "$selection" \
    '.accountList[$n-1].accountId // empty')

  [[ -z "$account_id" ]] && {
    echo "Invalid account selection."
    return 1
  }

  # Retrieve permission sets
  local roles
  roles=$(aws sso list-account-roles \
    --access-token "$token" \
    --account-id "$account_id" \
    --output json) || return 1

  local role_count
  role_count=$(echo "$roles" | jq '.roleList | length')

  if (( role_count == 0 )); then
    echo "No permission sets available."
    return 1
  fi

  echo "\nSelect permission set:"
  echo "$roles" | jq -r '.roleList | to_entries[] |
    "\(.key + 1)) \(.value.roleName)"'

  read "selection?Permission set number (q to cancel): "

  [[ "$selection" == "q" ]] && return 0
  [[ "$selection" =~ '^[0-9]+$' ]] || {
    echo "Invalid selection."
    return 1
  }

  local role
  role=$(echo "$roles" | jq -r \
    --argjson n "$selection" \
    '.roleList[$n-1].roleName // empty')

  [[ -z "$role" ]] && {
    echo "Invalid permission set selection."
    return 1
  }

  # Confirm before overwriting an existing profile
  if aws configure list-profiles | grep -Fxq "$profile"; then
    echo "\nProfile '$profile' already exists."
    read "confirm?Overwrite it? (y/N): "
    [[ "$confirm" == [yY] ]] || return 0
  fi

  # Configure interactive profile
  aws configure set sso_session "$session" --profile "$profile" || return 1
  aws configure set sso_account_id "$account_id" --profile "$profile" || return 1
  aws configure set sso_role_name "$role" --profile "$profile" || return 1
  aws configure set region "$AWS_DEFAULT_REGION" --profile "$profile" || return 1

  # Authenticate
  echo "\nAuthenticating..."
  aws sso login --profile "$profile" || return 1

  # Activate profile
  export AWS_PROFILE="$profile"

  echo "\nSuccessfully logged in!"
  echo "Account: $account_id"
  echo "Permission set: $role"
  echo "Active profile: $AWS_PROFILE"

  aws-whoami "$profile"
}

# ------------------------------------------
# Switch AWS Profile
# Login automatically if authentication is missing
# ------------------------------------------
aws-use() {
  local profile="${1:-default}"

  echo "Checking AWS profile: $profile"

  if ! aws sts get-caller-identity --profile "$profile" >/dev/null 2>&1; then
    echo "Authentication required..."
    aws-sso "$profile" || return 1
  fi

  export AWS_PROFILE="$profile"

  echo "\nActive AWS profile: $AWS_PROFILE"
  aws-whoami "$profile"
}

# ------------------------------------------
# List AWS Profiles
# ------------------------------------------
aws-profiles() {
  echo "Available AWS profiles:"
  aws configure list-profiles
}

# ------------------------------------------
# AWS SSO Logout
# ------------------------------------------
aws-logout() {
  aws sso logout
  unset AWS_PROFILE
  echo "AWS SSO sessions logged out."
}
