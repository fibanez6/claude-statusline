# AWS CLI – Custom Zsh Functions

Custom Zsh functions to simplify AWS IAM Identity Center (SSO) authentication, account selection, profile switching and identity verification.

## Features

| Command             | Description                                          |
| ------------------- | ---------------------------------------------------- |
| `aws-login`         | Interactive AWS account and permission set selection |
| `aws-sso <profile>` | Force SSO login for a profile                        |
| `aws-use <profile>` | Switch profile and authenticate if necessary         |
| `aws-whoami`        | Display current AWS account and identity             |
| `aws-profiles`      | List configured AWS CLI profiles                     |
| `aws-logout`        | Log out of all cached SSO sessions                   |

## 1. Prerequisites

- AWS CLI v2
- Zsh
- jq

Install jq on macOS:

```bash
brew install jq
```

Verify installations:

```bash
aws --version
jq --version
zsh --version
```

## 2. Configure AWS IAM Identity Center

Configure your SSO session:

```bash
aws configure sso
```

Example `~/.aws/config`:

```ini
[profile management]
sso_session = <sso-session>
sso_account_id = <aws-account-id>
sso_role_name = <role-name>
region = <region>

[profile sandbox]
sso_session = <sso-session>
sso_account_id = <aws-account-id>
sso_role_name = <role-name>
region = <region>

[sso-session <sso-session>]
sso_start_url = <sso-start-url>
sso_region = <region>
sso_registration_scopes = sso:account:access
```

Replace the example account IDs, permission sets and SSO URL with your actual values.

## 3. Install the functions

Create the functions directory/file:

```bash
mkdir -p ~/.aws
touch ~/.aws/functions.zsh
```

Copy the AWS functions into:

```text
~/.aws/functions.zsh
```

## 4. Configure Zsh

Add the following to your `~/.zshrc`:

```bash
# Load custom AWS functions
[[ -f ~/.aws/functions.zsh ]] && source ~/.aws/functions.zsh
```

Reload the configuration:

```bash
source ~/.zshrc
```

## 5. Configure function variables

At the beginning of `~/.aws/functions.zsh`, configure:

```bash
export AWS_DEFAULT_REGION="us-east-1"

AWS_SSO_SESSION="<sso-session>"
AWS_SSO_LOGIN_PROFILE="<profile>"
AWS_INTERACTIVE_PROFILE="interactive"
```

Ensure `AWS_SSO_SESSION` matches the name in your AWS config.

## 6. Usage

### Interactive account selection

```bash
aws-login
```

Select an AWS account and permission set from the available options.

### Login to a specific profile

```bash
aws-sso sandbox
```

### Switch between accounts

```bash
aws-use management
aws-use sandbox
```

### Check current identity

```bash
aws-whoami
```

### List configured profiles

```bash
aws-profiles
```

### Logout

```bash
aws-logout
```

**Note:** `aws-logout` invalidates all cached SSO sessions, not just the active profile.

## 7. Example workflow

```bash
# Start interactive AWS login
aws-login

# Verify current account
aws-whoami

# Switch to management
aws-use management

# Switch to sandbox
aws-use sandbox
```

## Troubleshooting

**No cached SSO token**

```bash
aws-sso management
```

**Profile not found**

```bash
aws configure list-profiles
```

**Invalid or expired SSO session**

```bash
aws sso logout
aws-sso management
```

**Functions not recognised**

```bash
source ~/.zshrc
```

## Directory structure

```text
~
├── .zshrc
└── .aws/
    ├── config
    ├── credentials
    └── functions.zsh
```
