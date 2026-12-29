default-host := 'cepheus'

# run entire playbook
run host=default-host *flags: _check-ssh-key
  ansible-playbook main.yml --limit {{host}} {{flags}}

# Compose deploys live in the stacks/ subrepo now (rsync + docker compose up,
# no ansible): see stacks/justfile for `just u/sync/new/edit` etc.

# encrypt with ansible-vault
enc *file:
  ansible-vault encrypt {{file}}
# decrypt with ansible-vault
dec *file:
  ansible-vault decrypt {{file}}

# upgrade Galaxy dependencies
upgrade:
  ansible-galaxy install -r requirements.yml --force

# Helper recipes

# waits for the ansible SSH key to be loaded
_check-ssh-key:
    #!/usr/bin/env bash
    set -euo pipefail

    if ! ssh-add -l 2>/dev/null | grep -q "ansible"; then
        echo "Ansible SSH key not found, please load it. I'll wait..."
        until ssh-add -l 2>/dev/null | grep -q "ansible"; do
            sleep 0.5
        done
    fi
