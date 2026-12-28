# blood_publisher: the domain `http` is of the library webrpc, see scripts/oschema.sh
override OSCHEMA = scripts/oschema.sh

##@ blood_publisher
.PHONY: happ-check
happ-check: ## Check the screens against the service that runs here (first: make run)
	@scripts/happ_check.sh
