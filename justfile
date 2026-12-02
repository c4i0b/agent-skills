# agent-skills' own gates as recipes (invariant-as-recipe: docs reference
# these, never transcribe the commands). Host-side by design: this repo
# sits on the model's exemption boundary.

default: check

# Argument-free gates: links resolve, inventories cover every skill.
check:
    bash tests/links-check.sh
    bash tests/inventory-check.sh

# Validate a scratch repo produced by following a flow.
scaffold dir:
    bash tests/scaffold-check.sh {{ dir }}
