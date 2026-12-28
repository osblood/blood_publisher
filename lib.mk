# The libraries of blood_lib, version 1. The same file in every Blood repo: change it in blood_lib/scripts.
# In the Makefile: `include lib.mk`, and `libs` before everything that calls `blood`.
#   make libs                      with blood_lib as it lies next to this repo; lab clones it when it is not there
#   make libs LIB_BRANCH=NAME      lab first puts blood_lib on that branch, and brings it up to date
#   ... LIB_FORCE=1                and makes the branch when the Forge does not have it
#   make libs LIB_REV=pinned       the commit this repo was pushed with (lib.rev), or any other commit
# These also work with other targets: make build LIB_BRANCH=development
BLOOD_LIB  ?= $(abspath $(dir $(lastword $(MAKEFILE_LIST)))../blood_lib)
LIB_BRANCH ?=
LIB_FORCE  ?=
LIB_REV    ?=
export LIB_REV

.PHONY: libs libs-check libs-pin
libs: ## The Blood libraries, from ../blood_lib. LIB_BRANCH=<name> puts it on that branch first
	@[ -e $(BLOOD_LIB)/scripts/use.sh ] || lab repo pull blood_code/blood_lib
	@[ -e $(BLOOD_LIB)/scripts/use.sh ] || { echo "blood_lib is not in $(BLOOD_LIB)" >&2; exit 1; }
ifneq ($(LIB_BRANCH),)
	@$(BLOOD_LIB)/scripts/branch.sh $(LIB_BRANCH) $(LIB_FORCE)
endif
	@$(BLOOD_LIB)/scripts/use.sh .

libs-check: ## Fail when lib/ is not what blood_lib has committed
	@$(BLOOD_LIB)/scripts/use.sh . check

libs-pin: ## Write in lib.rev which commit of blood_lib is used; `make push` does it
	@$(BLOOD_LIB)/scripts/use.sh . pin
